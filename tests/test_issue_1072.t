#!/usr/bin/env perl
# ===========================================================================
# Test:        test_issue_1072.t
# Description: --forcestorage overrides SSD/NVMe auto-detection (issue #1072).
# ===========================================================================
use strict;
use warnings;
no warnings qw(once redefine);
use Test::More;
use File::Temp qw(tempdir);
use File::Path qw(make_path);
use File::Spec;

{
    local @ARGV = ();
    require './mysqltuner.pl';
}

my @output;
*main::which                  = sub { return 0; };
*main::execute_system_command = sub { return (); };
*main::select_array           = sub { return (); };
*main::infoprint              = sub { push @output, "INFO: $_[0]" };
*main::badprint               = sub { push @output, "BAD: $_[0]" };
*main::goodprint              = sub { push @output, "GOOD: $_[0]" };
*main::debugprint             = sub { };
*main::subheaderprint         = sub { push @output, "SUBHEADER: $_[0]" };

# Fake /sys/block tree with a single disk
sub fake_disk {
    my ($rotational) = @_;
    my $dir = tempdir( CLEANUP => 1 );
    make_path("$dir/vda/queue");
    open( my $fh, '>', "$dir/vda/queue/rotational" ) or die $!;
    print $fh "$rotational\n";
    close($fh);
    return $dir;
}

subtest 'CLI validation' => sub {
    my $null = File::Spec->devnull();
    for my $val (qw(ssd nvme hdd none HDD)) {
        system("\"$^X\" ./mysqltuner.pl --forcestorage $val --help >$null 2>&1");
        is( $?, 0, "--forcestorage $val accepted" );
    }
    my $err = `"$^X" ./mysqltuner.pl --forcestorage floppy --help 2>&1`;
    isnt( $?, 0, 'unknown storage type rejected' );
    like( $err, qr/Value "floppy" invalid for option forcestorage/, 'error names the option' );
};

subtest 'detect_infrastructure honours --forcestorage' => sub {
    my @cases = (

        # forced, rotational flag, expected
        [ '',     0, 'SSD/NVMe' ],
        [ '',     1, 'HDD' ],
        [ 'hdd',  0, 'HDD' ],
        [ 'HDD',  0, 'HDD' ],
        [ 'none', 0, 'unknown' ],
        [ 'ssd',  1, 'SSD/NVMe' ],
        [ 'nvme', 1, 'SSD/NVMe' ],
    );
    for my $case (@cases) {
        my ( $forced, $rotational, $expected ) = @$case;
        local $ENV{'MYSQLTUNER_SYS_BLOCK_DIR'} = fake_disk($rotational);
        local $main::opt{'forcestorage'} = $forced;
        my $label = "forced='$forced' rotational=$rotational";
        is( main::detect_infrastructure()->{'storage_type'}, $expected, "$label -> $expected" );
        is( $main::storage_type, $expected, "$label sets \$storage_type" );
    }
};

subtest 'InnoDB recommendations follow the forced type' => sub {
    local $ENV{'MYSQLTUNER_SYS_BLOCK_DIR'} = fake_disk(0);
    %main::myvar = (
        %main::myvar,
        have_innodb              => 'YES',
        version                  => '8.4.3',
        version_comment          => 'MySQL Community Server - GPL',
        innodb_version           => '8.4.3',
        innodb_flush_neighbors   => 1,
        innodb_io_capacity       => 200,
        innodb_doublewrite_pages => 4,
    );
    ( $main::mysqlvermajor, $main::mysqlverminor, $main::mysqlvermicro ) = ( 8, 4, 3 );

    my $run = sub {
        local $main::opt{'forcestorage'} = shift;
        @output           = ();
        @main::adjvars    = ();
        @main::generalrec = ();
        main::detect_infrastructure();
        main::mysql_innodb();
        return join( "\n", @output, @main::adjvars, @main::generalrec );
    };

    my $auto = $run->('');
    like( $auto, qr/Detected Storage Type: SSD\/NVMe/,       'auto: detection reported' );
    like( $auto, qr/innodb_flush_neighbors = 0/,             'auto: SSD flush advice' );
    like( $auto, qr/innodb_io_capacity \(>= 2000\)/,         'auto: SSD io_capacity advice' );
    like( $auto, qr/Set innodb_doublewrite_pages = 128/,     'auto: doublewrite advice kept' );

    my $hdd = $run->('hdd');
    like( $hdd, qr/Storage Type: HDD \(set by --forcestorage\)/, 'hdd: override reported' );
    like( $hdd, qr/innodb_flush_neighbors is enabled for HDD/,   'hdd: HDD check used' );
    unlike( $hdd, qr/SSD/, 'hdd: no SSD advice' );

    my $none = $run->('none');
    unlike( $none, qr/SSD|HDD|Infrastructure-Aware/, 'none: no storage-specific advice' );

    my $ssd = $run->('ssd');
    like( $ssd, qr/innodb_flush_neighbors = 0/, 'ssd: SSD flush advice' );
};

done_testing();
