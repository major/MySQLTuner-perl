#!/usr/bin/env perl
# ===========================================================================
# Test:        tests/test_issue_1050.t
# Description: Hermetic clean-chroot & source tarball simulation tests for
#              Issue #1050:
#              1) challenge_m1_adversarial.t passes with no mysql/mariadb
#                 client binaries anywhere on PATH.
#              2) audit_specifications.pl preserves mtime & succeeds on a
#                 read-only (0444) QUALITY_AND_TESTING.md when unchanged.
#              3) stress_ci_doc_lint_adversarial.t passes gracefully via SKIP
#                 when python3 PyYAML is missing and .git is absent.
# ===========================================================================
use strict;
use warnings;
use Test::More;
use File::Basename qw(dirname);
use File::Spec;
use File::Temp qw(tempdir);
use File::Copy qw(copy);
use Cwd qw(abs_path);

my $PROJECT_ROOT = abs_path( File::Spec->catdir( dirname(__FILE__), '..' ) );

subtest 'Subtest 1: challenge_m1_adversarial.t succeeds without mysql/mysqladmin on PATH' => sub {
    my $clean_bin = tempdir( CLEANUP => 1 );
    for my $cmd (qw(perl sh bash uname id cat grep rm true false env which)) {
        chomp( my $resolved = `command -v $cmd 2>/dev/null` );
        if ( $resolved && -x $resolved ) {
            symlink( $resolved, File::Spec->catfile( $clean_bin, $cmd ) );
        }
    }

    local $ENV{PATH} = $clean_bin;
    my $has_mysqladmin = system('which mysqladmin >/dev/null 2>&1');
    isnt( $has_mysqladmin, 0, 'Isolated PATH contains no mysqladmin/mariadb-admin binary' );

    my $test_file = File::Spec->catfile( $PROJECT_ROOT, 'tests', 'challenge_m1_adversarial.t' );
    my $out       = `$^X "$test_file" 2>&1`;
    my $rc        = $? >> 8;
    is( $rc, 0, 'tests/challenge_m1_adversarial.t exits 0 without DB clients on PATH' ) or diag($out);
    unlike( $out, qr/Couldn't find an executable mysqladmin/i, 'No missing-mysqladmin failure in output' );
};

subtest 'Subtest 2: audit_specifications.pl preserves unchanged read-only QA file' => sub {
    my $tmp_dir = tempdir( CLEANUP => 1 );
    my $src_qa  = File::Spec->catfile( $PROJECT_ROOT, 'documentation', 'QUALITY_AND_TESTING.md' );
    my $tmp_qa  = File::Spec->catfile( $tmp_dir, 'QUALITY_AND_TESTING.md' );
    ok( copy( $src_qa, $tmp_qa ), 'Copied QUALITY_AND_TESTING.md into temp sandbox' );

    my $audit_script = File::Spec->catfile( $PROJECT_ROOT, 'build', 'audit_specifications.pl' );
    my $past_mtime   = time() - 3600;

    local $ENV{MYSQLTUNER_QA_FILE} = $tmp_qa;

    # Sync once in writable temp copy first in case working tree differs
    my $init_out = `$^X "$audit_script" 2>&1`;
    is( $? >> 8, 0, 'Initial sync to temp QA copy succeeds' ) or diag($init_out);

    # Pin mtime in the past and make read-only (0444) to prove zero writes on no-op
    utime( $past_mtime, $past_mtime, $tmp_qa ) or die "utime failed: $!";
    chmod( 0444, $tmp_qa ) or die "chmod 0444 failed: $!";
    my $before_mtime = ( stat($tmp_qa) )[9];

    my $noop_out = `$^X "$audit_script" 2>&1`;
    my $noop_rc  = $? >> 8;
    my $after_mtime = ( stat($tmp_qa) )[9];

    is( $noop_rc, 0, 'audit_specifications.pl exits 0 on read-only 0444 up-to-date QA file' ) or diag($noop_out);
    is( $after_mtime, $before_mtime, 'Unchanged QA file mtime is strictly preserved' );
    like( $noop_out, qr/already up to date/i, 'Logs no-op up-to-date confirmation' );

    # Restore write bit and verify real drift DOES get updated
    chmod( 0644, $tmp_qa ) or die "chmod 0644 failed: $!";
    open my $fh, '<', $tmp_qa or die $!;
    my $txt = do { local $/; <$fh> };
    close $fh;
    $txt =~ s/<!-- SPEC_TEST_MATRIX_START -->.*?<!-- SPEC_TEST_MATRIX_END -->/<!-- SPEC_TEST_MATRIX_START -->\nSTALE\n<!-- SPEC_TEST_MATRIX_END -->/s;
    open my $wfh, '>', $tmp_qa or die $!;
    print $wfh $txt;
    close $wfh;

    my $upd_out = `$^X "$audit_script" 2>&1`;
    is( $? >> 8, 0, 'audit_specifications.pl exits 0 when updating stale matrix' ) or diag($upd_out);
    like( $upd_out, qr/successfully updated/i, 'Logs update when matrix changed' );
    open my $rfh, '<', $tmp_qa or die $!;
    my $repaired = do { local $/; <$rfh> };
    close $rfh;
    unlike( $repaired, qr/^STALE$/m, 'Stale matrix marker was repaired' );
};

subtest 'Subtest 3: stress_ci_doc_lint_adversarial.t tolerates missing PyYAML and GIT_DIR=/nonexistent' => sub {
    my $py_dir = tempdir( CLEANUP => 1 );
    my $stub_yaml = File::Spec->catfile( $py_dir, 'yaml.py' );
    open my $yfh, '>', $stub_yaml or die "Cannot write $stub_yaml: $!";
    print $yfh "raise ModuleNotFoundError(\"Simulated missing PyYAML module\")\n";
    close $yfh;

    local $ENV{PYTHONPATH} = $py_dir;
    local $ENV{GIT_DIR}    = '/nonexistent';

    my $test_file = File::Spec->catfile( $PROJECT_ROOT, 'tests', 'stress_ci_doc_lint_adversarial.t' );
    my $out       = `$^X "$test_file" 2>&1`;
    my $rc        = $? >> 8;

    is( $rc, 0, 'stress_ci_doc_lint_adversarial.t exits 0 without PyYAML and without .git' ) or diag($out);
    like( $out, qr/# skip python3 PyYAML module not installed/i, 'Logs clean Test::More SKIP notice for missing PyYAML' );
};

done_testing();
