#!/usr/bin/env perl
# ===========================================================================
# Test:        tests/test_issue_1055.t
# Description: Regression test for Issue #1055 (CentOS 7 / Perl 5.16.3
#              compile error: '"no" not allowed in expression' inside map/grep).
# ===========================================================================
use strict;
use warnings;
use Test::More;
use File::Basename qw(dirname);
use File::Spec;
use Cwd qw(abs_path);

my $PROJECT_ROOT = abs_path( File::Spec->catdir( dirname(__FILE__), '..' ) );

subtest 'Subtest 1: Static scan bans no/use pragmas inside map/grep blocks' => sub {
    my @targets = (
        File::Spec->catfile( $PROJECT_ROOT, 'mysqltuner.pl' ),
        glob( File::Spec->catfile( $PROJECT_ROOT, 'build', '*.pl' ) ),
        glob( File::Spec->catfile( $PROJECT_ROOT, 'build', '*.pm' ) ),
        grep { File::Basename::basename($_) ne 'test_issue_1055.t' }
          glob( File::Spec->catfile( $PROJECT_ROOT, 'tests', '*.t' ) ),
    );

    cmp_ok( scalar(@targets), '>', 50, 'Scanning mysqltuner.pl, build scripts, and tests' );

    my @violations;
    for my $path (@targets) {
        open my $fh, '<', $path or die "Cannot open $path: $!";
        my $in_pod              = 0;
        my $lineno              = 0;
        my $pending_block_line  = 0;
        while ( my $line = <$fh> ) {
            $lineno++;
            if ( $line =~ /^=(?:head\d|pod|over|item|back|begin|for|encoding)/ ) {
                $in_pod             = 1;
                $pending_block_line = 0;
                next;
            }
            if ( $line =~ /^=cut\b/ ) {
                $in_pod = 0;
                next;
            }
            next if $in_pod;
            last if $line =~ /^__(?:END|DATA)__\s*$/;
            next if $line =~ /^\s*(?:#.*)?$/;

            if ( $pending_block_line && $line =~ /^\s*(?:no|use)\b/ ) {
                push @violations, "$path:$pending_block_line: $line";
            }
            $pending_block_line = 0;

            if ( $line =~ /\b(?:map|grep)\s*\{\s*(?:no|use)\b/ ) {
                push @violations, "$path:$lineno: $line";
            }
            elsif ( $line =~ /\b(?:map|grep)\s*\{\s*(?:#.*)?$/ ) {
                $pending_block_line = $lineno;
            }
        }
        close $fh;
    }

    is_deeply( \@violations, [], 'Zero map/grep blocks begin with a no/use pragma declaration' )
      or diag join( "\n", @violations );
};

subtest 'Subtest 2: @REPORT_SECTIONS code references match @REPORT_SECTION_NAMES' => sub {
    my $script = File::Spec->catfile( $PROJECT_ROOT, 'mysqltuner.pl' );
    require $script;

    my $count = scalar(@main::REPORT_SECTION_NAMES);
    cmp_ok( $count, '>', 0, '@REPORT_SECTION_NAMES is populated' );
    is( scalar(@main::REPORT_SECTIONS), $count, '@REPORT_SECTIONS length matches @REPORT_SECTION_NAMES' );

    my $mismatch = 0;
    for my $i ( 0 .. $count - 1 ) {
        my $name = $main::REPORT_SECTION_NAMES[$i];
        my $fn   = $main::REPORT_SECTIONS[$i];
        my $expected;
        {
            no strict 'refs';
            $expected = \&{"main::$name"};
        }
        if ( ref($fn) ne 'CODE' || $fn != $expected || !defined(&$fn) ) {
            diag("Mismatch at index $i ($name)");
            $mismatch++;
        }
    }
    is( $mismatch, 0, 'Every @REPORT_SECTIONS entry resolves to the exact CODE ref of its named sub' );
};

subtest 'Subtest 3: mysqltuner.pl compiles cleanly under perl -wc' => sub {
    my $script = File::Spec->catfile( $PROJECT_ROOT, 'mysqltuner.pl' );
    my $out    = `$^X -wc "$script" 2>&1`;
    my $rc     = $? >> 8;
    is( $rc, 0, 'perl -wc mysqltuner.pl exits with status 0' ) or diag($out);
    like( $out, qr/syntax OK/, 'perl -wc reports syntax OK' );
};

done_testing();
