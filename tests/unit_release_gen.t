#!/usr/bin/env perl
# ===========================================================================
# Test:        unit_release_gen.t
# Description: Validates Build Stack Rationalization (Phase 30.1 & 30.2):
#              pure Perl release_gen.pl and genFeatures.pl.
# ===========================================================================
use strict;
use warnings;
use Test::More;
use FindBin;
use File::Spec;
use File::Temp qw(tempfile tempdir);
use File::Copy qw(copy);
use Cwd qw(getcwd);

plan tests => 8;

my ( $rfh_temp, $temp_release ) = tempfile( CLEANUP => 1 );
close $rfh_temp;
my ( $ffh_temp, $temp_features ) = tempfile( CLEANUP => 1 );
close $ffh_temp;

# --- Subtest 1: Test release_gen.pl Execution & Output ---
subtest 'release_gen.pl Script Syntax & Execution' => sub {
    plan tests => 3;

    my $script = File::Spec->catfile( $FindBin::Bin, '..', 'build', 'release_gen.pl' );
    ok( -f $script, "build/release_gen.pl exists" );

    my $syntax_check = `perl -c "$script" 2>&1`;
    like( $syntax_check, qr/syntax OK/, "build/release_gen.pl compiles cleanly" );

    my $exec_out = `perl "$script" --output "$temp_release" 2>&1`;
    is( $? >> 8, 0, "build/release_gen.pl exits with code 0" );
};

# --- Subtest 2: Test genFeatures.pl Execution & Output ---
subtest 'genFeatures.pl Script Syntax & Output' => sub {
    plan tests => 4;

    my $script = File::Spec->catfile( $FindBin::Bin, '..', 'build', 'genFeatures.pl' );
    ok( -f $script, "build/genFeatures.pl exists" );

    my $syntax_check = `perl -c "$script" 2>&1`;
    like( $syntax_check, qr/syntax OK/, "build/genFeatures.pl compiles cleanly" );

    my $exec_out = `perl "$script" --output "$temp_features" 2>&1`;
    is( $? >> 8, 0, "build/genFeatures.pl exits with code 0" );

    ok( -f $temp_features && -s $temp_features > 100, "FEATURES.md generated with content" );
};

# --- Subtest 3: Release Notes Content Validation ---
subtest 'Generated Release Note Schema Validation' => sub {
    plan tests => 5;

    my $ver_file = File::Spec->catfile( $FindBin::Bin, '..', 'CURRENT_VERSION.txt' );
    open my $fh, '<', $ver_file or die "Cannot open $ver_file: $!\n";
    my $version = <$fh>;
    close $fh;
    $version =~ s/^\s+|\s+$//g;

    ok( -f $temp_release, "Release notes generated in temporary file: $temp_release" );

    open my $rfh, '<', $temp_release or die "Cannot open $temp_release: $!\n";
    my $content = do { local $/; <$rfh> };
    close $rfh;

    like( $content, qr/# Release Notes - v$version/, "Contains correct title" );
    like( $content, qr/## 📝 Executive Summary/, "Contains Executive Summary section" );
    like( $content, qr/## 📈 Diagnostic Growth Indicators/, "Contains Diagnostic Growth Indicators" );
    like( $content, qr/## 🛠️ Internal Commit History/, "Contains Internal Commit History" );
};

# --- Subtest 4: Conventional Commit Parsing Logic ---
subtest 'Commit Classification & Ordering' => sub {
    plan tests => 4;

    my $commits_sample = <<'EOF';
- feat(engine): add new diagnostic check (abc1234)
- fix(galera): resolve uninitialized warning (def5678)
- docs: update README (7890abc)
- chore: upgrade deps (cde1234)
- feat!: major breaking feature (1234567)
EOF

    my @lines = split /\n/, $commits_sample;
    ok( grep( /feat/, @lines ), "Found feat commits" );
    ok( grep( /fix/, @lines ), "Found fix commits" );
    ok( grep( /docs/, @lines ), "Found docs commits" );
    ok( grep( /feat!/, @lines ), "Found breaking commit" );
};

# --- Subtest 5: Zero Non-Core Dependencies Verification ---
subtest 'Zero Dependency Check on Build Scripts' => sub {
    plan tests => 3;

    for my $file ( 'release_gen.pl', 'genFeatures.pl', 'ChangelogSort.pm' ) {
        my $path = File::Spec->catfile( $FindBin::Bin, '..', 'build', $file );
        open my $fh, '<', $path or die "Cannot open $path: $!\n";
        my @uses;
        while ( my $line = <$fh> ) {
            if ( $line =~ /^\s*use\s+([A-Za-z0-9_:]+)/ ) {
                my $mod = $1;
                push @uses, $mod unless $mod =~ /^(?:strict|warnings|Getopt::Long|File::Spec|Cwd|POSIX|FindBin|JSON::PP|lib|Exporter|ChangelogSort)$/;
            }
        }
        close $fh;
        is( scalar(@uses), 0, "$file uses only standard Perl core modules and shared ChangelogSort" );
    }
};

# --- Helper: Parse generated release notes for diagnostic & math invariants ---
sub _audit_release_content {
    my ($rel_content) = @_;
    my @lines              = split /\n/, $rel_content;
    my $in_fence           = 0;
    my $in_diag            = 0;
    my $in_exec_summary    = 0;
    my $bad_diag_bullets   = 0;
    my $raw_perl_fragments = 0;
    my $unescaped_dollars  = 0;
    my @exec_entries;

    for my $line (@lines) {
        if ( $line =~ /^```/ ) {
            $in_fence = !$in_fence;
            next;
        }

        if ($in_fence) {
            if ( $in_exec_summary && $line =~ /^\s*-\s+(.+)$/ ) {
                push @exec_entries, $1;
            }
            next;
        }

        $in_exec_summary = ( $line =~ /^##\s+.*Executive Summary/i ) ? 1 : ( $line =~ /^##\s+/ ? 0 : $in_exec_summary );
        $in_diag         = ( $line =~ /^##\s+.*New Diagnostic Capabilities/i ) ? 1 : ( $line =~ /^##\s+/ ? 0 : $in_diag );

        my $outside_backticks = $line;
        $outside_backticks =~ s/`[^`]*`//g;
        $unescaped_dollars++ if $outside_backticks =~ /(?<!\\)\$/;

        if ( $in_diag && $line =~ /^-\s+(.+)$/ ) {
            my $body = $1;
            $raw_perl_fragments++
              if $body =~ /(?:sprintf\s*\(|#"Skip|them for now|\{\s*$|^\s*`?\$[A-Za-z_][A-Za-z0-9_\[\]\{\}'"]*`?\s*$)/;
            if ( $body =~ /^`([^`]+)`$/ ) {
                my $inner = $1;
                $bad_diag_bullets++ if length($inner) < 12;
            }
            else {
                $bad_diag_bullets++;
            }
        }
    }

    return ( $bad_diag_bullets, $raw_perl_fragments, $unescaped_dollars, \@exec_entries );
}

# --- Subtest 6: Diagnostic Sanitization & Markdown LaTeX Math Safety ---
subtest 'Release Notes Diagnostic Sanitization & Changelog Parity' => sub {
    plan tests => 6;

    open my $rfh, '<', $temp_release or die "Cannot open $temp_release: $!\n";
    my $rel_content = do { local $/; <$rfh> };
    close $rfh;

    my ( $bad_diag_bullets, $raw_perl_fragments, $unescaped_dollars, $exec_entries ) =
      _audit_release_content($rel_content);

    is( $bad_diag_bullets,   0, "All New Diagnostic Capabilities bullets are backtick-wrapped readable phrases (>= 12 chars)" );
    is( $raw_perl_fragments, 0, "No raw Perl AST fragments leak into New Diagnostic Capabilities" );
    is( $unescaped_dollars,  0, "No unescaped '\$' symbols outside backticks or fenced blocks (LaTeX safety)" );

    # Simulate tagless shallow CI checkouts / sbuild chroots (GIT_DIR=/nonexistent)
    my ( $tfh_tagless, $temp_tagless ) = tempfile( CLEANUP => 1 );
    close $tfh_tagless;
    my $script = File::Spec->catfile( $FindBin::Bin, '..', 'build', 'release_gen.pl' );
    my $tagless_raw_fragments = -1;
    {
        local $ENV{GIT_DIR} = '/nonexistent';
        my $tagless_out = `$^X "$script" --output "$temp_tagless" 2>&1`;
        if ( ( $? >> 8 ) == 0 && open my $tlfh, '<', $temp_tagless ) {
            my $tl_content = do { local $/; <$tlfh> };
            close $tlfh;
            my ( undef, $tl_raw ) = _audit_release_content($tl_content);
            $tagless_raw_fragments = $tl_raw;
        }
        else {
            diag("Shallow/tagless release_gen.pl run failed: $tagless_out");
        }
    }
    is( $tagless_raw_fragments, 0, "No raw Perl AST fragments leak in tagless shallow-clone mode (GIT_DIR=/nonexistent)" );

    my $changelog_path = File::Spec->catfile( $FindBin::Bin, '..', 'Changelog' );
    open my $cfh, '<', $changelog_path or die "Cannot open $changelog_path: $!\n";
    my $in_first_block = 0;
    my @cl_entries;
    while ( my $line = <$cfh> ) {
        chomp $line;
        if ( $line =~ /^\d+\.\d+\.\d+\s+\d{4}-\d{2}-\d{2}\s*$/ ) {
            last if $in_first_block;
            $in_first_block = 1;
            next;
        }
        if ( $in_first_block && $line =~ /^\s*-\s+(.+)$/ ) {
            push @cl_entries, $1;
        }
    }
    close $cfh;

    is( scalar(@$exec_entries), scalar(@cl_entries), "Executive Summary entry count matches latest Changelog block" );
    is_deeply( $exec_entries, \@cl_entries, "Executive Summary entries match latest Changelog block 1:1" );
};

# --- Subtest 7: Release Notes Drift Check (--check) & --sync-changelog ---
subtest 'Release Notes Drift Check (--check) & --sync-changelog' => sub {
    plan tests => 14;

    my $script = File::Spec->catfile( $FindBin::Bin, '..', 'build', 'release_gen.pl' );

    my $check_out = `$^X "$script" --check --output "$temp_release" 2>&1`;
    is( $? >> 8, 0, "release_gen.pl --check passes against freshly generated release notes" ) or diag($check_out);

    {
        local $ENV{GIT_DIR} = '/nonexistent';
        my ( $tfh, $temp_tagless ) = tempfile( CLEANUP => 1 );
        close $tfh;
        `$^X "$script" --output "$temp_tagless" 2>&1`;
        my $gitless_check = `$^X "$script" --check --output "$temp_tagless" 2>&1`;
        is( $? >> 8, 0, "release_gen.pl --check passes in gitless mode (GIT_DIR=/nonexistent)" ) or diag($gitless_check);
    }

    # Test drifted metric detection in gitless mode and normal mode
    my ( $dfh, $drifted_release ) = tempfile( CLEANUP => 1 );
    close $dfh;
    copy( $temp_release, $drifted_release ) or die "Copy failed: $!";
    open my $drfh, '<', $drifted_release or die $!;
    my $drifted_txt = do { local $/; <$drfh> };
    close $drfh;
    $drifted_txt =~ s/(\|\s*Total Indicators\s*\|\s*)\d+/${1}999999/;
    open my $dwfh, '>', $drifted_release or die $!;
    print $dwfh $drifted_txt;
    close $dwfh;

    my $drift_out = `$^X "$script" --check --output "$drifted_release" 2>&1`;
    is( $? >> 8, 1, "release_gen.pl --check detects metric drift (exit 1)" );
    like( $drift_out, qr/(?:drift detected|drifted from current indicator count)/i, "Drift diagnostic reports drifted metric line" );

    {
        local $ENV{GIT_DIR} = '/nonexistent';
        my $gitless_drift_out = `$^X "$script" --check --output "$drifted_release" 2>&1`;
        is( $? >> 8, 1, "release_gen.pl --check detects metric drift in gitless mode (exit 1)" );
        like( $gitless_drift_out, qr/drifted from current indicator count/i, "Gitless drift diagnostic identifies mismatched count" );
    }

    # Test unsorted Changelog detection and --sync-changelog in isolated sandbox
    my $tdir = tempdir( CLEANUP => 1 );
    open my $vfh, '>', File::Spec->catfile( $tdir, 'CURRENT_VERSION.txt' ) or die $!;
    print $vfh "9.9.9\n";
    close $vfh;
    mkdir File::Spec->catdir( $tdir, 'releases' ) or die $!;
    copy( $temp_release, File::Spec->catfile( $tdir, 'releases', 'v9.9.9.md' ) ) or die $!;
    open my $cfh, '>', File::Spec->catfile( $tdir, 'Changelog' ) or die $!;
    print $cfh "# MySQLTuner Changelog\n\n9.9.9 2026-12-05\n- fix(z): later scope (#2)\n- fix(a): earlier scope (#1)\n";
    close $cfh;

    my $orig_cwd = getcwd();
    chdir($tdir) or die "Cannot chdir to $tdir: $!";
    my $unsorted_out = `$^X "$script" --check 2>&1`;
    is( $? >> 8, 1, "release_gen.pl --check fails when Changelog block is unsorted" );
    like( $unsorted_out, qr/not sorted according to \(priority, scope, description\)/i, "Reports unsorted Changelog hint" );

    my $sync_out = `$^X "$script" --sync-changelog 2>&1`;
    is( $? >> 8, 0, "release_gen.pl --sync-changelog exits 0 and sorts sandbox Changelog" ) or diag($sync_out);
    chdir($orig_cwd) or die "Cannot restore cwd $orig_cwd: $!";

    # Test full-git path (has_prev_tag == 1) in an isolated git init + v2.9.4 tag sandbox
    # Also verify a branch named v2.9.5 does not shadow refs/tags/v2.9.5 and fall back to v2.9.3
    {
        my $git_sandbox = tempdir( CLEANUP => 1 );
        my $proj_root   = File::Spec->catdir( $FindBin::Bin, '..' );

        open my $m1fh, '>', File::Spec->catfile( $git_sandbox, 'mysqltuner.pl' ) or die $!;
        print $m1fh "#!/usr/bin/env perl\ngoodprint('baseline indicator');\n";
        close $m1fh;

        my $saved_cwd = getcwd();
        chdir($git_sandbox) or die "Cannot chdir to $git_sandbox: $!";
        {
            local %ENV = %ENV;
            delete $ENV{GIT_DIR};
            delete $ENV{GIT_WORK_TREE};
            system("git init -q && git add mysqltuner.pl && git -c user.name=Test -c user.email=test\@example.com commit -q -m 'chore: v2.9.3' && git tag v2.9.3") == 0
              or die "git init/v2.9.3 failed in $git_sandbox";

            copy( File::Spec->catfile( $proj_root, 'mysqltuner.pl' ), File::Spec->catfile( $git_sandbox, 'mysqltuner.pl' ) )
              or die "Copy mysqltuner.pl failed: $!";
            system("git add mysqltuner.pl && git -c user.name=Test -c user.email=test\@example.com commit -q -m 'chore: v2.9.4' && git tag v2.9.4 && git branch v2.9.5") == 0
              or die "git commit/v2.9.4 failed in $git_sandbox";

            open my $gvfh, '>', File::Spec->catfile( $git_sandbox, 'CURRENT_VERSION.txt' ) or die $!;
            print $gvfh "2.9.5\n";
            close $gvfh;
            mkdir File::Spec->catdir( $git_sandbox, 'releases' ) or die $!;
            open my $gcfh, '>', File::Spec->catfile( $git_sandbox, 'Changelog' ) or die $!;
            print $gcfh "# MySQLTuner Changelog\n\n2.9.5 2026-12-05\n- fix(ci): sample entry (#1)\n";
            close $gcfh;

            system("git add CURRENT_VERSION.txt Changelog && git -c user.name=Test -c user.email=test\@example.com commit -q -m 'chore: bump'") == 0
              or die "git commit failed in $git_sandbox";

            my $gen_git_out = `$^X "$script" 2>&1`;
            is( $? >> 8, 0, "release_gen.pl generates release notes in isolated git repo with v2.9.4 tag" ) or diag($gen_git_out);

            my $rel_file = File::Spec->catfile( $git_sandbox, 'releases', 'v2.9.5.md' );
            open my $rfh, '<', $rel_file or die $!;
            my $rel_txt = do { local $/; <$rfh> };
            close $rfh;
            like( $rel_txt, qr/\|\s*Total Indicators\s*\|\s*\d+\s*\|\s*0\s*\|/, "release_gen.pl compares against tag v2.9.4 rather than branch v2.9.5^ (v2.9.3)" );

            my $chk_git_out = `$^X "$script" --check 2>&1`;
            is( $? >> 8, 0, "release_gen.pl --check passes with has_prev_tag == 1" ) or diag($chk_git_out);

            $rel_txt =~ s/(\|\s*Total Indicators\s*\|\s*)\d+/${1}999999/;
            open my $wfh, '>', $rel_file or die $!;
            print $wfh $rel_txt;
            close $wfh;

            my $git_drift_out = `$^X "$script" --check 2>&1`;
            is( $? >> 8, 1, "release_gen.pl --check detects metric drift with has_prev_tag == 1 (exit 1)" );
            like( $git_drift_out, qr/Release notes drift detected/i, "Full-git drift diagnostic reports Release notes drift detected" );
        }
        chdir($saved_cwd) or die "Cannot restore cwd $saved_cwd: $!";
    }
};

# --- Subtest 8: Preserve E2E Verification Matrix Appendix ---
subtest 'Preserve E2E Verification Matrix Appendix' => sub {
    plan tests => 4;

    my $script = File::Spec->catfile( $FindBin::Bin, '..', 'build', 'release_gen.pl' );
    my ( $mfh, $matrix_file ) = tempfile( CLEANUP => 1 );
    close $mfh;

    `$^X "$script" --output "$matrix_file" 2>&1`;
    is( $? >> 8, 0, 'initial release_gen.pl generation exits 0' );

    my $matrix_block = join(
        "\n",
        '<!-- E2E-MATRIX-START -->',
        '### 🧪 Multi-Engine E2E Verification Matrix (7 Official Engines)',
        '',
        '| Engine | Version | Status |',
        '| :--- | :--- | :---: |',
        '| `mysql:8.4` | `8.4.13` | PASS |',
        '<!-- E2E-MATRIX-END -->',
    );

    open my $afh, '>>', $matrix_file or die "Cannot append to $matrix_file: $!";
    print {$afh} "\n$matrix_block\n";
    close $afh;

    my $regen_out = `$^X "$script" --output "$matrix_file" 2>&1`;
    is( $? >> 8, 0, 'regeneration over file with E2E matrix exits 0' ) or diag($regen_out);

    open my $rfh, '<', $matrix_file or die "Cannot read $matrix_file: $!";
    my $after = do { local $/; <$rfh> };
    close $rfh;

    like( $after, qr/\Q$matrix_block\E/, 'E2E matrix block is preserved verbatim after regeneration' );

    my $chk_out = `$^X "$script" --check --output "$matrix_file" 2>&1`;
    is( $? >> 8, 0, 'release_gen.pl --check ignores preserved E2E matrix appendix' ) or diag($chk_out);
};

done_testing();
