#!/usr/bin/env perl
# ===========================================================================
# Test:        unit_cve_update.t
# Description: Validates EOL/CVE Script Consolidation & Multi-Language
#              Normalization (Phase 27 & 30.4).
# ===========================================================================
use strict;
use warnings;
use Test::More;
use FindBin;
use File::Spec;
use Cwd ();
use File::Temp qw(tempdir);

plan tests => 7;

# --- Subtest 1: sync_eol_dates.pl Compilation & Syntax ---
subtest 'sync_eol_dates.pl Syntax & Dependency Check' => sub {
    plan tests => 2;

    my $script = File::Spec->catfile( $FindBin::Bin, '..', 'build', 'sync_eol_dates.pl' );
    ok( -f $script, "build/sync_eol_dates.pl exists" );

    my $syntax_check = `perl -c "$script" 2>&1`;
    like( $syntax_check, qr/syntax OK/, "build/sync_eol_dates.pl compiles cleanly" );
};

# --- Subtest 2: updateCVElist.pl Syntax & Core Dependency Check ---
subtest 'updateCVElist.pl Syntax & Core Dependency Check' => sub {
    plan tests => 3;

    my $script = File::Spec->catfile( $FindBin::Bin, '..', 'build', 'updateCVElist.pl' );
    ok( -f $script, "build/updateCVElist.pl exists" );

    my $syntax_check = `perl -c "$script" 2>&1`;
    like( $syntax_check, qr/syntax OK/, "build/updateCVElist.pl compiles cleanly" );

    open my $fh, '<', $script or die "Cannot open $script: $!\n";
    my @uses;
    while ( my $line = <$fh> ) {
        if ( $line =~ /^\s*use\s+([A-Za-z0-9_:]+)/ ) {
            my $mod = $1;
            push @uses, $mod unless $mod =~ /^(?:strict|warnings|HTTP::Tiny|JSON::PP|File::Spec|Cwd)$/;
        }
    }
    close $fh;
    is( scalar(@uses), 0, "updateCVElist.pl uses only standard Perl core modules (zero non-core CPAN)" );
};

# --- Subtest 3: get_version.sh Execution & Consistency ---
subtest 'get_version.sh Script Execution' => sub {
    plan tests => 3;

    my $script = File::Spec->catfile( $FindBin::Bin, '..', 'build', 'get_version.sh' );
    ok( -f $script && -x $script, "build/get_version.sh exists and is executable" );

    my $version_out = `"$script" 2>&1`;
    $version_out =~ s/^\s+|\s+$//g;
    like( $version_out, qr/^\d+\.\d+\.\d+$/, "get_version.sh returns semantic version string: $version_out" );

    my $ver_file = File::Spec->catfile( $FindBin::Bin, '..', 'CURRENT_VERSION.txt' );
    open my $fh, '<', $ver_file or die "Cannot open $ver_file: $!\n";
    my $expected = <$fh>;
    close $fh;
    $expected =~ s/^\s+|\s+$//g;

    is( $version_out, $expected, "get_version.sh output matches CURRENT_VERSION.txt" );
};

# --- Subtest 4: Orphan Files Elimination Verification ---
subtest 'Orphan Files Elimination Verification' => sub {
    plan tests => 5;

    my $root = File::Spec->catdir( $FindBin::Bin, '..' );
    ok( !-f File::Spec->catfile( $root, 'JenkinsFile' ), "JenkinsFile removed" );
    ok( !-f File::Spec->catfile( $root, 'build', 'updateCVElist.py' ), "build/updateCVElist.py removed" );
    ok( !-f File::Spec->catfile( $root, 'build', 'endoflife.sh' ), "build/endoflife.sh removed" );
    ok( !-f File::Spec->catfile( $root, 'build', 'genFeatures.sh' ), "build/genFeatures.sh removed" );
    ok( !-f File::Spec->catfile( $root, 'build', 'release_gen.py' ), "build/release_gen.py removed" );
};

# --- Subtest 5: Zero-Dependency Policy on sync_eol_dates.pl ---
subtest 'Zero-Dependency Policy on sync_eol_dates.pl' => sub {
    plan tests => 1;

    my $script = File::Spec->catfile( $FindBin::Bin, '..', 'build', 'sync_eol_dates.pl' );
    open my $fh, '<', $script or die "Cannot open $script: $!\n";
    my @uses;
    while ( my $line = <$fh> ) {
        if ( $line =~ /^\s*use\s+([A-Za-z0-9_:]+)/ ) {
            my $mod = $1;
            push @uses, $mod unless $mod =~ /^(?:strict|warnings|HTTP::Tiny|JSON::PP|File::Basename|File::Spec|Getopt::Long|Time::Piece)$/;
        }
    }
    close $fh;
    is( scalar(@uses), 0, "sync_eol_dates.pl uses only standard Perl core modules" );
};

# --- Subtest 6: Generated Support Markdown Structure ---
subtest 'Generated Support Markdown Structure' => sub {
    plan tests => 6;

    for my $product (qw(mysql mariadb)) {
        my $doc = File::Spec->catfile( $FindBin::Bin, '..', "${product}_support.md" );
        open my $fh, '<', $doc or die "Cannot open $doc: $!\n";
        my ( $hint_ok, $bad_rows, @cycles ) = ( 0, 0 );
        while ( my $line = <$fh> ) {
            $hint_ok = 1 if $line =~ /Regenerate via: `perl build\/sync_eol_dates\.pl --generate`/;
            if ( $line =~ /^\|\s*(\d+)\.(\d+)\s*\|/ ) {
                push @cycles, [ $1, $2 ];
                $bad_rows++ unless $line =~ /^\|[^|]+\|\s*(?:\d{4}-\d{2}-\d{2}|N\/A)\s*\|\s*(?:YES|NO)\s*\|\s*(?:Supported|Outdated)\s*\|$/;
            }
        }
        close $fh;

        ok( $hint_ok, "${product}_support.md regenerate hint includes --generate" );
        my $sorted = 1;
        for my $i ( 1 .. $#cycles ) {
            my ( $p, $c ) = ( $cycles[ $i - 1 ], $cycles[$i] );
            $sorted = 0 if $p->[0] < $c->[0] || ( $p->[0] == $c->[0] && $p->[1] < $c->[1] );
        }
        ok( @cycles > 1 && $sorted, "${product}_support.md rows are sorted newest version first" );
        is( $bad_rows, 0, "${product}_support.md rows match | ver | date | LTS | status | format" );
    }
};

# --- Subtest 7: updateCVElist.pl --sync-docs Sandbox & Live Doc Parity ---
subtest 'updateCVElist.pl --sync-docs Sandbox & Live Doc Parity' => sub {
    plan tests => 9;

    my $orig_cwd = Cwd::getcwd();
    my $root     = File::Spec->catdir( $FindBin::Bin, '..' );
    my $script   = Cwd::abs_path( File::Spec->catfile( $root, 'build', 'updateCVElist.pl' ) );
    my $live_doc = File::Spec->catfile( $root, 'docs', '03-reference', 'configuration', 'thresholds-and-files.md' );
    my $live_csv = File::Spec->catfile( $root, 'vulnerabilities.csv' );

    open my $live_doc_fh, '<:raw', $live_doc or die "Cannot open $live_doc: $!\n";
    my $doc_content = do { local $/ = undef; <$live_doc_fh> };
    close $live_doc_fh;

    my $stale_doc      = $doc_content;
    my $stale_replaced = ( $stale_doc =~ s/(`vulnerabilities\.csv`\s*\|\s*Semicolon CSV \()`\d+`( rows\))/${1}`1966`${2}/ );

    my $mk_doc_sandbox = sub {
        my ($sandbox_dir) = @_;
        for my $subdir (
            File::Spec->catdir( $sandbox_dir, 'docs' ),
            File::Spec->catdir( $sandbox_dir, 'docs', '03-reference' ),
            File::Spec->catdir( $sandbox_dir, 'docs', '03-reference', 'configuration' ),
          )
        {
            mkdir $subdir or die "Cannot mkdir $subdir: $!\n";
        }
        my $sb_doc = File::Spec->catfile( $sandbox_dir, 'docs', '03-reference', 'configuration', 'thresholds-and-files.md' );
        open my $dfh, '>:raw', $sb_doc or die "Cannot write $sb_doc: $!\n";
        print {$dfh} $stale_doc;
        close $dfh or die "Cannot close $sb_doc: $!\n";
        return $sb_doc;
    };

    my $sandbox_ok      = tempdir( CLEANUP => 1 );
    my $sandbox_missing = tempdir( CLEANUP => 1 );
    my $sandbox_empty   = tempdir( CLEANUP => 1 );

    my ( $sync_exit, $sync_out, $updated_doc );
    my ( $missing_exit, $empty_exit );
    my $sandbox_err;

    eval {
        # 1. Positive sandbox: 5-row synthetic vulnerabilities.csv + stale (`1966` rows) doc
        my $sb_doc_ok = $mk_doc_sandbox->($sandbox_ok);
        my $sb_csv_ok = File::Spec->catfile( $sandbox_ok, 'vulnerabilities.csv' );
        open my $cfh, '>:raw', $sb_csv_ok or die "Cannot write $sb_csv_ok: $!\n";
        for my $i ( 1 .. 5 ) {
            print {$cfh} "8.0.$i;8;0;$i;CVE-2026-000$i;PUBLISHED;Synthetic test entry $i\n";
        }
        close $cfh or die "Cannot close $sb_csv_ok: $!\n";

        chdir($sandbox_ok) or die "Cannot chdir to $sandbox_ok: $!\n";
        $sync_out  = `"$^X" "$script" --sync-docs 2>&1`;
        $sync_exit = $? >> 8;

        open my $ufh, '<:raw', $sb_doc_ok or die "Cannot open $sb_doc_ok: $!\n";
        $updated_doc = do { local $/ = undef; <$ufh> };
        close $ufh;

        # 2. Negative sandbox: missing vulnerabilities.csv
        $mk_doc_sandbox->($sandbox_missing);
        chdir($sandbox_missing) or die "Cannot chdir to $sandbox_missing: $!\n";
        my $missing_out = `"$^X" "$script" --sync-docs 2>&1`;
        $missing_exit = $? >> 8;

        # 3. Negative sandbox: 0-row (empty) vulnerabilities.csv
        $mk_doc_sandbox->($sandbox_empty);
        my $sb_csv_empty = File::Spec->catfile( $sandbox_empty, 'vulnerabilities.csv' );
        open my $efh, '>:raw', $sb_csv_empty or die "Cannot write $sb_csv_empty: $!\n";
        close $efh or die "Cannot close $sb_csv_empty: $!\n";

        chdir($sandbox_empty) or die "Cannot chdir to $sandbox_empty: $!\n";
        my $empty_out = `"$^X" "$script" --sync-docs 2>&1`;
        $empty_exit = $? >> 8;
        1;
    } or do {
        $sandbox_err = $@ || 'Sandbox execution failed';
    };

    chdir($orig_cwd) if defined $orig_cwd;
    die $sandbox_err if defined $sandbox_err;

    ok( $stale_replaced, 'Seeded synthetic thresholds-and-files.md with stale (`1966` rows)' );
    is( $sync_exit, 0, 'updateCVElist.pl --sync-docs exits 0 on valid 5-row synthetic sandbox' )
      or diag($sync_out);
    like(
        $updated_doc,
        qr/`vulnerabilities\.csv`\s*\|\s*Semicolon CSV \(`5` rows\)/,
        'Sandbox thresholds-and-files.md updated row count to (`5` rows)'
    );

    my @orig_other = grep { $_ !~ /`vulnerabilities\.csv`\s*\|/ } split /\n/, $stale_doc,   -1;
    my @upd_other  = grep { $_ !~ /`vulnerabilities\.csv`\s*\|/ } split /\n/, $updated_doc, -1;
    is_deeply( \@upd_other, \@orig_other, 'Non-CVE rows (including basic_passwords.txt) remain untouched' );

    cmp_ok( $missing_exit, '!=', 0, '--sync-docs exits non-zero when vulnerabilities.csv is missing' );
    cmp_ok( $empty_exit,   '!=', 0, '--sync-docs exits non-zero when vulnerabilities.csv has 0 rows' );

    # 4. Live repository parity check
    open my $live_csv_fh, '<:raw', $live_csv or die "Cannot open $live_csv: $!\n";
    my $live_csv_rows = 0;
    while ( my $line = <$live_csv_fh> ) {
        $line =~ s/\r?\n$//;
        $live_csv_rows++ if $line =~ /\S/;
    }
    close $live_csv_fh;

    my ($doc_rows) = $doc_content =~ /`vulnerabilities\.csv`\s*\|\s*Semicolon CSV \(`(\d+)` rows\)/;
    ok( defined $doc_rows, 'Live thresholds-and-files.md documents numeric vulnerabilities.csv row count' );
    cmp_ok( $live_csv_rows, '>', 0, "Live vulnerabilities.csv contains non-empty rows ($live_csv_rows)" );
    is( $doc_rows, $live_csv_rows, 'Live thresholds-and-files.md row count matches live vulnerabilities.csv non-empty line count' );
};

done_testing();
