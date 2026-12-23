#!/usr/bin/env perl
# ===========================================================================
# Test:        unit_ci_gates.t
# Description: Validates CI quality gates, E2E isolation, Makefile targets,
#              dead artifact removal, and pull_request.yml DB matrix.
# Author:      Jean-Marie Renouard / Antigravity
# Project:     MySQLTuner-perl
# ===========================================================================
use strict;
use warnings;
use Test::More;
use FindBin;
use File::Spec;
use File::Temp qw(tempdir);
use Cwd qw(abs_path);

my $ROOT = abs_path( File::Spec->catdir( $FindBin::Bin, '..' ) );

sub slurp {
    my ($path) = @_;
    open my $fh, '<', $path or die "Cannot read $path: $!\n";
    local $/;
    my $content = <$fh>;
    close $fh;
    return $content;
}

subtest 'audit_tests.pl fails non-zero on uninitialized-value warnings' => sub {
    plan tests => 2;

    my $dir      = tempdir( CLEANUP => 1 );
    my $warn_t   = File::Spec->catfile( $dir, 'emit_warn.t' );
    open my $fh, '>', $warn_t or die "Cannot write $warn_t: $!\n";
    print {$fh} <<'EOF';
use strict;
use warnings;
use Test::More tests => 1;
my $x;
my $y = "val=$x";
ok(1, "test passed despite warning");
EOF
    close $fh;

    my $audit_pl = File::Spec->catfile( $ROOT, 'build', 'audit_tests.pl' );
    my $out = '';
    {
        local $ENV{AUDIT_TEST_CMD}             = "prove $warn_t";
        local $ENV{MYSQLTUNER_SKIP_GITLESS_SIM} = 1;
        $out = qx($^X "$audit_pl" 2>&1);
    }
    my $rc = $? >> 8;
    isnt( $rc, 0, 'audit_tests.pl exits non-zero when a test emits Use of uninitialized value' );
    like( $out, qr/Test Audit Gate: Detected \d+ warnings\/notices/, 'audit_tests.pl reports detected warning count' );
};

subtest 'e2e_mcp_server.t skips cleanly unless MYSQLTUNER_RUN_E2E=1' => sub {
    plan tests => 2;

    my $e2e_t = File::Spec->catfile( $ROOT, 'tests', 'e2e_mcp_server.t' );
    my $out   = '';
    {
        local $ENV{MYSQLTUNER_RUN_E2E};
        delete $ENV{MYSQLTUNER_RUN_E2E};
        local $ENV{RUN_E2E_TESTS};
        delete $ENV{RUN_E2E_TESTS};
        $out = qx($^X "$e2e_t" 2>&1);
    }
    my $rc = $? >> 8;
    is( $rc, 0, 'e2e_mcp_server.t exits 0 when MYSQLTUNER_RUN_E2E is unset' );
    like( $out, qr/^1\.\.0 # SKIP .*MYSQLTUNER_RUN_E2E=1/m, 'e2e_mcp_server.t emits TAP SKIP referencing MYSQLTUNER_RUN_E2E=1' );
};

subtest 'Dead build artifacts removed and Makefile targets hardened' => sub {
    plan tests => 7;

    for my $dead (qw(build/mysql_mariadb_cve_full.csv build/refactor_mocks.pl build/configimg.conf)) {
        ok( !-e File::Spec->catfile( $ROOT, $dead ), "$dead has been removed" );
    }

    my $makefile = slurp( File::Spec->catfile( $ROOT, 'Makefile' ) );
    like( $makefile, qr/^test-e2e:\s*test-mcp-e2e/m, 'Makefile defines test-e2e target' );
    like( $makefile, qr/^test-mcp-e2e:\s*\n(?:[^\n]*\n)*?\tMYSQLTUNER_RUN_E2E=1\s+prove/m, 'Makefile test-mcp-e2e sets MYSQLTUNER_RUN_E2E=1' );
    like( $makefile, qr/^check-tidy:\s*\n\t\@command -v perltidy/m, 'Makefile check-tidy guards for perltidy existence' );
    like( $makefile, qr/perltidy -npro -st -se mysqltuner\.pl/m, 'Makefile check-tidy runs perltidy -npro -st -se cleanly' );
};

subtest 'pull_request.yml targets supported MySQL 8.4 and MariaDB 11.4 and runs test-triage' => sub {
    plan tests => 6;

    my $wf = slurp( File::Spec->catfile( $ROOT, '.github', 'workflows', 'pull_request.yml' ) );
    like( $wf, qr/-\s+vendor:\s+MySQL\s*\n\s+image:\s+mysql\s*\n\s+version:\s+'8\.4'/m, 'pull_request.yml pairs vendor MySQL with image mysql:8.4' );
    like( $wf, qr/-\s+vendor:\s+MariaDB\s*\n\s+image:\s+mariadb\s*\n\s+version:\s+'11\.4'/m, 'pull_request.yml pairs vendor MariaDB with image mariadb:11.4' );
    unlike( $wf, qr/MYSQL_VERSION:\s*\[5\.7,\s*8\.0\]/, 'pull_request.yml no longer uses EOL MySQL 5.7/8.0 matrix' );
    unlike( $wf, qr/version:\s*['"]?(?:5\.7|8\.0)['"]?/, 'pull_request.yml excludes EOL MySQL 5.7 and 8.0 matrix entries' );
    like( $wf, qr/make test-triage/, 'pull_request.yml runs make test-triage' );
    like( $wf, qr/mariadb-admin ping/, 'pull_request.yml uses mariadb-admin healthcheck for MariaDB 11.4' );
};

done_testing();
