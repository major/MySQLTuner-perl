#!/usr/bin/env perl
# ===========================================================================
# Test:        unit_changelog_gate.t
# Description: Validates Changelog and Release Artifacts Schema Quality Gate (Phase 19.1 & 19.3).
# ===========================================================================
use strict;
use warnings;
use Test::More;
use FindBin;
use File::Spec;
use File::Temp qw(tempdir);
use File::Copy qw(copy);
use Cwd qw(getcwd);

plan tests => 5;

# --- Subtest 1: Gate Script Compilation ---
subtest 'Script Compilation & Syntax' => sub {
    plan tests => 3;

    my $gate = File::Spec->catfile( $FindBin::Bin, '..', 'build', 'check_changelog_gate.pl' );
    my $mod  = File::Spec->catfile( $FindBin::Bin, '..', 'build', 'ChangelogSort.pm' );
    ok( -f $gate, "build/check_changelog_gate.pl exists" );
    ok( -f $mod,  "build/ChangelogSort.pm exists" );

    my $syntax_check = `perl -c "$gate" 2>&1`;
    like( $syntax_check, qr/syntax OK/, "check_changelog_gate.pl compiles cleanly" );
};

# --- Subtest 2: Schema Validation on Active Repository ---
subtest 'Active Changelog and Release Notes Schema Verification' => sub {
    plan tests => 3;

    my $gate = File::Spec->catfile( $FindBin::Bin, '..', 'build', 'check_changelog_gate.pl' );
    my $out = `perl "$gate" 2>&1`;
    my $exit_code = $? >> 8;

    is( $exit_code, 0, "check_changelog_gate.pl exits with 0 on clean repository" );
    like( $out, qr/Total Errors:\s*0/, "Zero errors reported" );
    like( $out, qr/validation passed cleanly/, "Confirmation message found in output" );
};

# --- Subtest 3: Zero Non-Core Dependencies ---
subtest 'Zero Non-Core Dependencies' => sub {
    plan tests => 2;

    for my $name (qw(check_changelog_gate.pl ChangelogSort.pm)) {
        my $file = File::Spec->catfile( $FindBin::Bin, '..', 'build', $name );
        open my $fh, '<', $file or die "Cannot open $file: $!\n";
        my @uses;
        while ( my $line = <$fh> ) {
            if ( $line =~ /^\s*use\s+([A-Za-z0-9_:]+)/ ) {
                my $mod = $1;
                push @uses, $mod unless $mod =~ /^(?:strict|warnings|File::Spec|Cwd|FindBin|lib|Getopt::Long|Exporter|ChangelogSort)$/;
            }
        }
        close $fh;

        is( scalar(@uses), 0, "$name uses only core standard Perl modules and shared ChangelogSort" );
    }
};

# --- Subtest 4: (priority, scope, description) Sorting & --sync-changelog ---
subtest 'Shared ChangelogSort & Intra-Category Ordering' => sub {
    plan tests => 5;

    my $root = File::Spec->catdir( $FindBin::Bin, '..' );
    my $gate = File::Spec->catfile( $root, 'build', 'check_changelog_gate.pl' );
    my $tdir = tempdir( CLEANUP => 1 );

    open my $vfh, '>', File::Spec->catfile( $tdir, 'CURRENT_VERSION.txt' ) or die $!;
    print $vfh "9.9.9\n";
    close $vfh;

    mkdir File::Spec->catdir( $tdir, 'releases' ) or die $!;
    open my $rfh, '>', File::Spec->catfile( $tdir, 'releases', 'v9.9.9.md' ) or die $!;
    print $rfh "# Release Notes - v9.9.9\n\n## 📝 Executive Summary\n\n";
    close $rfh;

    my $cl_file = File::Spec->catfile( $tdir, 'Changelog' );
    open my $cfh, '>', $cl_file or die $!;
    print $cfh <<'EOF';
# MySQLTuner Changelog

9.9.9 2026-12-05
- fix(zscope): zulu fix (#1)
- fix(ascope): alpha fix (#2)
- fix(ascope): beta fix (#3)
- chore(build): setup release (#4)
EOF
    close $cfh;

    my $orig_cwd = getcwd();
    chdir($tdir) or die "Cannot chdir to $tdir: $!";

    my $fail_out = `perl "$gate" 2>&1`;
    my $fail_rc  = $? >> 8;
    is( $fail_rc, 1, "Unsorted Changelog fails check_changelog_gate.pl" );
    like( $fail_out, qr/(?:ordering violation)/i, "Diagnostics identify ordering violation" );

    my $sync_out = `perl "$gate" --sync-changelog 2>&1`;
    my $sync_rc  = $? >> 8;
    is( $sync_rc, 0, "check_changelog_gate.pl --sync-changelog sorts and passes (exit 0)" ) or diag($sync_out);

    open my $sorted_fh, '<', $cl_file or die $!;
    my $sorted_text = do { local $/; <$sorted_fh> };
    close $sorted_fh;

    my $expected_text = <<'EOF';
# MySQLTuner Changelog

9.9.9 2026-12-05
- chore(build): setup release (#4)
- fix(ascope): alpha fix (#2)
- fix(ascope): beta fix (#3)
- fix(zscope): zulu fix (#1)
EOF
    is( $sorted_text, $expected_text, "Changelog sorted strictly by (priority, scope, description)" );

    my $recheck_rc = system("perl", $gate);
    is( $recheck_rc >> 8, 0, "Sorted Changelog passes check_changelog_gate.pl cleanly" );

    chdir($orig_cwd) or die "Cannot restore cwd $orig_cwd: $!";
};

# --- Subtest 5: Single & Multi-Issue Reference Validation ---
subtest 'Single and Multi-Issue Reference Validation' => sub {
    plan tests => 8;

    my $root = File::Spec->rel2abs( File::Spec->catdir( $FindBin::Bin, '..' ) );
    my $gate = File::Spec->catfile( $root, 'build', 'check_changelog_gate.pl' );
    my $tdir = tempdir( CLEANUP => 1 );

    open my $vfh, '>', File::Spec->catfile( $tdir, 'CURRENT_VERSION.txt' ) or die $!;
    print $vfh "9.9.9\n";
    close $vfh;

    mkdir File::Spec->catdir( $tdir, 'releases' ) or die $!;
    open my $rfh, '>', File::Spec->catfile( $tdir, 'releases', 'v9.9.9.md' ) or die $!;
    print $rfh "# Release Notes - v9.9.9\n\n## Executive Summary\n\n";
    close $rfh;

    my $cl_file = File::Spec->catfile( $tdir, 'Changelog' );
    my $orig_cwd = getcwd();

    # Case 1: Single, double, and triple issue references emit zero [WARN]
    open my $valid_fh, '>', $cl_file or die $!;
    print $valid_fh <<'EOF';
# MySQLTuner Changelog

9.9.9 2026-12-05
- feat(cli): single issue reference (#123)
- fix(docs): double issue reference (#107, #109)
- test(ci): triple issue reference (#1, #2, #3)
EOF
    close $valid_fh;

    chdir($tdir) or die "Cannot chdir to $tdir: $!";
    my $valid_out = `perl "$gate" 2>&1`;
    my $valid_rc  = $? >> 8;

    is( $valid_rc, 0, "Valid single and multi-issue references pass with exit 0" ) or diag($valid_out);
    unlike( $valid_out, qr/\[WARN\]/, "Single (#123), double (#107, #109), and triple (#1, #2, #3) emit zero [WARN]" );

    # Case 2: Missing and malformed issue references still emit [WARN]
    open my $invalid_fh, '>', $cl_file or die $!;
    print $invalid_fh <<'EOF';
# MySQLTuner Changelog

9.9.9 2026-12-05
- feat(cli): missing issue reference
- fix(docs): malformed numeric ref (107)
- test(ci): malformed multi-issue ref (#107, foo)
EOF
    close $invalid_fh;

    my $invalid_out = `perl "$gate" 2>&1`;
    my $invalid_rc  = $? >> 8;

    is( $invalid_rc, 0, "Missing/malformed issue references emit warnings without failing gate" ) or diag($invalid_out);
    like( $invalid_out, qr/\[WARN\].*missing issue reference/, "Missing issue reference emits [WARN]" );
    like( $invalid_out, qr/\[WARN\].*malformed numeric ref \(107\)/, "Malformed reference '(107)' emits [WARN]" );
    like( $invalid_out, qr/\[WARN\].*malformed multi-issue ref \(#107, foo\)/, "Malformed reference '(#107, foo)' emits [WARN]" );

    # Case 3: Active repository Changelog emits zero multi-issue warnings for (#107, #109)
    chdir($root) or die "Cannot chdir to $root: $!";
    my $repo_out = `perl "$gate" 2>&1`;
    my $repo_rc  = $? >> 8;

    chdir($orig_cwd) or die "Cannot restore cwd $orig_cwd: $!";

    is( $repo_rc, 0, "Active repository Changelog passes with exit 0" ) or diag($repo_out);
    unlike( $repo_out, qr/\[WARN\].*\(#107,\s*#109\)/, "Active repository Changelog emits zero multi-issue warnings for (#107, #109)" );
};

done_testing();
