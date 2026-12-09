#!/usr/bin/env perl
# ===========================================================================
# Script:      build/updateCVElist.pl
# Description: Fetches and updates MySQL and MariaDB CVE vulnerabilities
#              from NVD API 2.0 using pure Perl (Core HTTP::Tiny & JSON::PP).
# Author:      Jean-Marie Renouard / Antigravity
# Project:     MySQLTuner-perl
# ===========================================================================
use strict;
use warnings;
use HTTP::Tiny;
use JSON::PP;
use File::Spec;
use Cwd qw(getcwd);

my $PROJECT_ROOT    = getcwd();
my $OUTPUT_FILE     = File::Spec->catfile( $PROJECT_ROOT, "vulnerabilities.csv" );
my $THRESHOLDS_FILE = File::Spec->catfile(
    $PROJECT_ROOT, "docs", "03-reference", "configuration", "thresholds-and-files.md"
);
my $NVD_API_URL      = "https://services.nvd.nist.gov/rest/json/cves/2.0";
my $RESULTS_PER_PAGE = 2000;
my $DELAY_SECONDS    = 6;

my @TARGET_CPES = (
    "cpe:2.3:a:oracle:mysql_server",
    "cpe:2.3:a:mariadb:mariadb"
);

sub count_csv_rows {
    my ($csv_path) = @_;
    open my $fh, '<:raw', $csv_path
      or die "Cannot open $csv_path for reading: $!\n";
    my $count = 0;
    while ( my $line = <$fh> ) {
        $line =~ s/[\r\n]+$//;
        next if $line =~ /^\s*$/;
        $count++;
    }
    close $fh or die "Cannot close $csv_path after reading: $!\n";
    return $count;
}

sub sync_thresholds_doc {
    my ( $thresholds_path, $row_count ) = @_;

    if ( !defined $row_count || $row_count !~ /^\d+$/ || $row_count == 0 ) {
        die "Invalid CVE row count for $thresholds_path\n";
    }

    open my $rfh, '<:raw', $thresholds_path
      or die "Cannot open $thresholds_path for reading: $!\n";
    local $/ = undef;
    my $content = <$rfh>;
    close $rfh or die "Cannot close $thresholds_path after reading: $!\n";

    $content = '' unless defined $content;

    my $updated = (
        $content =~ s{(`vulnerabilities\.csv`\s*\|\s*Semicolon CSV \()`\d+`( rows\))}{${1}`$row_count`${2}}
    );
    if ( !$updated ) {
        die "Could not match vulnerabilities.csv row count pattern in $thresholds_path\n";
    }

    open my $wfh, '>:raw', $thresholds_path
      or die "Cannot open $thresholds_path for writing: $!\n";
    print {$wfh} $content
      or die "Cannot write to $thresholds_path: $!\n";
    close($wfh) or die "Cannot close $thresholds_path after writing: $!\n";

    return $row_count;
}

my $sync_docs = 0;
foreach my $arg (@ARGV) {
    if ( $arg eq "--sync-docs" ) {
        $sync_docs = 1;
    }
    else {
        die "Unknown option: $arg\n";
    }
}

if ($sync_docs) {
    die "Missing CVE CSV file: $OUTPUT_FILE\n"
      unless -f $OUTPUT_FILE;
    die "Missing thresholds documentation file: $THRESHOLDS_FILE\n"
      unless -f $THRESHOLDS_FILE;

    my $row_count = count_csv_rows($OUTPUT_FILE);
    die "CVE CSV file contains 0 non-empty rows: $OUTPUT_FILE\n"
      if $row_count == 0;

    sync_thresholds_doc( $THRESHOLDS_FILE, $row_count );
    print "Synchronized $THRESHOLDS_FILE with $row_count CVE rows.\n";
    exit(0);
}

my $http = HTTP::Tiny->new(
    agent   => "MySQLTuner-CVE-Updater/2.0",
    timeout => 30
);

unlink $OUTPUT_FILE if -f $OUTPUT_FILE;

open( my $out_fh, ">", $OUTPUT_FILE ) or die "Cannot open $OUTPUT_FILE: $!";
print "Fetching vulnerabilities from NVD API 2.0...\n";

my $row_count    = 0;
my $fetch_errors = 0;

foreach my $cpe (@TARGET_CPES) {
    print "Processing CPE: $cpe\n";
    my $start_index   = 0;
    my $total_results = 1;

    while ( $start_index < $total_results ) {
        my $url = "$NVD_API_URL?virtualMatchString=$cpe&resultsPerPage=$RESULTS_PER_PAGE&startIndex=$start_index";
        print "  Requesting: $url\n";

        my $response = $http->get($url);
        if ( !$response->{success} ) {
            $fetch_errors++;
            warn "  ERROR: Failed to fetch data: $response->{status} $response->{reason}\n";
            last;
        }

        my $data = eval { decode_json( $response->{content} ) };
        if ( !$data ) {
            $fetch_errors++;
            warn "  ERROR: Failed to parse JSON response: $@\n";
            last;
        }

        $total_results = $data->{totalResults} // 0;
        my @vulnerabilities = @{ $data->{vulnerabilities} // [] };
        print "  Found " . scalar(@vulnerabilities) . " vulnerabilities (Total: $total_results)\n";

        foreach my $v (@vulnerabilities) {
            my $cve    = $v->{cve};
            my $cve_id = $cve->{id};
            my $status = $cve->{vulnStatus} // 'PUBLISHED';

            my $description = "";
            foreach my $desc ( @{ $cve->{descriptions} // [] } ) {
                if ( $desc->{lang} eq 'en' ) {
                    $description = $desc->{value};
                    last;
                }
            }
            $description =~ s/;/ /g;
            $description =~ s/\n/ /g;
            $description = substr( $description, 0, 200 ) . "..." if length($description) > 200;

            my %seen_versions;
            foreach my $config ( @{ $cve->{configurations} // [] } ) {
                foreach my $node ( @{ $config->{nodes} // [] } ) {
                    foreach my $match ( @{ $node->{cpeMatch} // [] } ) {
                        if ( $match->{criteria} =~ /^\Q$cpe\E/ ) {
                            my $v_end = $match->{versionEndIncluding}
                              || $match->{versionEndExcluding}
                              || "";

                            if ( !$v_end && $match->{criteria} =~ /:([^:]+)$/ ) {
                                $v_end = $1;
                                next if $v_end eq '*';
                            }

                            if ( $v_end && $v_end =~ /^(\d+)\.(\d+)\.(\d+)/ ) {
                                my $major = $1;
                                my $minor = $2;
                                my $micro = $3;

                                if ( $match->{versionEndExcluding} ) {
                                    if ( $micro > 0 ) {
                                        $micro--;
                                    }
                                    else {
                                        next;
                                    }
                                }

                                my $full_v = "$major.$minor.$micro";
                                next if $seen_versions{$full_v};
                                $seen_versions{$full_v} = 1;

                                print $out_fh "$full_v;$major;$minor;$micro;$cve_id;$status;$description\n"
                                  or die "Cannot write to $OUTPUT_FILE: $!\n";
                                $row_count++;
                            }
                        }
                    }
                }
            }
        }

        $start_index += $RESULTS_PER_PAGE;
        if ( $start_index < $total_results ) {
            print "  Waiting $DELAY_SECONDS seconds before next page...\n";
            sleep($DELAY_SECONDS);
        }
    }
}

close($out_fh) or die "Cannot close $OUTPUT_FILE: $!\n";
print "Done! Output saved to $OUTPUT_FILE ($row_count rows)\n";

if ( -f $THRESHOLDS_FILE && !$fetch_errors && $row_count > 0 ) {
    sync_thresholds_doc( $THRESHOLDS_FILE, $row_count );
    print "Synchronized $THRESHOLDS_FILE with $row_count CVE rows.\n";
}
elsif ( $fetch_errors || $row_count == 0 ) {
    warn "WARNING: Skipping documentation sync for $THRESHOLDS_FILE (fetch_errors=$fetch_errors, row_count=$row_count).\n";
}
else {
    warn "WARNING: Skipping documentation sync; missing $THRESHOLDS_FILE.\n";
}

exit(0);
