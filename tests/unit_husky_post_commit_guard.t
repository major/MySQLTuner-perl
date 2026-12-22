#!/usr/bin/env perl
# ===========================================================================
# Test:        unit_husky_post_commit_guard.t
# Description: Unit tests validating .husky/post-commit guard against active
#              rebase, merge, cherry-pick, and revert states in both standard
#              repositories and linked git worktree checkouts.
# Author:      Jean-Marie Renouard / Antigravity
# Project:     MySQLTuner-perl
# ===========================================================================
use strict;
use warnings;
use Test::More;
use FindBin;
use File::Spec;
use File::Temp qw(tempdir);
use File::Path qw(make_path remove_tree);
use Cwd qw(abs_path getcwd);

my $PROJECT_ROOT = abs_path( File::Spec->catdir( $FindBin::Bin, '..' ) );
my $HOOK_PATH    = File::Spec->catfile( $PROJECT_ROOT, '.husky', 'post-commit' );

if ( !-f $HOOK_PATH ) {
    plan skip_all => '.husky/post-commit not present in minimal/tarball build';
}

my $HAS_GIT = ( system( 'sh', '-c', 'command -v git >/dev/null 2>&1' ) == 0 );
my $SKIP_MSG_RE =
  qr/\QHusky [post-commit]: Active rebase\/merge operation detected; skipping auto-regeneration.\E/;

sub _sanitized_git_env {
    my %env = %ENV;
    for my $k ( grep { /^GIT_/ } keys %env ) {
        delete $env{$k};
    }
    $env{GIT_CONFIG_GLOBAL}   = '/dev/null';
    $env{GIT_CONFIG_NOSYSTEM} = '1';
    return %env;
}

sub run_cmd_capture {
    my ( $dir, $env_ref, @cmd ) = @_;
    my $orig_cwd = getcwd();
    chdir($dir) or die "Cannot chdir to $dir: $!";

    my ( $rc, $out );
    {
        local %ENV = %{$env_ref};
        my $pid = open( my $pipe, '-|' );
        die "Cannot fork: $!" unless defined $pid;
        if ( $pid == 0 ) {
            open STDERR, '>&', \*STDOUT or die "Cannot dup STDERR: $!";
            exec(@cmd) or die "Cannot exec $cmd[0]: $!";
        }
        local $/;
        $out = <$pipe>;
        $out = '' unless defined $out;
        close $pipe;
        $rc = $? >> 8;
    }

    chdir($orig_cwd) or die "Cannot restore cwd $orig_cwd: $!";
    return ( $rc, $out );
}

sub run_git {
    my ( $dir, @args ) = @_;
    my %env = _sanitized_git_env();
    return run_cmd_capture( $dir, \%env, 'git', @args );
}

sub write_file_text {
    my ( $path, $content ) = @_;
    open my $fh, '>', $path or die "Cannot write $path: $!";
    print $fh $content;
    close $fh or die "Cannot close $path: $!";
}

sub create_mock_make {
    my ($sandbox) = @_;
    my $mock_bin = File::Spec->catdir( $sandbox, 'mock_bin' );
    make_path($mock_bin);

    my $make_stub = File::Spec->catfile( $mock_bin, 'make' );
    write_file_text(
        $make_stub,
        "#!/bin/sh\nprintf '%s\\n' \"\$*\" >> \"\$MOCK_MAKE_LOG\"\nexit 0\n"
    );
    chmod( 0755, $make_stub ) or die "Cannot chmod $make_stub: $!";

    my $log_file = File::Spec->catfile( $sandbox, 'make_invocations.log' );
    return ( $mock_bin, $log_file );
}

sub create_git_sandbox {
    my ($sandbox) = @_;
    my $repo_dir = File::Spec->catdir( $sandbox, 'repo' );
    make_path($repo_dir);

    my ( $rc, $out ) = run_git( $repo_dir, 'init', '-q' );
    die "git init failed: $out" if $rc != 0;

    for my $cfg (
        [ 'user.name',      'Test User' ],
        [ 'user.email',     'test@example.com' ],
        [ 'commit.gpgsign', 'false' ],
        [ 'core.hooksPath', '/dev/null' ],
      )
    {
        ( $rc, $out ) = run_git( $repo_dir, 'config', @{$cfg} );
        die "git config @{$cfg} failed: $out" if $rc != 0;
    }

    # Commit 1: root commit so subsequent commits have a parent for git diff-tree
    write_file_text( File::Spec->catfile( $repo_dir, 'README.md' ), "initial\n" );
    ( $rc, $out ) = run_git( $repo_dir, 'add', 'README.md' );
    die "git add README.md failed: $out" if $rc != 0;
    ( $rc, $out ) = run_git( $repo_dir, 'commit', '-q', '-m', 'chore: initial commit' );
    die "git initial commit failed: $out" if $rc != 0;

    # Commit 2: modify both mysqltuner.pl and Changelog
    write_file_text( File::Spec->catfile( $repo_dir, 'mysqltuner.pl' ), "#!/usr/bin/env perl\n" );
    write_file_text( File::Spec->catfile( $repo_dir, 'Changelog' ),     "2.9.5\n- feat: test\n" );
    ( $rc, $out ) = run_git( $repo_dir, 'add', 'mysqltuner.pl', 'Changelog' );
    die "git add files failed: $out" if $rc != 0;
    ( $rc, $out ) = run_git( $repo_dir, 'commit', '-q', '-m', 'feat: update mysqltuner and changelog' );
    die "git second commit failed: $out" if $rc != 0;

    return $repo_dir;
}

sub run_post_commit_hook {
    my ( $repo_dir, $mock_bin, $log_file ) = @_;
    unlink $log_file if -e $log_file;

    my %env = _sanitized_git_env();
    $env{MOCK_MAKE_LOG} = $log_file;
    $env{PATH}          = $mock_bin . ':' . ( $env{PATH} // '' );

    my ( $rc, $out ) = run_cmd_capture( $repo_dir, \%env, $HOOK_PATH );

    my @targets;
    if ( -f $log_file ) {
        open my $fh, '<', $log_file or die "Cannot read $log_file: $!";
        while ( my $line = <$fh> ) {
            chomp $line;
            push @targets, $line if length $line;
        }
        close $fh;
    }

    return ( $rc, $out, \@targets );
}

# --- Subtest 1: Syntax, executable permission, and LF line endings ---
subtest 'Subtest 1: Hook syntax, executable bit, and Unix LF line endings' => sub {
    plan tests => 5;

    ok( -f $HOOK_PATH, '.husky/post-commit exists' );
    ok( -x $HOOK_PATH, '.husky/post-commit has executable bit set' );

    my %env = %ENV;
    my ( $rc, $out ) = run_cmd_capture( $PROJECT_ROOT, \%env, 'sh', '-n', $HOOK_PATH );
    is( $rc, 0, 'sh -n .husky/post-commit passes syntax check' ) or diag($out);

    open my $fh, '<:raw', $HOOK_PATH or die "Cannot open $HOOK_PATH: $!";
    my $raw = do { local $/; <$fh> };
    close $fh;

    unlike( $raw, qr/\r/, '.husky/post-commit uses Unix LF line endings (no CR bytes)' );
    like( $raw, qr{\A#!/bin/sh\n}, '.husky/post-commit starts with POSIX #!/bin/sh shebang' );
};

# --- Subtest 2: Active .git/rebase-merge directory skips make ---
subtest 'Subtest 2: Active .git/rebase-merge skips make auto-regeneration' => sub {
    plan skip_all => 'git binary not available' unless $HAS_GIT;
    plan tests    => 3;

    my $sandbox = tempdir( CLEANUP => 1 );
    my ( $mock_bin, $log_file ) = create_mock_make($sandbox);
    my $repo_dir = create_git_sandbox($sandbox);

    my $rebase_merge = File::Spec->catdir( $repo_dir, '.git', 'rebase-merge' );
    make_path($rebase_merge);

    my ( $rc, $out, $targets ) = run_post_commit_hook( $repo_dir, $mock_bin, $log_file );
    is( $rc, 0, 'Hook exits 0 when .git/rebase-merge exists' ) or diag($out);
    like( $out, $SKIP_MSG_RE, 'Hook prints active rebase/merge skip notice' );
    is_deeply( $targets, [], 'No make targets invoked while .git/rebase-merge exists' );
};

# --- Subtest 3: Active .git/rebase-apply directory skips make ---
subtest 'Subtest 3: Active .git/rebase-apply skips make auto-regeneration' => sub {
    plan skip_all => 'git binary not available' unless $HAS_GIT;
    plan tests    => 3;

    my $sandbox = tempdir( CLEANUP => 1 );
    my ( $mock_bin, $log_file ) = create_mock_make($sandbox);
    my $repo_dir = create_git_sandbox($sandbox);

    my $rebase_apply = File::Spec->catdir( $repo_dir, '.git', 'rebase-apply' );
    make_path($rebase_apply);

    my ( $rc, $out, $targets ) = run_post_commit_hook( $repo_dir, $mock_bin, $log_file );
    is( $rc, 0, 'Hook exits 0 when .git/rebase-apply exists' ) or diag($out);
    like( $out, $SKIP_MSG_RE, 'Hook prints active rebase/merge skip notice' );
    is_deeply( $targets, [], 'No make targets invoked while .git/rebase-apply exists' );
};

# --- Subtest 4: Active MERGE_HEAD / CHERRY_PICK_HEAD / REVERT_HEAD skips make ---
subtest 'Subtest 4: Active MERGE_HEAD, CHERRY_PICK_HEAD, and REVERT_HEAD skip make' => sub {
    plan skip_all => 'git binary not available' unless $HAS_GIT;
    plan tests    => 9;

    my $sandbox = tempdir( CLEANUP => 1 );
    my ( $mock_bin, $log_file ) = create_mock_make($sandbox);
    my $repo_dir = create_git_sandbox($sandbox);

    for my $state_file (qw(MERGE_HEAD CHERRY_PICK_HEAD REVERT_HEAD)) {
        my $marker_path = File::Spec->catfile( $repo_dir, '.git', $state_file );
        write_file_text( $marker_path, "0123456789abcdef0123456789abcdef01234567\n" );

        my ( $rc, $out, $targets ) = run_post_commit_hook( $repo_dir, $mock_bin, $log_file );
        is( $rc, 0, "Hook exits 0 when .git/$state_file exists" ) or diag($out);
        like( $out, $SKIP_MSG_RE, "Hook prints skip notice when .git/$state_file exists" );
        is_deeply( $targets, [], "No make targets invoked while .git/$state_file exists" );

        unlink $marker_path or die "Cannot unlink $marker_path: $!";
    }
};

# --- Subtest 5: Normal commit invokes expected make targets ---
subtest 'Subtest 5: Normal commit modifying mysqltuner.pl and Changelog invokes make targets' => sub {
    plan skip_all => 'git binary not available' unless $HAS_GIT;
    plan tests    => 6;

    my $sandbox = tempdir( CLEANUP => 1 );
    my ( $mock_bin, $log_file ) = create_mock_make($sandbox);
    my $repo_dir = create_git_sandbox($sandbox);

    my ( $rc, $out, $targets ) = run_post_commit_hook( $repo_dir, $mock_bin, $log_file );
    is( $rc, 0, 'Hook exits 0 on normal commit modifying mysqltuner.pl and Changelog' ) or diag($out);
    unlike( $out, $SKIP_MSG_RE, 'Normal commit does not trigger rebase/merge skip notice' );
    like( $out, qr/Triggering USAGE\.md regeneration/, 'Normal commit logs USAGE.md regeneration' );
    like( $out, qr/Triggering release notes regeneration/, 'Normal commit logs release notes regeneration' );
    is_deeply(
        $targets,
        [ 'generate_usage', 'generate_release_notes' ],
        'Normal commit invokes generate_usage and generate_release_notes in order'
    );

    # Unrelated file commit should not invoke make at all
    write_file_text( File::Spec->catfile( $repo_dir, 'README.md' ), "updated\n" );
    my ( $arc, $aout ) = run_git( $repo_dir, 'add', 'README.md' );
    die "git add failed: $aout" if $arc != 0;
    my ( $crc, $cout ) = run_git( $repo_dir, 'commit', '-q', '-m', 'docs: update README' );
    die "git commit failed: $cout" if $crc != 0;

    my ( $rc2, $out2, $targets2 ) = run_post_commit_hook( $repo_dir, $mock_bin, $log_file );
    is_deeply( $targets2, [], 'Commit touching neither mysqltuner.pl nor Changelog invokes no make targets' )
      or diag("rc=$rc2 out=$out2");
};

# --- Subtest 6: Linked git worktree checkout detects rebase-merge via git rev-parse --git-dir ---
subtest 'Subtest 6: Linked git worktree detects rebase-merge inside worktree git-dir' => sub {
    plan skip_all => 'git binary not available' unless $HAS_GIT;
    plan tests    => 8;

    my $sandbox = tempdir( CLEANUP => 1 );
    my ( $mock_bin, $log_file ) = create_mock_make($sandbox);
    my $repo_dir = create_git_sandbox($sandbox);

    my $wt_dir = File::Spec->catdir( $sandbox, 'linked_wt' );
    my ( $wrc, $wout ) = run_git( $repo_dir, 'worktree', 'add', '-q', '-b', 'wt-guard-test', $wt_dir );
    die "git worktree add failed: $wout" if $wrc != 0;

    my $wt_dot_git = File::Spec->catfile( $wt_dir, '.git' );
    ok( -f $wt_dot_git && !-d $wt_dot_git, 'Linked worktree .git is a gitfile, not a directory' );

    # Commit changes to both mysqltuner.pl and Changelog inside the linked worktree
    write_file_text( File::Spec->catfile( $wt_dir, 'mysqltuner.pl' ), "#!/usr/bin/env perl\n# wt\n" );
    write_file_text( File::Spec->catfile( $wt_dir, 'Changelog' ),     "2.9.5\n- feat: wt test\n" );
    my ( $arc, $aout ) = run_git( $wt_dir, 'add', 'mysqltuner.pl', 'Changelog' );
    die "worktree git add failed: $aout" if $arc != 0;
    my ( $crc, $cout ) = run_git( $wt_dir, 'commit', '-q', '-m', 'feat: worktree commit' );
    die "worktree git commit failed: $cout" if $crc != 0;

    my ( $grc, $wt_git_dir ) = run_git( $wt_dir, 'rev-parse', '--git-dir' );
    chomp $wt_git_dir;
    is( $grc, 0, 'git rev-parse --git-dir succeeds inside linked worktree' ) or diag($wt_git_dir);

    my $abs_wt_git_dir =
      File::Spec->file_name_is_absolute($wt_git_dir)
      ? $wt_git_dir
      : File::Spec->catdir( $wt_dir, $wt_git_dir );
    ok( -d $abs_wt_git_dir, 'Resolved worktree git-dir exists as a directory' );

    my $wt_rebase_merge = File::Spec->catdir( $abs_wt_git_dir, 'rebase-merge' );
    make_path($wt_rebase_merge);

    my ( $rc, $out, $targets ) = run_post_commit_hook( $wt_dir, $mock_bin, $log_file );
    is( $rc, 0, 'Hook exits 0 in linked worktree with active rebase-merge' ) or diag($out);
    like( $out, $SKIP_MSG_RE, 'Hook prints skip notice in linked worktree with active rebase-merge' );
    is_deeply( $targets, [], 'No make targets invoked in linked worktree during rebase-merge' );

    # Removing rebase-merge restores normal hook execution inside the linked worktree
    remove_tree($wt_rebase_merge);
    my ( $rc2, $out2, $targets2 ) = run_post_commit_hook( $wt_dir, $mock_bin, $log_file );
    is( $rc2, 0, 'Hook exits 0 in linked worktree after rebase-merge completes' ) or diag($out2);
    is_deeply(
        $targets2,
        [ 'generate_usage', 'generate_release_notes' ],
        'Linked worktree normal commit triggers both make targets once rebase-merge is cleared'
    );
};

done_testing();
