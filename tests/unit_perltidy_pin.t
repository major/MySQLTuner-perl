#!/usr/bin/env perl
# ===========================================================================
# Test:        unit_perltidy_pin.t
# Description: Validates pinned perltidy version enforcement across
#              PERLTIDY_VERSION, Makefile, GitHub Actions workflows, and
#              make check-tidy / make tidy runtime guards.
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

sub run_in_root {
    my ( $cmd, %env_override ) = @_;
    local %ENV = ( %ENV, %env_override );
    my $full_cmd = "cd \Q$ROOT\E && $cmd 2>&1";
    my $out      = qx($full_cmd);
    my $rc       = $? >> 8;
    return ( $rc, $out );
}

my $pinned_version = '';

subtest 'Subtest 1: PERLTIDY_VERSION exists and matches YYYYMMDD format' => sub {
    plan tests => 3;

    my $pin_file = File::Spec->catfile( $ROOT, 'PERLTIDY_VERSION' );
    ok( -f $pin_file, 'PERLTIDY_VERSION exists at repository root' );

    my $raw = slurp($pin_file);
    $pinned_version = $raw;
    $pinned_version =~ s/\s+//g;

    like( $pinned_version, qr/^\d{8}$/, 'PERLTIDY_VERSION matches strict 8-digit format (/^\\d{8}$/)' );
    is( $raw, "$pinned_version\n", 'PERLTIDY_VERSION contains a single LF-terminated version line' );
};

subtest 'Subtest 2: Makefile and CI workflows enforce PERLTIDY_VERSION and -npro' => sub {
    plan tests => 14;

    my $makefile = slurp( File::Spec->catfile( $ROOT, 'Makefile' ) );

    # Makefile installdep_debian target
    like(
        $makefile,
        qr/^installdep_debian:[^\n]*\n(?:\t[^\n]*\n)*?\t[^\n]*PERLTIDY_VERSION/m,
        'Makefile installdep_debian reads PERLTIDY_VERSION'
    );
    like(
        $makefile,
        qr/^installdep_debian:[^\n]*\n(?:\t[^\n]*\n)*?\t[^\n]*perltidy=\$\$\{expected\}-\*/m,
        'Makefile installdep_debian pins apt perltidy package to PERLTIDY_VERSION'
    );

    # Makefile tidy target
    like(
        $makefile,
        qr/^tidy:\s*\n(?:\t[^\n]*\n)*?\t[^\n]*PERLTIDY_VERSION/m,
        'Makefile tidy checks PERLTIDY_VERSION'
    );
    like(
        $makefile,
        qr/^tidy:\s*\n(?:\t[^\n]*\n)*?\tperltidy -npro -b \.\/mysqltuner\.pl/m,
        'Makefile tidy invokes perltidy -npro -b ./mysqltuner.pl'
    );

    # Makefile check-tidy target
    like(
        $makefile,
        qr/^check-tidy:\s*\n\t\@command -v perltidy/m,
        'Makefile check-tidy preserves @command -v perltidy as first recipe line'
    );
    like(
        $makefile,
        qr/^check-tidy:\s*\n(?:\t[^\n]*\n)*?\t[^\n]*PERLTIDY_VERSION/m,
        'Makefile check-tidy reads PERLTIDY_VERSION'
    );
    like(
        $makefile,
        qr/^check-tidy:\s*\n(?:\t[^\n]*\n)*?\t[^\n]*perltidy --version/m,
        'Makefile check-tidy verifies installed perltidy --version'
    );
    like(
        $makefile,
        qr/perltidy -npro -st -se mysqltuner\.pl/m,
        'Makefile check-tidy runs perltidy -npro -st -se mysqltuner.pl'
    );

    # .github/workflows/project-update.yml
    my $proj_wf = slurp( File::Spec->catfile( $ROOT, '.github', 'workflows', 'project-update.yml' ) );
    like( $proj_wf, qr/PERLTIDY_VERSION/, 'project-update.yml reads PERLTIDY_VERSION' );
    like( $proj_wf, qr/perltidy --version/, 'project-update.yml verifies perltidy --version' );
    like( $proj_wf, qr/perltidy -npro -b mysqltuner\.pl/, 'project-update.yml runs perltidy -npro -b mysqltuner.pl' );
    unlike( $proj_wf, qr/perltidy -b mysqltuner\.pl/, 'project-update.yml does not run unpinned perltidy -b without -npro' );

    # .github/workflows/pull_request.yml
    my $pr_wf = slurp( File::Spec->catfile( $ROOT, '.github', 'workflows', 'pull_request.yml' ) );
    like(
        $pr_wf,
        qr/unit_tests:[\s\S]*?make test-triage[\s\S]*?PERLTIDY_VERSION[\s\S]*?make check-tidy/,
        'pull_request.yml installs pinned perltidy from PERLTIDY_VERSION and runs make check-tidy at end of unit_tests'
    );

    SKIP: {
        my ( $has_yaml_rc, undef ) = run_in_root('python3 -c "import yaml"');
        skip 'python3 PyYAML module not installed in this environment', 1 if $has_yaml_rc != 0;
        my ( $yaml_rc, $yaml_out ) = run_in_root(
            'python3 -c "import yaml; '
            . 'yaml.safe_load(open(\'.github/workflows/project-update.yml\')); '
            . 'yaml.safe_load(open(\'.github/workflows/pull_request.yml\')); '
            . 'print(\'YAML_OK\')"'
        );
        is( $yaml_rc, 0, 'project-update.yml and pull_request.yml parse cleanly as valid YAML' )
          or diag($yaml_out);
    }
};

subtest 'Subtest 3: make check-tidy exits 0 on current repository' => sub {
    plan tests => 2;

    my ( $which_rc, undef ) = run_in_root('command -v perltidy >/dev/null');
    SKIP: {
        skip 'perltidy not installed in this environment', 2 if $which_rc != 0;

        my ( $rc, $out ) = run_in_root('make check-tidy');
        is( $rc, 0, 'make check-tidy exits 0 on current repository' ) or diag($out);
        like(
            $out,
            qr/\[OK\] mysqltuner\.pl is tidy \(perltidy v\Q$pinned_version\E\)/,
            'make check-tidy confirms mysqltuner.pl is tidy under pinned version'
        );
    }
};

subtest 'Subtest 4: make check-tidy and make tidy reject mismatched perltidy version' => sub {
    plan tests => 7;

    my $mock_dir = tempdir( CLEANUP => 1 );
    my $mock_bin = File::Spec->catfile( $mock_dir, 'perltidy' );
    open my $fh, '>', $mock_bin or die "Cannot create mock perltidy at $mock_bin: $!\n";
    print {$fh} <<'EOF';
#!/bin/sh
if [ "$1" = "--version" ]; then
    echo "This is perltidy, v20990101"
    exit 0
fi
echo "MOCK_PERLTIDY_FORMAT_CALLED" >&2
exit 99
EOF
    close $fh;
    chmod 0755, $mock_bin or die "Cannot chmod $mock_bin: $!\n";

    my $mock_path = "$mock_dir:" . ( $ENV{PATH} // '/usr/bin:/bin' );

    my ( $rc, $out ) = run_in_root( 'make check-tidy', PATH => $mock_path );
    isnt( $rc, 0, 'make check-tidy exits non-zero on perltidy version mismatch' );
    like( $out, qr/perltidy version mismatch/i, 'check-tidy output reports version mismatch' );
    like( $out, qr/20990101/, 'check-tidy output reports actual mock version 20990101' );
    like( $out, qr/\Q$pinned_version\E/, "check-tidy output reports expected pinned version $pinned_version" );
    unlike( $out, qr/MOCK_PERLTIDY_FORMAT_CALLED/, 'check-tidy aborts before invoking formatter' );

    my ( $tidy_rc, $tidy_out ) = run_in_root( 'make tidy', PATH => $mock_path );
    isnt( $tidy_rc, 0, 'make tidy also exits non-zero on perltidy version mismatch' );
    unlike( $tidy_out, qr/MOCK_PERLTIDY_FORMAT_CALLED/, 'make tidy aborts before mutating mysqltuner.pl' );
};

subtest 'Subtest 5: unit_ci_gates.t and stress_ci_doc_lint_adversarial.t still pass' => sub {
    plan tests => 4;

    my ( $gates_rc, $gates_out ) = run_in_root('prove tests/unit_ci_gates.t');
    is( $gates_rc, 0, 'tests/unit_ci_gates.t exits 0' ) or diag($gates_out);
    like( $gates_out, qr/Result:\s+PASS/, 'tests/unit_ci_gates.t reports Result: PASS' );

    my ( $stress_rc, $stress_out ) = run_in_root('prove tests/stress_ci_doc_lint_adversarial.t');
    is( $stress_rc, 0, 'tests/stress_ci_doc_lint_adversarial.t exits 0' ) or diag($stress_out);
    like( $stress_out, qr/Result:\s+PASS/, 'tests/stress_ci_doc_lint_adversarial.t reports Result: PASS' );
};

done_testing();
