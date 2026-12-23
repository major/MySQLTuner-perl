#!/usr/bin/env perl
# ===========================================================================
# Test:        tests/unit_cli_quoting_and_io.t
# Description: Unit tests for Issue #94: shell quoting of --host, --socket,
#              --pipe_name, --protocol in mysql_setup(); 3-arg open() in
#              dump_into_file(); shared Core Perl IO::Compress::Gzip dump
#              helper (_write_dump_output); and infoprintcmd() routing via
#              execute_system_command().
# ===========================================================================
use strict;
use warnings;
use Test::More;
use File::Basename qw(dirname);
use File::Spec;
use File::Temp qw(tempdir);
use Cwd qw(abs_path);
use IO::Uncompress::Gunzip qw(gunzip $GunzipError);

my $PROJECT_ROOT = abs_path( File::Spec->catdir( dirname(__FILE__), '..' ) );
my $script = File::Spec->catfile( $PROJECT_ROOT, 'mysqltuner.pl' );
my $helper = File::Spec->catfile( $PROJECT_ROOT, 'tests', 'MySQLTuner', 'TestHelper.pm' );

require $script;
require $helper;

subtest 'Subtest 1: mysql_setup() safely shell-quotes --host, --socket, --pipe_name, and --protocol' => sub {
    no warnings 'redefine', 'once';

    my $tmpdir      = tempdir( CLEANUP => 1 );
    my $pwn         = File::Spec->catfile( $tmpdir, 'pwned' );
    my $mock_client = File::Spec->catfile( $tmpdir, 'mock_mysql' );
    open my $mcfh, '>', $mock_client or die "Cannot create $mock_client: $!";
    print $mcfh "#!/bin/sh\nexit 0\n";
    close $mcfh;
    chmod 0755, $mock_client;

    my @cases = (
        {
            name => 'malicious --host with semicolon injection',
            opts => { host => "127.0.0.1; touch $pwn", port => 3306 },
            re   => qr/-h '127\.0\.0\.1; touch \Q$pwn\E' -P 3306/,
        },
        {
            name => 'malicious --socket with spaces, quote, and command substitution',
            opts => { socket => "/tmp/my sock' \$(touch $pwn).sock" },
            re   => qr/-S '\/tmp\/my sock'\\'' \$\(touch \Q$pwn\E\)\.sock'/,
        },
        {
            name => 'malicious --pipe_name with pipe injection',
            opts => { pipe => 1, pipe_name => "mypipe|touch $pwn" },
            re   => qr/-W -S 'mypipe\|touch \Q$pwn\E'/,
        },
        {
            name => 'malicious --protocol with command substitution',
            opts => { protocol => "TCP\$(touch $pwn)" },
            re   => qr/--protocol='TCP\$\(touch \Q$pwn\E\)'/,
        },
    );

    for my $tc (@cases) {
        MySQLTuner::TestHelper::reset_state();
        unlink $pwn if -e $pwn;

        local *main::infoprint      = sub { };
        local *main::badprint       = sub { };
        local *main::goodprint      = sub { };
        local *main::debugprint     = sub { };
        local *main::subheaderprint = sub { };
        local *main::is_remote      = sub () { return 0 };
        local *main::select_one     = sub { return '8.0.36' };
        local *main::select_array   = sub { return ("version\t8.0.36") };
        local *main::check_privileges = sub { };

        my @cmds;
        local *main::execute_system_command = sub {
            my ($cmd) = @_;
            push @cmds, $cmd;
            return "mysqld is alive" if $cmd =~ /mysqld is alive/;
            return "";
        };

        local $main::mysqlcmd      = $mock_client;
        local $main::mysqladmincmd = $mock_client;
        local $main::remotestring  = '';
        local $main::mysqllogin    = '';
        local %main::opt = (
            user          => 'root',
            pass          => 'secret',
            noask         => 1,
            mysqlcmd      => $mock_client,
            mysqladmincmd => $mock_client,
            %{ $tc->{opts} },
        );

        my $ok = eval { main::mysql_setup(); 1 };
        ok( $ok, "$tc->{name}: mysql_setup completes cleanly" );
        like( $main::remotestring, $tc->{re}, "$tc->{name}: remotestring is properly shell-quoted" );

        # Execute the quoted remotestring under real /bin/sh to verify zero command injection
        my $sh_rc = system( '/bin/sh', '-c', "printf '%s' $main::remotestring >/dev/null 2>&1" );
        is( $sh_rc, 0, "$tc->{name}: /bin/sh parses quoted remotestring safely" );
        ok( !-e $pwn, "$tc->{name}: injected touch marker was never created" );
    }

    # Verify plain safe tokens remain unquoted for backward compatibility
    is( main::_shell_quote_safe('localhost'), 'localhost', 'plain hostname left unquoted' );
    is( main::_shell_quote_safe('/var/lib/mysql/mysql.sock'), '/var/lib/mysql/mysql.sock', 'plain socket path left unquoted' );
    is( main::_shell_quote_safe('-badflag'), '\'-badflag\'', 'leading hyphen single-quoted' );
    is( main::_shell_quote_safe(''), '\'\'', 'empty string single-quoted' );
};

subtest 'Subtest 2: 3-arg open() in dump_into_file() and source audit' => sub {
    no warnings 'redefine', 'once';
    MySQLTuner::TestHelper::reset_state();

    open my $sfh, '<', $script or die "Cannot read $script: $!";
    my $src = do { local $/; <$sfh> };
    close $sfh;
    my ($code) = split /^__(?:END|DATA)__/, $src;

    ok( $code !~ /open\s*\(\s*\$\w+\s*,\s*">\$\w+"\s*\)/, 'No 2-arg open($fh, ">$var") remains in mysqltuner.pl' );
    ok( $code !~ /\|\s*-\s*,\s*"\$gzip_bin/, 'No shell-pipe gzip open() remains in mysqltuner.pl' );

    my $tmpdir = tempdir( CLEANUP => 1 );
    local *main::badprint  = sub { };
    local *main::infoprint = sub { };
    local %main::opt = (
        dumpdir         => $tmpdir,
        'compress-dump' => 0,
    );
    local %main::exported_manifest = ();

    # Filename with '>' would misbehave under 2-arg open(); 3-arg open() treats it literally
    my $tricky_name = 'out>literal.txt';
    main::dump_into_file( $tricky_name, "hello 3-arg open\n" );
    my $expected_path = File::Spec->catfile( $tmpdir, $tricky_name );
    ok( -f $expected_path, '3-arg open() creates literal file even with leading/embedded >' );

    open my $rfh, '<', $expected_path or die "Cannot read $expected_path: $!";
    my $got = do { local $/; <$rfh> };
    close $rfh;
    is( $got, "hello 3-arg open\n", 'File content written accurately via 3-arg open()' );
};

subtest 'Subtest 3: Core Perl IO::Compress::Gzip dump helper works without external gzip binary' => sub {
    no warnings 'redefine', 'once';
    MySQLTuner::TestHelper::reset_state();

    my $tmpdir = tempdir( CLEANUP => 1 );

    local *main::badprint               = sub { };
    local *main::infoprint              = sub { };
    local *main::debugprint             = sub { };
    local *main::which                  = sub { return undef };    # Simulate minimal container without external gzip
    local *main::select_array_with_headers = sub {
        return ( "col1\tcol2", "val1\tval\"2" );
    };

    local %main::opt = (
        dumpdir         => $tmpdir,
        'compress-dump' => 1,
        debug           => 0,
    );
    local %main::exported_manifest = ();

    # 1. Direct _write_dump_output compressed & uncompressed
    my $plain_target = File::Spec->catfile( $tmpdir, 'direct.txt' );
    my ( $plain_out, $plain_comp ) = main::_write_dump_output( $plain_target, "plain-data\n", 0 );
    is( $plain_out, $plain_target, '_write_dump_output uncompressed keeps original path' );
    is( $plain_comp, 0, '_write_dump_output uncompressed returns flag 0' );

    my $gz_target = File::Spec->catfile( $tmpdir, 'direct.csv' );
    my ( $gz_out, $gz_comp ) = main::_write_dump_output( $gz_target, "a,b\n1,2\n", 1 );
    is( $gz_out, "$gz_target.gz", '_write_dump_output compressed appends .gz' );
    is( $gz_comp, 1, '_write_dump_output compressed returns flag 1' );

    my $uncompressed = '';
    ok( gunzip( $gz_out => \$uncompressed ), "IO::Uncompress::Gunzip reads Core gzip output: $GunzipError" );
    is( $uncompressed, "a,b\n1,2\n", 'Decompressed payload matches original bytes' );

    # 2. dump_into_file with .csv and uppercase .CSV under --compress-dump=1 without gzip binary
    main::dump_into_file( 'metrics.csv', "k,v\nx,42" );
    my $csv_gz = File::Spec->catfile( $tmpdir, 'metrics.csv.gz' );
    ok( -f $csv_gz, 'dump_into_file creates .csv.gz without external gzip binary' );
    my $csv_plain = '';
    ok( gunzip( $csv_gz => \$csv_plain ), 'dump_into_file .csv.gz decompresses cleanly' );
    is( $csv_plain, "k,v\nx,42\n", 'dump_into_file .csv.gz preserves trailing newline and content' );
    is( $main::exported_manifest{'metrics.csv.gz'}{'compressed'}, 1, 'Manifest marks metrics.csv.gz as compressed' );

    main::dump_into_file( 'UPPER.CSV', "a,b\n1,2" );
    ok( -f File::Spec->catfile( $tmpdir, 'UPPER.CSV.gz' ), 'dump_into_file compresses uppercase .CSV case-insensitively' );

    # 3. select_csv_file under --compress-dump=1 without gzip binary
    my $sel_csv = File::Spec->catfile( $tmpdir, 'query_out.csv' );
    main::select_csv_file( $sel_csv, 'SELECT 1' );
    ok( -f "$sel_csv.gz", 'select_csv_file creates .csv.gz without external gzip binary' );
    my $sel_plain = '';
    ok( gunzip( "$sel_csv.gz" => \$sel_plain ), 'select_csv_file .csv.gz decompresses cleanly' );
    is( $sel_plain, "\"col1\",\"col2\"\n\"val1\",\"val\"\"2\"\n", 'select_csv_file CSV content preserved inside gzip' );
};

subtest 'Subtest 4: infoprintcmd() routes commands through execute_system_command()' => sub {
    no warnings 'redefine', 'once';
    MySQLTuner::TestHelper::reset_state();

    my @cmd_prints;
    my @exec_calls;
    my @ml_lines;

    local *main::cmdprint = sub { push @cmd_prints, $_[0] };
    local *main::execute_system_command = sub {
        my ($cmd) = @_;
        push @exec_calls, $cmd;
        return ( "line one\n", "\n", "line two\n" );
    };
    local *main::infoprintml = sub { push @ml_lines, @_ };

    main::infoprintcmd('uname -a');

    is_deeply( \@cmd_prints, ['uname -a'], 'cmdprint invoked with command string' );
    is_deeply( \@exec_calls, ['uname -a'], 'execute_system_command invoked instead of raw backticks' );
    is_deeply( \@ml_lines, [ "line one\n", "line two\n" ], 'infoprintml receives non-blank lines from execute_system_command' );
};

done_testing();
