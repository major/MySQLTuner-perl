#!/usr/bin/env perl
# ===========================================================================
# Script:      build/check_changelog_gate.pl
# Description: Quality Gate for Changelog & Release Artifacts Schema Validation.
#              Audits Conventional Commit types, category ordering, and issue tags.
# Author:      Jean-Marie Renouard / Antigravity
# Dependencies: strict, warnings, File::Spec, Cwd
# Usage:       perl build/check_changelog_gate.pl
# ===========================================================================
use strict;
use warnings;
use File::Spec;
use Cwd qw(getcwd);
use FindBin;
use lib $FindBin::RealBin;
use Getopt::Long;
use ChangelogSort qw(%CATEGORY_PRIORITY parse_changelog_entry changelog_entry_cmp sync_changelog_file);

my $PROJECT_ROOT   = getcwd();
my $errors         = 0;
my $sync_changelog = 0;

GetOptions(
    'sync-changelog' => \$sync_changelog,
) or die "Error in command line arguments\n";

print "Running Changelog & Release Schema Quality Gate...\n";

# 1. Read Current Version
my $v_file = File::Spec->catfile( $PROJECT_ROOT, 'CURRENT_VERSION.txt' );
open my $vfh, '<', $v_file or die "Cannot open $v_file: $!\n";
my $target_ver = <$vfh>;
close $vfh;
chomp $target_ver;
$target_ver =~ s/^\s+|\s+$//g;

print "Current Target Release: v$target_ver\n";

my $cl_file = File::Spec->catfile( $PROJECT_ROOT, 'Changelog' );
if ($sync_changelog) {
    my $changed = sync_changelog_file( $cl_file, $target_ver );
    print $changed
      ? "Synchronized Changelog ordering for v$target_ver.\n"
      : "Changelog ordering already synchronized for v$target_ver.\n";
}

# 2. Audit Changelog Latest Block
open my $clfh, '<', $cl_file or die "Cannot open $cl_file: $!\n";
my $in_current_block = 0;
my @current_entries;
my $cl_line_num = 0;

while ( my $line = <$clfh> ) {
    $cl_line_num++;
    if ( $line =~ /^(\d+\.\d+\.\d+)\s+\d{4}-\d{2}-\d{2}/ ) {
        my $ver = $1;
        if ( $ver eq $target_ver ) {
            $in_current_block = 1;
            next;
        }
        else {
            last if $in_current_block; # Exit after current version block
        }
    }

    if ($in_current_block) {
        if ( my $parsed = parse_changelog_entry($line) ) {
            push @current_entries, {
                line   => $cl_line_num,
                type   => $parsed->{type},
                desc   => $parsed->{desc},
                raw    => $line,
                parsed => $parsed,
            };
        }
        elsif ( $line =~ /^\s*-\s*(.+)$/ ) {
            print STDERR "  [FAIL] Changelog:$cl_line_num -> Entry does not match Conventional Commit format: $line";
            $errors++;
        }
    }
}
close $clfh;

print "\nAudited " . scalar(@current_entries) . " entries in latest Changelog block (v$target_ver):\n";

my $last_priority = 0;
my $prev_parsed   = undef;
foreach my $entry (@current_entries) {
    my $type        = $entry->{type};
    my $curr_parsed = $entry->{parsed};
    my $prio        = $CATEGORY_PRIORITY{$type} // 99;

    unless ( exists $CATEGORY_PRIORITY{$type} ) {
        print STDERR "  [FAIL] Changelog:$entry->{line} -> Unknown Conventional Commit type '$type'\n";
        $errors++;
    }

    if ( $prio < $last_priority ) {
        print STDERR "  [FAIL] Changelog:$entry->{line} -> Category ordering violation: type '$type' (priority $prio) appears after a lower priority entry (priority $last_priority)\n";
        $errors++;
    }
    elsif ( $prio == $last_priority && defined $prev_parsed && changelog_entry_cmp( $prev_parsed, $curr_parsed ) > 0 ) {
        print STDERR "  [FAIL] Changelog:$entry->{line} -> Intra-category (scope, description) ordering violation: '$curr_parsed->{raw}' appears after '$prev_parsed->{raw}'\n";
        $errors++;
    }
    $last_priority = $prio;
    $prev_parsed   = $curr_parsed;

    # Check for issue reference (single '(#1234)' or comma-separated '(#107, #109)')
    unless ( $entry->{desc} =~ /\(#\d+(?:\s*,\s*#\d+)*\)/ ) {
        print STDERR "  [WARN] Changelog:$entry->{line} -> Missing issue reference '(#1234)' in: $entry->{desc}\n";
    }
}

# 3. Audit Release Notes File Existence & Schema
my $rel_file = File::Spec->catfile( $PROJECT_ROOT, 'releases', "v${target_ver}.md" );
if ( -f $rel_file && -s $rel_file > 0 ) {
    open my $rfh, '<', $rel_file or die "Cannot open $rel_file: $!\n";
    my $rel_content = do { local $/; <$rfh> };
    close $rfh;

    if ( $rel_content =~ /##\s*.*?Executive Summary/i ) {
        print "  [OK] Release Notes v$target_ver has Executive Summary section\n";
    }
    else {
        print STDERR "  [FAIL] Release Notes v$target_ver missing '## Executive Summary' section\n";
        $errors++;
    }
}
else {
    print STDERR "  [FAIL] Missing or empty release notes file: $rel_file\n";
    $errors++;
}

print "\n--- Quality Gate Summary ---\n";
print "Total Errors: $errors\n";

if ( $errors > 0 ) {
    print STDERR "\n[FAIL] Changelog and Release Schema Quality Gate failed with $errors errors.\n";
    exit 1;
}

print "\n[OK] Changelog and Release Notes schema validation passed cleanly for v$target_ver.\n";
exit 0;
