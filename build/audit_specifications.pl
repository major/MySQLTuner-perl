#!/usr/bin/env perl
# ===========================================================================
# Script:      build/audit_specifications.pl
# Description: Specification Consistency Auditor & QA Matrix Builder.
# Author:      Jean-Marie Renouard / Antigravity
# Usage:       perl build/audit_specifications.pl
# ===========================================================================
use strict;
use warnings;
use File::Basename;
# - Dynamically rewrites the Spec-to-Test Mapping Matrix in documentation/QUALITY_AND_TESTING.md

my $script_dir = dirname(__FILE__);
my $spec_dir   = $ENV{MYSQLTUNER_SPEC_DIR} || "$script_dir/../documentation/specifications";
my $qa_file    = $ENV{MYSQLTUNER_QA_FILE} || "$script_dir/../documentation/QUALITY_AND_TESTING.md";

print "Auditing specifications in $spec_dir...\n";

opendir(my $dh, $spec_dir) or die "Cannot open directory $spec_dir: $!";
my @spec_files = grep { /\.md$/ && -f "$spec_dir/$_" } readdir($dh);
closedir($dh);

my $errors = 0;
my @matrix_entries;

# Identify modified or untracked specifications via git status or env flag
my %is_strict;
if ($ENV{MYSQLTUNER_STRICT_ALL}) {
    $is_strict{ basename($_) } = 1 for @spec_files;
} else {
    my @git_status = `git --no-optional-locks status --porcelain "$spec_dir" 2>/dev/null`;
    for my $line (@git_status) {
        chomp $line;
        if ($line =~ /(\S+\.md)$/) {
            my $base = basename($1);
            $is_strict{$base} = 1;
            print "Enforcing strict validation on modified spec: $base\n";
        }
    }
}

sub _strip_inline_code {
    my ($line) = @_;
    return $line if index( $line, '`' ) == -1;

    my $out = '';
    my $i   = 0;
    my $n   = length($line);
    while ( $i < $n ) {
        if ( substr( $line, $i, 1 ) ne '`' ) {
            $out .= substr( $line, $i, 1 );
            $i++;
            next;
        }
        my $tick_len = 0;
        $tick_len++ while ( $i + $tick_len < $n && substr( $line, $i + $tick_len, 1 ) eq '`' );

        my $search = $i + $tick_len;
        my $close  = -1;
        while ( $search < $n ) {
            if ( substr( $line, $search, 1 ) ne '`' ) {
                $search++;
                next;
            }
            my $run_len = 0;
            $run_len++ while ( $search + $run_len < $n && substr( $line, $search + $run_len, 1 ) eq '`' );
            if ( $run_len == $tick_len ) {
                $close = $search + $run_len;
                last;
            }
            $search += $run_len;
        }

        if ( $close != -1 ) {
            $out .= ' ';
            $i = $close;
        }
        else {
            $out .= substr( $line, $i, $tick_len );
            $i += $tick_len;
        }
    }
    return $out;
}

for my $file (sort @spec_files) {
    my $filepath = "$spec_dir/$file";
    open(my $fh, '<', $filepath) or die "Cannot read $filepath: $!";
    my $content = do { local $/; <$fh> };
    close($fh);

    my $is_strict_file = $is_strict{$file} // 0;
    print "Checking $file (strict: " . ($is_strict_file ? "YES" : "no") . ")...\n";

    my $report_issue = sub {
        my ($msg) = @_;
        if ($is_strict_file) {
            print "  [ERROR] $msg\n";
            $errors++;
        } else {
            print "  [WARN] $msg\n";
        }
    };

    # 1. Parse YAML frontmatter or comments for test_file
    my $test_file = 'N/A';
    if ($content =~ /^---\s*\n(.*?)\n---\s*\n/s) {
        my $yaml = $1;
        if ($yaml =~ /test_file:\s*(\S+)/) {
            $test_file = $1;
        }
    }

    # Verify if defined test_file actually exists
    if ($test_file ne 'N/A' && $test_file ne 'none') {
        my $full_test_path = "$script_dir/../$test_file";
        if (!-f $full_test_path) {
            $report_issue->("Defined test_file '$test_file' does not exist!");
        }
    }

    # 2. Check headers (must have H1 '# Specification:' and H2 '## Goal', '## Verification' or '## Implementation Details')
    if ($content !~ /^#\s+Specification:/m && $content !~ /^#\s+\[?Specification\]?:/m) {
        # Fall back to checking any H1 title
        if ($content !~ /^#\s+/m) {
            $report_issue->("Missing H1 Title (# Specification Name)");
        }
    }
    if ($content !~ /^##\s+Goal/m) {
        $report_issue->("Missing '## Goal' section");
    }
    if ($content !~ /^##\s+(Verification|Implementation Details|Integration)/m) {
        $report_issue->("Missing '## Verification' or '## Implementation Details' section");
    }

    # 3. Reject workstation-specific file:// URIs outside code fences and inline code spans
    my $fence_char;
    my $fence_len = 0;
    for my $line ( split /\r?\n/, $content ) {
        if ( defined $fence_char ) {
            if ( $line =~ /^\s{0,3}\Q$fence_char\E{$fence_len,}\s*$/ ) {
                undef $fence_char;
                $fence_len = 0;
            }
            next;
        }
        if ( $line =~ /^\s{0,3}(`{3,}|~{3,})(.*)$/ ) {
            my ( $marker, $info ) = ( $1, $2 );
            my $ch = substr( $marker, 0, 1 );
            if ( $ch eq '~' || index( $info, '`' ) == -1 ) {
                $fence_char = $ch;
                $fence_len  = length($marker);
                next;
            }
        }
        my $scan_line = _strip_inline_code($line);
        while ( $scan_line =~ /\[[^\]]+\]\(([^)]+)\)/g ) {
            my $link = $1;
            if ( $link =~ /^file:/i ) {
                $report_issue->("Forbidden file:// URI '$link' (use a Git-native relative path)");
            }
        }
    }

    # Extract spec title for matrix
    my $title = $file;
    if ($content =~ /^#\s+(?:Specification:\s*)?([^\n]+)/m) {
        $title = $1;
        $title =~ s/^\s+|\s+$//g;
    }

    push @matrix_entries, {
        spec_name => $title,
        spec_path => "documentation/specifications/$file",
        test_file => $test_file
    };
}

if ($errors > 0) {
    print "\n[FAIL] Specification Audit encountered $errors error(s).\n";
    exit 1;
}

print "[OK] All specifications parsed successfully and passed consistency checks.\n";

# 4. Rebuild Spec-to-Test Mapping Matrix in QUALITY_AND_TESTING.md
if (-f $qa_file) {
    print "Updating Spec-to-Test matrix in $qa_file...\n";
    open(my $qfh, '<', $qa_file) or die "Cannot read $qa_file: $!";
    my $qa_content = do { local $/; <$qfh> };
    close($qfh);

    # Construct the matrix table markdown
    my $matrix_md = "<!-- SPEC_TEST_MATRIX_START -->\n";
    $matrix_md .= "### 🗺️ Specification-to-Test Suite Mapping Matrix\n\n";
    $matrix_md .= "| Specification Document | Path | Target Test File / Suite |\n";
    $matrix_md .= "| :--- | :--- | :--- |\n";
    for my $entry (@matrix_entries) {
        my $test_link = ( $entry->{test_file} eq 'N/A' || $entry->{test_file} eq 'none' )
          ? $entry->{test_file}
          : "[$entry->{test_file}](../$entry->{test_file})";
        my $rel_spec  = $entry->{spec_path};
        $rel_spec =~ s{^documentation/}{};
        $matrix_md .= sprintf("| **%s** | [%s](%s) | %s |\n",
            $entry->{spec_name},
            basename($entry->{spec_path}),
            $rel_spec,
            $test_link
        );
    }
    $matrix_md .= "\n<!-- SPEC_TEST_MATRIX_END -->";

    # Replace matrix block or append to the end of QUALITY_AND_TESTING.md
    my $updated_qa_content = $qa_content;
    if ($updated_qa_content =~ /<!-- SPEC_TEST_MATRIX_START -->.*?<!-- SPEC_TEST_MATRIX_END -->/s) {
        $updated_qa_content =~ s/<!-- SPEC_TEST_MATRIX_START -->.*?<!-- SPEC_TEST_MATRIX_END -->/$matrix_md/s;
    } else {
        $updated_qa_content .= "\n\n## 🗺️ Verification Traceability Matrix\n\n$matrix_md\n";
    }

    if ($updated_qa_content eq $qa_content) {
        print "[OK] QA matrix already up to date in $qa_file.\n";
    } else {
        open(my $qout, '>', $qa_file) or die "Cannot write $qa_file: $!";
        print $qout $updated_qa_content;
        close($qout);
        print "[OK] QA matrix successfully updated in $qa_file.\n";
    }
} else {
    warn "[WARN] QUALITY_AND_TESTING.md not found. Matrix update skipped.\n";
}

exit 0;
