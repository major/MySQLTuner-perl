#!/usr/bin/env perl
# ===========================================================================
# Script:      build/sync_master_post_release.pl
# Description: Post-release synchronization of fork master with upstream master,
#              fast-forwarding when possible or rebasing fork-only commits cleanly.
# Author:      Jean-Marie Renouard / Antigravity
# Dependencies: strict, warnings, Getopt::Long, File::Spec, Cwd, FindBin
# Usage:       perl build/sync_master_post_release.pl [--dry-run] [--upstream upstream] [--origin origin] [--branch master] [--docs-range RANGE] [--preserve-commits|--no-preserve-commits] [--push] [--help]
# ===========================================================================
use strict;
use warnings;
use Getopt::Long qw(:config no_ignore_case bundling);
use File::Spec;
use Cwd qw(getcwd abs_path);
use FindBin;

my $dry_run          = 0;
my $upstream         = 'upstream';
my $origin           = 'origin';
my $branch           = 'master';
my $docs_range       = '';
my $preserve_commits = 1;
my $do_push          = 0;
my $help             = 0;

sub print_usage {
    my ($fh) = @_;
    $fh = *STDOUT unless defined $fh;
    my $script = $FindBin::Script || 'sync_master_post_release.pl';
    print {$fh} <<"USAGE";
Usage: perl build/$script [OPTIONS]

Synchronize fork master with upstream master after a release so future
release rebases share a single common ancestor.

Options:
  --dry-run              Inspect remotes and report planned sync actions
                         without mutating local branches, working tree, or remotes.
  --upstream <remote>    Upstream remote name (default: upstream).
  --origin <remote>      Fork remote name (default: origin).
  --branch <name>        Target branch name (default: master).
  --docs-range <range>   Optional commit range of fork-only commits (e.g. A..B)
                         to cherry-pick onto <upstream>/<branch>.
  --preserve-commits     Preserve fork-only commits via rebase when diverged
                         (default: enabled; negate with --no-preserve-commits).
  --push                 Push synchronized <branch> to <origin> (default: local-only).
                         Uses --force-with-lease when history was rebased.
  -h, --help             Show this help message and exit.
USAGE
}

sub find_git_binary {
    for my $dir ( File::Spec->path() ) {
        next unless defined $dir && $dir ne '';
        my $candidate = File::Spec->catfile( $dir, 'git' );
        return $candidate if -f $candidate && -x $candidate;
    }
    return undef;
}

sub run_git {
    my (@args) = @_;
    my $pid = open( my $fh, '-|' );
    die "[FAIL] Cannot fork to run git: $!\n" unless defined $pid;
    if ( $pid == 0 ) {
        open( STDERR, '>&', \*STDOUT ) or exit 127;
        exec( 'git', @args ) or do {
            print STDOUT "Failed to execute git: $!\n";
            exit 127;
        };
    }
    my $output = do { local $/; <$fh> };
    $output = '' unless defined $output;
    close($fh);
    my $exit_code = $? >> 8;
    return ( $exit_code, $output );
}

sub trim {
    my ($str) = @_;
    return '' unless defined $str;
    $str =~ s/^\s+|\s+$//g;
    return $str;
}

sub validate_ref_token {
    my ( $label, $val ) = @_;
    if ( !defined $val || $val eq '' || $val =~ /^-/ || $val =~ /\s/ ) {
        print STDERR "[FAIL] Invalid $label value: '" . ( defined $val ? $val : '' ) . "'\n";
        exit 2;
    }
}

sub has_active_git_operation {
    my ($git_dir) = @_;
    return 1 if -d File::Spec->catdir( $git_dir, 'rebase-merge' );
    return 1 if -d File::Spec->catdir( $git_dir, 'rebase-apply' );
    return 1 if -f File::Spec->catfile( $git_dir, 'MERGE_HEAD' );
    return 1 if -f File::Spec->catfile( $git_dir, 'CHERRY_PICK_HEAD' );
    return 1 if -f File::Spec->catfile( $git_dir, 'REVERT_HEAD' );
    return 0;
}

sub is_ancestor {
    my ( $older, $newer ) = @_;
    my ($rc) = run_git( 'merge-base', '--is-ancestor', $older, $newer );
    return $rc == 0 ? 1 : 0;
}

sub rev_parse_commit {
    my ($ref) = @_;
    my ( $rc, $out ) = run_git( 'rev-parse', '--verify', "$ref^{commit}" );
    return undef unless $rc == 0;
    return trim($out);
}

sub ahead_behind_counts {
    my ( $base_ref, $target_ref ) = @_;
    my ( $rc, $out ) = run_git( 'rev-list', '--left-right', '--count', "$base_ref...$target_ref" );
    if ( $rc != 0 ) {
        print STDERR "[FAIL] Unable to compute ahead/behind between $base_ref and $target_ref:\n$out";
        exit 1;
    }
    $out = trim($out);
    if ( $out =~ /^(\d+)\s+(\d+)$/ ) {
        return ( int($1), int($2) );    # (behind, ahead)
    }
    print STDERR "[FAIL] Unexpected rev-list output: '$out'\n";
    exit 1;
}

sub ensure_branch_checked_out {
    my ( $target_branch, $start_ref ) = @_;
    my $local_sha = rev_parse_commit("refs/heads/$target_branch");
    my ( $cur_rc, $cur_out ) = run_git( 'symbolic-ref', '--short', '-q', 'HEAD' );
    my $current_branch = $cur_rc == 0 ? trim($cur_out) : '';

    if ( defined $local_sha ) {
        if ( $current_branch ne $target_branch ) {
            my ( $co_rc, $co_out ) = run_git( 'checkout', $target_branch );
            if ( $co_rc != 0 ) {
                print STDERR "[FAIL] Failed to checkout '$target_branch':\n$co_out";
                exit 1;
            }
        }
        return $local_sha;
    }

    my ( $co_rc, $co_out ) = run_git( 'checkout', '-b', $target_branch, $start_ref );
    if ( $co_rc != 0 ) {
        print STDERR "[FAIL] Failed to create local branch '$target_branch' at $start_ref:\n$co_out";
        exit 1;
    }
    return rev_parse_commit("refs/heads/$target_branch");
}

GetOptions(
    'dry-run'           => \$dry_run,
    'upstream=s'        => \$upstream,
    'origin=s'          => \$origin,
    'branch=s'          => \$branch,
    'docs-range=s'      => \$docs_range,
    'preserve-commits!' => \$preserve_commits,
    'push'              => \$do_push,
    'help|h'            => \$help,
) or do {
    print_usage(*STDERR);
    exit 2;
};

if ($help) {
    print_usage(*STDOUT);
    exit 0;
}

validate_ref_token( 'upstream', $upstream );
validate_ref_token( 'origin',   $origin );
validate_ref_token( 'branch',   $branch );
if ( defined $docs_range && $docs_range ne '' ) {
    validate_ref_token( 'docs-range', $docs_range );
}

my $git_bin = find_git_binary();
unless ( defined $git_bin ) {
    print STDERR "[FAIL] Required 'git' binary not found in PATH.\n";
    exit 1;
}

my ( $top_rc, $top_out ) = run_git( 'rev-parse', '--show-toplevel' );
if ( $top_rc != 0 ) {
    print STDERR "[FAIL] Not inside a Git repository (" . getcwd() . "):\n$top_out";
    exit 1;
}
my $repo_root = abs_path( trim($top_out) );
chdir($repo_root) or die "[FAIL] Cannot chdir to repository root '$repo_root': $!\n";

my ( $gd_rc, $gd_out ) = run_git( 'rev-parse', '--git-dir' );
if ( $gd_rc != 0 ) {
    print STDERR "[FAIL] Unable to resolve Git directory:\n$gd_out";
    exit 1;
}
my $git_dir = trim($gd_out);
$git_dir = File::Spec->rel2abs( $git_dir, $repo_root ) unless File::Spec->file_name_is_absolute($git_dir);

if ( has_active_git_operation($git_dir) ) {
    if ($dry_run) {
        print "[WARN] Active rebase/merge/cherry-pick/revert detected in $git_dir (would abort without --dry-run).\n";
    }
    else {
        print STDERR "[FAIL] Active rebase/merge/cherry-pick/revert detected in $git_dir. Complete or abort it before syncing.\n";
        exit 1;
    }
}

# 1. Check working tree cleanliness
my ( $status_rc, $status_out ) = run_git( 'status', '--porcelain' );
if ( $status_rc != 0 ) {
    print STDERR "[FAIL] Failed to check working tree status:\n$status_out";
    exit 1;
}
if ( $status_out =~ /\S/ ) {
    if ($dry_run) {
        print "[WARN] Working tree has uncommitted changes (dry-run inspection only; would abort without --dry-run):\n$status_out";
    }
    else {
        print STDERR "[FAIL] Working tree has uncommitted changes. Commit or stash them before syncing:\n$status_out";
        exit 1;
    }
}

# 2. Verify remotes exist and fetch target branch from both remotes
for my $remote ( $upstream, $origin ) {
    my ( $rem_rc, $rem_out ) = run_git( 'remote', 'get-url', $remote );
    if ( $rem_rc != 0 ) {
        print STDERR "[FAIL] Git remote '$remote' is not configured:\n$rem_out";
        exit 1;
    }
}

print "Fetching '$branch' from '$upstream' and '$origin'...\n";
for my $remote ( $upstream, $origin ) {
    my $refspec = "+refs/heads/$branch:refs/remotes/$remote/$branch";
    my ( $f_rc, $f_out ) = run_git( 'fetch', '--no-tags', $remote, $refspec );
    if ( $f_rc != 0 ) {
        print STDERR "[FAIL] Failed to fetch '$branch' from remote '$remote':\n$f_out";
        exit 1;
    }
}

my $upstream_ref = "refs/remotes/$upstream/$branch";
my $origin_ref   = "refs/remotes/$origin/$branch";

my $upstream_sha = rev_parse_commit($upstream_ref);
my $origin_sha   = rev_parse_commit($origin_ref);
unless ( defined $upstream_sha ) {
    print STDERR "[FAIL] Could not resolve commit for $upstream/$branch ($upstream_ref).\n";
    exit 1;
}
unless ( defined $origin_sha ) {
    print STDERR "[FAIL] Could not resolve commit for $origin/$branch ($origin_ref).\n";
    exit 1;
}

# 3. Compute ahead/behind between <origin>/<branch> and <upstream>/<branch>
my ( $behind, $ahead ) = ahead_behind_counts( $upstream_ref, $origin_ref );
my $upstream_short = substr( $upstream_sha, 0, 10 );
my $origin_short   = substr( $origin_sha,   0, 10 );

print "Post-Release Master Sync Status ($branch):\n";
print "  Upstream : $upstream/$branch ($upstream_short)\n";
print "  Origin   : $origin/$branch ($origin_short)\n";
print "  Counts   : $origin/$branch is $ahead commit(s) ahead, $behind commit(s) behind $upstream/$branch\n";

my $origin_ancestor_of_upstream = is_ancestor( $origin_ref,   $upstream_ref );
my $upstream_ancestor_of_origin = is_ancestor( $upstream_ref, $origin_ref );

my @docs_commits;
if ( $docs_range ne '' ) {
    my ( $dr_rc, $dr_out ) = run_git( 'rev-list', '--reverse', $docs_range );
    if ( $dr_rc != 0 ) {
        print STDERR "[FAIL] Invalid --docs-range '$docs_range':\n$dr_out";
        exit 1;
    }
    @docs_commits = grep { $_ ne '' } map { trim($_) } split /\r?\n/, $dr_out;
}

# 4. Dry-run report (never mutates local branches, working tree, or remotes)
if ($dry_run) {
    if ( $docs_range ne '' ) {
        print "[DRY-RUN] Would reset '$branch' to $upstream/$branch ($upstream_short) and cherry-pick "
          . scalar(@docs_commits)
          . " commit(s) from '$docs_range'.\n";
    }
    elsif ($origin_ancestor_of_upstream) {
        if ( $behind == 0 ) {
            print "[DRY-RUN] $origin/$branch is already synchronized with $upstream/$branch (ahead 0, behind 0).\n";
        }
        else {
            print "[DRY-RUN] Fast-forward possible: would fast-forward '$branch' to $upstream/$branch (+$behind commit(s)).\n";
        }
    }
    elsif ($upstream_ancestor_of_origin) {
        print "[DRY-RUN] $upstream/$branch is already an ancestor of $origin/$branch (ahead $ahead, behind 0); would align local '$branch' to $origin/$branch.\n";
    }
    else {
        my ( $log_rc, $log_out ) = run_git( 'log', '--oneline', "$upstream_ref..$origin_ref" );
        if ($preserve_commits) {
            print "[DRY-RUN] Branches diverged (ahead $ahead, behind $behind): would rebase $upstream/$branch..$origin/$branch onto $upstream/$branch.\n";
            if ( $log_rc == 0 && $log_out =~ /\S/ ) {
                print "[DRY-RUN] Fork-only commits to rebase:\n$log_out";
            }
        }
        else {
            print "[DRY-RUN] Branches diverged (ahead $ahead, behind $behind): would reset '$branch' to $upstream/$branch (--no-preserve-commits).\n";
        }
    }

    if ($do_push) {
        my $push_mode = ( $origin_ancestor_of_upstream || $upstream_ancestor_of_origin ) && $docs_range eq ''
          ? "standard push"
          : "push --force-with-lease=$branch:$origin_short";
        print "[DRY-RUN] Would update $origin/$branch via $push_mode.\n";
    }
    else {
        print "[DRY-RUN] Local-only mode (no push without --push).\n";
    }
    exit 0;
}

# 5. Execute synchronization locally
my $local_before_sha = rev_parse_commit("refs/heads/$branch");
my $local_already_synced =
  ( defined $local_before_sha && is_ancestor( $upstream_ref, $local_before_sha ) ) ? 1 : 0;

if ( defined $local_before_sha && !$local_already_synced ) {
    if ( $local_before_sha ne $origin_sha
        && !is_ancestor( $local_before_sha, $origin_ref )
        && !is_ancestor( $local_before_sha, $upstream_ref ) )
    {
        print STDERR "[FAIL] Local branch '$branch' (" . substr( $local_before_sha, 0, 10 ) . ") has unpushed commits not present on $origin/$branch or $upstream/$branch. Push or reconcile locally first.\n";
        exit 1;
    }
}

my $rewrote_history = 0;

if ( $docs_range ne '' ) {
    my ( $co_rc, $co_out ) = run_git( 'checkout', '-B', $branch, $upstream_ref );
    if ( $co_rc != 0 ) {
        print STDERR "[FAIL] Failed to reset '$branch' to $upstream/$branch:\n$co_out";
        exit 1;
    }
    if (@docs_commits) {
        print "Cherry-picking " . scalar(@docs_commits) . " commit(s) from '$docs_range' onto $upstream/$branch...\n";
        my ( $cp_rc, $cp_out ) = run_git( 'cherry-pick', @docs_commits );
        if ( $cp_rc != 0 ) {
            run_git( 'cherry-pick', '--abort' );
            if ( defined $local_before_sha ) {
                run_git( 'reset', '--hard', $local_before_sha );
            }
            print STDERR "[FAIL] Cherry-pick conflict for --docs-range '$docs_range'; aborted and restored '$branch':\n$cp_out";
            exit 1;
        }
    }
    $rewrote_history = !is_ancestor( $origin_ref, $branch );
}
elsif ($origin_ancestor_of_upstream) {
    ensure_branch_checked_out( $branch, $origin_ref );
    my $cur_sha = rev_parse_commit("refs/heads/$branch");
    if ( defined $cur_sha && $cur_sha eq $upstream_sha ) {
        print "[OK] Local '$branch' is already at $upstream/$branch ($upstream_short).\n";
    }
    else {
        print "Fast-forwarding '$branch' to $upstream/$branch ($upstream_short)...\n";
        my ( $ff_rc, $ff_out ) = run_git( 'merge', '--ff-only', $upstream_ref );
        if ( $ff_rc != 0 ) {
            print STDERR "[FAIL] Fast-forward merge to $upstream/$branch failed:\n$ff_out";
            exit 1;
        }
    }
}
elsif ($upstream_ancestor_of_origin) {
    ensure_branch_checked_out( $branch, $origin_ref );
    my $cur_sha = rev_parse_commit("refs/heads/$branch");
    if ( defined $cur_sha && $cur_sha ne $origin_sha ) {
        if ( is_ancestor( $cur_sha, $origin_ref ) ) {
            print "Fast-forwarding local '$branch' to $origin/$branch ($origin_short)...\n";
            my ( $ff_rc, $ff_out ) = run_git( 'merge', '--ff-only', $origin_ref );
            if ( $ff_rc != 0 ) {
                print STDERR "[FAIL] Fast-forward alignment to $origin/$branch failed:\n$ff_out";
                exit 1;
            }
        }
    }
    print "[OK] $upstream/$branch is already an ancestor of '$branch'.\n";
}
elsif ($local_already_synced) {
    ensure_branch_checked_out( $branch, $upstream_ref );
    $rewrote_history = !is_ancestor( $origin_ref, $branch );
    print "[OK] Local '$branch' is already synchronized onto $upstream/$branch ($upstream_short).\n";
}
else {
    # Diverged: behind > 0 and ahead > 0
    ensure_branch_checked_out( $branch, $origin_ref );
    my $cur_sha = rev_parse_commit("refs/heads/$branch");
    if ( defined $cur_sha && $cur_sha ne $origin_sha ) {
        my ( $align_rc, $align_out ) = run_git( 'merge', '--ff-only', $origin_ref );
        if ( $align_rc != 0 ) {
            print STDERR "[FAIL] Cannot align local '$branch' to $origin/$branch before rebase:\n$align_out";
            exit 1;
        }
    }

    if ($preserve_commits) {
        print "Rebasing $upstream/$branch..$origin/$branch ($ahead commit(s)) onto $upstream/$branch ($upstream_short)...\n";
        my ( $rb_rc, $rb_out ) = run_git( 'rebase', $upstream_ref, $branch );
        if ( $rb_rc != 0 ) {
            run_git( 'rebase', '--abort' );
            print STDERR "[FAIL] Rebase conflict encountered; aborted rebase to leave repository clean:\n$rb_out";
            exit 1;
        }
        $rewrote_history = 1;
    }
    else {
        print "Resetting '$branch' to $upstream/$branch (--no-preserve-commits)...\n";
        my ( $rs_rc, $rs_out ) = run_git( 'reset', '--hard', $upstream_ref );
        if ( $rs_rc != 0 ) {
            print STDERR "[FAIL] Failed to reset '$branch' to $upstream/$branch:\n$rs_out";
            exit 1;
        }
        $rewrote_history = 1;
    }
}

# 6. Post-sync ancestry verification
unless ( is_ancestor( $upstream_ref, $branch ) ) {
    print STDERR "[FAIL] Post-sync verification failed: $upstream/$branch is not an ancestor of '$branch'.\n";
    exit 1;
}

my ( $behind_after, $ahead_after ) = ahead_behind_counts( $upstream_ref, $branch );
my $final_sha   = rev_parse_commit("refs/heads/$branch");
my $final_short = defined $final_sha ? substr( $final_sha, 0, 10 ) : 'unknown';

if ( $behind_after != 0 ) {
    print STDERR "[FAIL] Post-sync verification failed: '$branch' is still $behind_after commit(s) behind $upstream/$branch.\n";
    exit 1;
}

print "[OK] Verified: $upstream/$branch is an ancestor of '$branch' ($final_short; ahead $ahead_after, behind $behind_after).\n";

# 7. Optional push to <origin>
if ($do_push) {
    my @push_cmd = ( 'push' );
    if ( $rewrote_history && !is_ancestor( $origin_ref, $branch ) ) {
        push @push_cmd, "--force-with-lease=$branch:$origin_sha";
    }
    push @push_cmd, $origin, $branch;
    print "Pushing '$branch' to '$origin'...\n";
    my ( $p_rc, $p_out ) = run_git(@push_cmd);
    if ( $p_rc != 0 ) {
        print STDERR "[FAIL] Failed to push '$branch' to '$origin':\n$p_out";
        exit 1;
    }
    print "[OK] Pushed '$branch' to '$origin'.\n";
}
else {
    my $hint = $rewrote_history ? " (re-run with --push to update $origin/$branch using --force-with-lease)" : " (re-run with --push to update $origin/$branch)";
    print "[OK] Local-only sync complete$hint.\n";
}

exit 0;
