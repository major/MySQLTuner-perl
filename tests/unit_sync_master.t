#!/usr/bin/env perl
# ===========================================================================
# Test:        unit_sync_master.t
# Description: Validates build/sync_master_post_release.pl across isolated
#              bare upstream/origin/work Git sandboxes.
# ===========================================================================
use strict;
use warnings;
use Test::More;
use FindBin;
use File::Spec;
use File::Temp qw(tempdir);
use File::Path qw(make_path);
use File::Basename qw(dirname);
use Cwd qw(getcwd abs_path);

plan tests => 5;

my $PROJECT_ROOT = abs_path( File::Spec->catdir( $FindBin::Bin, '..' ) );
my $SCRIPT       = File::Spec->catfile( $PROJECT_ROOT, 'build', 'sync_master_post_release.pl' );
my $HEADER_CHECK = File::Spec->catfile( $PROJECT_ROOT, 'build', 'check_build_headers.pl' );

sub run_cmd_in_dir {
    my ( $dir, @cmd ) = @_;
    my $orig = getcwd();
    chdir($dir) or die "Cannot chdir to $dir: $!";

    my $pid = open( my $fh, '-|' );
    die "Cannot fork: $!" unless defined $pid;
    if ( $pid == 0 ) {
        delete @ENV{qw(
            GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_OBJECT_DIRECTORY
            GIT_COMMON_DIR GIT_ALTERNATE_OBJECT_DIRECTORIES
        )};
        $ENV{GIT_CONFIG_NOSYSTEM} = 1;
        $ENV{GIT_CONFIG_GLOBAL}   = File::Spec->devnull();
        open( STDERR, '>&', \*STDOUT ) or exit 127;
        exec(@cmd) or do {
            print STDOUT "Failed to exec @cmd: $!\n";
            exit 127;
        };
    }
    my $out = do { local $/; <$fh> };
    $out = '' unless defined $out;
    close($fh);
    my $rc = $? >> 8;

    chdir($orig) or die "Cannot restore cwd $orig: $!";
    return ( $rc, $out );
}

sub must_git {
    my ( $dir, @args ) = @_;
    my ( $rc, $out ) = run_cmd_in_dir( $dir, 'git', @args );
    die "git @args failed in $dir (rc=$rc):\n$out" if $rc != 0;
    return $out;
}

sub write_text_file {
    my ( $path, $content ) = @_;
    my $parent = dirname($path);
    make_path($parent) unless -d $parent;
    open my $fh, '>', $path or die "Cannot write $path: $!";
    print {$fh} $content;
    close $fh;
}

sub read_text_file {
    my ($path) = @_;
    open my $fh, '<', $path or die "Cannot read $path: $!";
    my $content = do { local $/; <$fh> };
    close $fh;
    return $content;
}

sub git_rev {
    my ( $dir, $ref ) = @_;
    my $sha = must_git( $dir, 'rev-parse', $ref );
    $sha =~ s/^\s+|\s+$//g;
    return $sha;
}

sub setup_sandbox_repos {
    my $base          = tempdir( CLEANUP => 1 );
    my $upstream_bare = File::Spec->catdir( $base, 'upstream.git' );
    my $origin_bare   = File::Spec->catdir( $base, 'origin.git' );
    my $seed_dir      = File::Spec->catdir( $base, 'seed' );
    my $work_dir      = File::Spec->catdir( $base, 'work' );

    mkdir $upstream_bare or die "mkdir $upstream_bare: $!";
    mkdir $origin_bare   or die "mkdir $origin_bare: $!";
    mkdir $seed_dir      or die "mkdir $seed_dir: $!";

    must_git( $upstream_bare, 'init', '--bare', '-q' );
    must_git( $upstream_bare, 'symbolic-ref', 'HEAD', 'refs/heads/master' );

    must_git( $origin_bare, 'init', '--bare', '-q' );
    must_git( $origin_bare, 'symbolic-ref', 'HEAD', 'refs/heads/master' );

    must_git( $seed_dir, 'init', '-q' );
    must_git( $seed_dir, 'symbolic-ref', 'HEAD', 'refs/heads/master' );
    must_git( $seed_dir, 'config', 'user.name',  'Test Seed' );
    must_git( $seed_dir, 'config', 'user.email', 'seed@example.com' );
    must_git( $seed_dir, 'config', 'commit.gpgsign', 'false' );

    write_text_file( File::Spec->catfile( $seed_dir, 'README.md' ), "base v1.0\n" );
    must_git( $seed_dir, 'add', 'README.md' );
    must_git( $seed_dir, 'commit', '-q', '-m', 'chore: initial base release' );
    must_git( $seed_dir, 'remote', 'add', 'upstream', $upstream_bare );
    must_git( $seed_dir, 'remote', 'add', 'origin',   $origin_bare );
    must_git( $seed_dir, 'push', '-q', 'upstream', 'master' );
    must_git( $seed_dir, 'push', '-q', 'origin',   'master' );

    must_git( $base, 'clone', '-q', $origin_bare, $work_dir );
    must_git( $work_dir, 'config', 'user.name',  'Test Worker' );
    must_git( $work_dir, 'config', 'user.email', 'worker@example.com' );
    must_git( $work_dir, 'config', 'commit.gpgsign', 'false' );
    must_git( $work_dir, 'remote', 'add', 'upstream', $upstream_bare );
    must_git( $work_dir, 'fetch', '-q', 'upstream' );

    return {
        base          => $base,
        upstream_bare => $upstream_bare,
        origin_bare   => $origin_bare,
        work          => $work_dir,
    };
}

sub push_commit_to_bare {
    my ( $sandbox, $bare_key, $helper_name, $rel_file, $content, $msg ) = @_;
    my $bare_path  = $sandbox->{$bare_key};
    my $helper_dir = File::Spec->catdir( $sandbox->{base}, $helper_name );

    unless ( -d $helper_dir ) {
        must_git( $sandbox->{base}, 'clone', '-q', $bare_path, $helper_dir );
        must_git( $helper_dir, 'config', 'user.name',  'Remote Committer' );
        must_git( $helper_dir, 'config', 'user.email', 'remote@example.com' );
        must_git( $helper_dir, 'config', 'commit.gpgsign', 'false' );
    }
    else {
        must_git( $helper_dir, 'pull', '--ff-only', '-q', 'origin', 'master' );
    }

    write_text_file( File::Spec->catfile( $helper_dir, $rel_file ), $content );
    must_git( $helper_dir, 'add', $rel_file );
    must_git( $helper_dir, 'commit', '-q', '-m', $msg );
    must_git( $helper_dir, 'push', '-q', 'origin', 'master' );
    return git_rev( $helper_dir, 'HEAD' );
}

# --- Subtest 1: Compilation, Build Header Compliance & Core-Perl-Only ---
subtest 'Compilation, Compliant Build Header & Core-Perl-Only Dependencies' => sub {
    plan tests => 6;

    ok( -f $SCRIPT, "build/sync_master_post_release.pl exists" );
    ok( -x $SCRIPT, "build/sync_master_post_release.pl is executable" );

    my ( $wc_rc, $wc_out ) = run_cmd_in_dir( $PROJECT_ROOT, 'perl', '-wc', $SCRIPT );
    is( $wc_rc, 0, "perl -wc exits with 0" ) or diag($wc_out);
    like( $wc_out, qr/\Asyntax OK\s*\z|sync_master_post_release\.pl syntax OK\s*\z/, "perl -wc passes with zero warnings" )
      or diag($wc_out);

    my ( $hdr_rc, $hdr_out ) = run_cmd_in_dir( $PROJECT_ROOT, 'perl', $HEADER_CHECK );
    is( $hdr_rc, 0, "build/check_build_headers.pl passes (exit 0)" ) or diag($hdr_out);

    open my $fh, '<', $SCRIPT or die "Cannot open $SCRIPT: $!";
    my @non_core;
    while ( my $line = <$fh> ) {
        if ( $line =~ /^\s*use\s+([A-Za-z0-9_:]+)/ ) {
            my $mod = $1;
            push @non_core, $mod
              unless $mod =~ /^(?:strict|warnings|Getopt::Long|File::Spec|Cwd|FindBin)$/;
        }
    }
    close $fh;
    is( scalar(@non_core), 0, "sync_master_post_release.pl uses only allowed Core Perl modules" )
      or diag( "Unexpected modules: " . join( ', ', @non_core ) );
};

# --- Subtest 2: --help and --dry-run Read-Only Inspection ---
subtest '--help and --dry-run Inspect Ahead/Behind Without Mutating Working Repo' => sub {
    plan tests => 10;

    my ( $help_rc, $help_out ) = run_cmd_in_dir( $PROJECT_ROOT, 'perl', $SCRIPT, '--help' );
    is( $help_rc, 0, "--help exits with 0" ) or diag($help_out);
    like( $help_out, qr/--dry-run.*--upstream.*--origin.*--branch.*--push/s, "--help documents core CLI options" );

    my $sb = setup_sandbox_repos();
    push_commit_to_bare( $sb, 'upstream_bare', 'up_work', 'upstream_1.txt', "u1\n", 'feat: upstream commit 1' );
    push_commit_to_bare( $sb, 'upstream_bare', 'up_work', 'upstream_2.txt', "u2\n", 'fix: upstream commit 2' );
    push_commit_to_bare( $sb, 'origin_bare',   'or_work', 'docs/fork_only.md', "# Fork doc\n", 'docs: fork-only note' );

    my $work_head_before   = git_rev( $sb->{work},        'HEAD' );
    my $work_master_before = git_rev( $sb->{work},        'refs/heads/master' );
    my $origin_before      = git_rev( $sb->{origin_bare}, 'refs/heads/master' );

    my ( $dr_rc, $dr_out ) = run_cmd_in_dir( $sb->{work}, 'perl', $SCRIPT, '--dry-run' );
    is( $dr_rc, 0, "--dry-run exits with 0" ) or diag($dr_out);
    like( $dr_out, qr/1 commit\(s\) ahead,\s*2 commit\(s\) behind/, "--dry-run reports accurate ahead/behind counts" );
    like( $dr_out, qr/\[DRY-RUN\].*rebase/i, "--dry-run reports planned rebase action" );

    is( git_rev( $sb->{work},        'HEAD' ),              $work_head_before,   "--dry-run does not mutate HEAD" );
    is( git_rev( $sb->{work},        'refs/heads/master' ), $work_master_before, "--dry-run does not mutate local master" );
    is( git_rev( $sb->{origin_bare}, 'refs/heads/master' ), $origin_before,      "--dry-run does not mutate origin remote" );

    # --dry-run on dirty working tree reports clearly without mutating
    write_text_file( File::Spec->catfile( $sb->{work}, 'README.md' ), "dirty change\n" );
    my ( $dirty_dr_rc, $dirty_dr_out ) = run_cmd_in_dir( $sb->{work}, 'perl', $SCRIPT, '--dry-run' );
    is( $dirty_dr_rc, 0, "--dry-run on dirty working tree exits 0 after reporting warning" ) or diag($dirty_dr_out);
    like( $dirty_dr_out, qr/\[WARN\].*uncommitted changes/i, "--dry-run reports dirty working tree clearly" );
};

# --- Subtest 3: Refuses to Run on Dirty Working Tree ---
subtest 'Refuses to Run on Dirty Working Tree' => sub {
    plan tests => 3;

    my $sb = setup_sandbox_repos();
    push_commit_to_bare( $sb, 'upstream_bare', 'up_work', 'upstream_new.txt', "new\n", 'feat: upstream change' );

    my $head_before = git_rev( $sb->{work}, 'HEAD' );
    write_text_file( File::Spec->catfile( $sb->{work}, 'README.md' ), "uncommitted local edit\n" );

    my ( $rc, $out ) = run_cmd_in_dir( $sb->{work}, 'perl', $SCRIPT );
    cmp_ok( $rc, '!=', 0, "Exits non-zero when working tree has uncommitted changes" );
    like( $out, qr/\[FAIL\].*uncommitted changes/i, "Error message reports uncommitted changes" );
    is( git_rev( $sb->{work}, 'HEAD' ), $head_before, "HEAD remains untouched after dirty-tree refusal" );
};

# --- Subtest 4: Clean Fast-Forward When origin/master Is Behind upstream/master ---
subtest 'Clean Fast-Forward When origin/master Is Behind upstream/master' => sub {
    plan tests => 8;

    my $sb = setup_sandbox_repos();
    my $up_sha = push_commit_to_bare( $sb, 'upstream_bare', 'up_work', 'release_v2.txt', "v2.0\n", 'chore: upstream release v2.0' );
    my $origin_before = git_rev( $sb->{origin_bare}, 'refs/heads/master' );

    my ( $rc, $out ) = run_cmd_in_dir( $sb->{work}, 'perl', $SCRIPT );
    is( $rc, 0, "Fast-forward sync exits 0" ) or diag($out);
    like( $out, qr/Fast-forwarding 'master' to upstream\/master/i, "Reports fast-forward sync" );
    is( git_rev( $sb->{work}, 'refs/heads/master' ), $up_sha, "Local master matches upstream/master SHA" );

    my ($anc_rc) = run_cmd_in_dir( $sb->{work}, 'git', 'merge-base', '--is-ancestor', 'upstream/master', 'master' );
    is( $anc_rc, 0, "upstream/master is an ancestor of local master" );
    ok( -f File::Spec->catfile( $sb->{work}, 'release_v2.txt' ), "Upstream release file present after fast-forward" );
    is( git_rev( $sb->{origin_bare}, 'refs/heads/master' ), $origin_before, "Default local-only sync does not push to origin" );

    # Explicit --push updates origin bare repo
    my ( $push_rc, $push_out ) = run_cmd_in_dir( $sb->{work}, 'perl', $SCRIPT, '--push' );
    is( $push_rc, 0, "Re-running with --push exits 0" ) or diag($push_out);
    is( git_rev( $sb->{origin_bare}, 'refs/heads/master' ), $up_sha, "--push fast-forwards origin/master to upstream/master" );
};

# --- Subtest 5: Clean Rebase When origin/master Diverged With Fork-Only Docs ---
subtest 'Clean Rebase Onto upstream/master Preserving Fork-Only Docs' => sub {
    plan tests => 11;

    my $sb = setup_sandbox_repos();
    push_commit_to_bare( $sb, 'upstream_bare', 'up_work', 'upstream_fix.txt', "upstream fix\n", 'fix: upstream patch' );
    push_commit_to_bare( $sb, 'origin_bare', 'or_work', 'docs/fork_guide.md', "# Fork Guide\n", 'docs: add fork guide' );
    push_commit_to_bare( $sb, 'origin_bare', 'or_work', 'docs/fork_notes.md', "# Fork Notes\n", 'docs: add fork notes' );

    # Align working clone with diverged origin/master before sync
    must_git( $sb->{work}, 'pull', '--ff-only', '-q', 'origin', 'master' );
    my $origin_before = git_rev( $sb->{origin_bare}, 'refs/heads/master' );

    my ( $rc, $out ) = run_cmd_in_dir( $sb->{work}, 'perl', $SCRIPT );
    is( $rc, 0, "Diverged rebase sync exits 0" ) or diag($out);
    like( $out, qr/Rebasing upstream\/master\.\.origin\/master/i, "Reports rebase of fork-only commits onto upstream/master" );

    my ($anc_rc) = run_cmd_in_dir( $sb->{work}, 'git', 'merge-base', '--is-ancestor', 'upstream/master', 'master' );
    is( $anc_rc, 0, "upstream/master is an ancestor of local master after rebase" );

    my ( $cnt_rc, $cnt_out ) = run_cmd_in_dir( $sb->{work}, 'git', 'rev-list', '--left-right', '--count', 'upstream/master...master' );
    $cnt_out =~ s/^\s+|\s+$//g;
    is( $cnt_rc,  0,      "git rev-list --left-right --count succeeds" );
    is( $cnt_out, "0\t2", "After rebase: behind == 0 and ahead == 2 fork-only commits" );

    is( read_text_file( File::Spec->catfile( $sb->{work}, 'upstream_fix.txt' ) ),      "upstream fix\n", "Upstream file preserved after rebase" );
    is( read_text_file( File::Spec->catfile( $sb->{work}, 'docs', 'fork_guide.md' ) ), "# Fork Guide\n", "Fork-only doc 1 preserved after rebase" );
    is( read_text_file( File::Spec->catfile( $sb->{work}, 'docs', 'fork_notes.md' ) ), "# Fork Notes\n", "Fork-only doc 2 preserved after rebase" );

    is( git_rev( $sb->{origin_bare}, 'refs/heads/master' ), $origin_before, "Default local-only rebase does not push to origin" );

    # Explicit --push updates diverged origin/master via --force-with-lease
    my ( $push_rc, $push_out ) = run_cmd_in_dir( $sb->{work}, 'perl', $SCRIPT, '--push' );
    my $local_rebased_sha = git_rev( $sb->{work}, 'refs/heads/master' );
    is( $push_rc, 0, "Re-running with --push after local rebase updates origin via --force-with-lease" )
      or diag($push_out);
    is( git_rev( $sb->{origin_bare}, 'refs/heads/master' ), $local_rebased_sha, "origin/master matches local rebased master after --push" );
};

done_testing();
