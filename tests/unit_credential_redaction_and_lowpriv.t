#!/usr/bin/env perl
use strict;
use warnings;
no warnings 'once';
use Test::More;
use File::Basename;
use File::Spec;
use Cwd 'abs_path';

$SIG{__WARN__} = sub { warn $_[0] unless $_[0] =~ /redefined/ };

my $script_dir = dirname( abs_path(__FILE__) );
my $script     = abs_path( File::Spec->catfile( $script_dir, '..', 'mysqltuner.pl' ) );
require $script;

subtest '_redact_cli_credentials masks secret variants without altering non-secret flags' => sub {
    plan tests => 10;

    is(
        main::_redact_cli_credentials("mysql -u 'root' -p'MySecret_1' -h 127.0.0.1 -P 13384"),
        "mysql -u 'root' -p'[REDACTED]' -h 127.0.0.1 -P 13384",
        'single-quoted -p secret redacted while -P port preserved'
    );
    is(
        main::_redact_cli_credentials("mysql -u 'root' -p'a'\\''b' -h localhost"),
        "mysql -u 'root' -p'[REDACTED]' -h localhost",
        'single-quoted -p secret containing shell-escaped quote redacted'
    );
    is(
        main::_redact_cli_credentials("docker exec db sh -c 'mysql -u '\\''root'\\'' -p'\\''MtE2eSecret'\\'' -e \"SELECT 1\"'"),
        "docker exec db sh -c 'mysql -u '\\''root'\\'' -p'[REDACTED]' -e \"SELECT 1\"'",
        'docker-exec escaped -p secret redacted'
    );
    is(
        main::_redact_cli_credentials('mysql -u root -p"DoubleSecret" -P 3306'),
        'mysql -u root -p"[REDACTED]" -P 3306',
        'double-quoted -p secret redacted'
    );
    is(
        main::_redact_cli_credentials('mysql -u root -pBareSecret --protocol tcp --port 3307'),
        'mysql -u root -p[REDACTED] --protocol tcp --port 3307',
        'unquoted -p secret redacted while --protocol and --port preserved'
    );
    is(
        main::_redact_cli_credentials('perl mysqltuner.pl --pass TopSecret --passwordfile /basic_passwords.txt'),
        'perl mysqltuner.pl --pass [REDACTED] --passwordfile /basic_passwords.txt',
        '--pass value redacted while --passwordfile preserved'
    );
    is(
        main::_redact_cli_credentials('perl mysqltuner.pl --password=EqSecret --pass=EqPass2'),
        'perl mysqltuner.pl --password=[REDACTED] --pass=[REDACTED]',
        '--password= and --pass= values redacted'
    );
    is(
        main::_redact_cli_credentials('MYSQL_PWD=EnvSecret mysql -u root -e "SELECT 1"'),
        'MYSQL_PWD=[REDACTED] mysql -u root -e "SELECT 1"',
        'MYSQL_PWD env assignment redacted'
    );
    is(
        main::_redact_cli_credentials("mysql -u 'root' -p'[REDACTED]' -P 3306"),
        "mysql -u 'root' -p'[REDACTED]' -P 3306",
        'already-redacted token is idempotent'
    );
    is(
        main::_redact_cli_credentials(undef),
        undef,
        'undef input returns undef safely'
    );
};

subtest '_render_html_report_document redacts and HTML-escapes $mysqllogin' => sub {
    plan tests => 3;

    local $main::mysqllogin = " -u 'root' -p'HtmlLeakSecret_99' -h 127.0.0.1 -P 13384";
    local $main::mysqlcmd   = '/usr/bin/mariadb';
    local $main::opt{reportfile} = '/tmp/dummy.html';

    my $ctx = main::_build_html_report_context();
    my $html = main::_render_html_report_document($ctx);

    unlike( $html, qr/HtmlLeakSecret_99/, 'HTML report does not contain plaintext password' );
    like( $html, qr/-p&#39;\[REDACTED\]&#39;|-p'\[REDACTED\]'/, 'HTML report shows redacted password marker' );
    like( $html, qr/13384/, 'HTML report preserves non-secret port metadata' );
};

subtest 'execute_system_command debugprint redacts command credentials' => sub {
    plan tests => 2;

    my @dbg;
    no warnings 'redefine';
    local *main::debugprint = sub { push @dbg, @_ };
    local $main::opt{debug} = 1;
    local $main::opt{container} = undef;
    local $main::opt{remotestring} = undef;
    local $main::opt{ssh} = undef;
    local $main::opt{ssh_host} = undef;

    main::execute_system_command("true -p'DbgCmdSecret_88' --pass DbgPass_77");

    my $joined = join( "\n", @dbg );
    unlike( $joined, qr/DbgCmdSecret_88|DbgPass_77/, 'debugprint does not leak plaintext command secrets' );
    like( $joined, qr/Executing system command:.*\[REDACTED\]/, 'debugprint logs redacted command' );
};

subtest 'get_other_process_memory drops ps env flag and redacts CSV credentials' => sub {
    plan tests => 5;

    local $main::opt{noprocess} = 0;
    local $main::opt{tbstat}    = 1;
    local $main::opt{dumpdir}   = '/tmp/dummy_sec_dump';
    local $main::is_win         = 0;
    local $main::cached_other_process_memory = undef;

    my $seen_cmd = '';
    my ( $dumped_file, $dumped_content );
    no warnings 'redefine';
    local *main::execute_system_command = sub {
        my ($cmd) = @_;
        $seen_cmd = $cmd;
        return (
            '  PID   RSS %CPU COMMAND',
            ' 1234  4096  1.0 perl /mysqltuner.pl --host db --user root --pass ProcSecret_42 --verbose',
            ' 1235  2048  0.5 mysql -u root -pProcShort_11 -h 127.0.0.1 -P 3306',
        );
    };
    local *main::dump_into_file = sub {
        ( $dumped_file, $dumped_content ) = @_;
    };

    main::get_other_process_memory();

    is( $seen_cmd, 'ps axo pid,rss,pcpu,command', 'ps command omits environment-dumping e flag' );
    is( $dumped_file, 'non_mysqld_processes.csv', 'dumps non_mysqld_processes.csv' );
    unlike( $dumped_content, qr/ProcSecret_42|ProcShort_11/, 'CSV does not contain plaintext CLI passwords' );
    like( $dumped_content, qr/--pass \[REDACTED\]/, 'CSV redacts --pass value' );
    like( $dumped_content, qr/-p\[REDACTED\].*-P 3306/, 'CSV redacts -p value while preserving -P port' );
};

subtest 'low-privilege INNODB_TRX empty string produces zero warnings and skips output' => sub {
    plan tests => 3;

    my @warns;
    local $SIG{__WARN__} = sub { push @warns, @_ };
    my @infos;
    no warnings 'redefine';
    local *main::infoprint = sub { push @infos, @_ };
    local *main::badprint  = sub { };
    local *main::subheaderprint = sub { };

    local %main::mycalc = (
        innodb_active_transactions          => '',
        innodb_longest_transaction_duration => '',
    );
    local %main::myvar = (
        have_innodb => 'YES',
    );
    local $main::storage_type = 'unknown';

    main::mysql_innodb();

    is( scalar @warns, 0, 'no numeric warning on empty INNODB_TRX values' ) or diag(@warns);
    ok( !grep( /Active InnoDB Transactions:/, @infos ), 'empty innodb_active_transactions is skipped' );
    ok( !grep( /Longest InnoDB Transaction Duration:/, @infos ), 'empty innodb_longest_transaction_duration is skipped' );
};

subtest 'skip-innodb advice suppressed when enginestats is empty or on MySQL 8+' => sub {
    plan tests => 2;

    my @recs;
    no warnings 'redefine';
    local *main::infoprint = sub { };
    local *main::badprint  = sub { };
    local *main::goodprint = sub { };
    local *main::subheaderprint = sub { };
    local *main::select_array = sub { return () };

    # Case 1: Empty enginestats (e.g. USAGE-only low-privilege user) on MariaDB 11.4
    {
        local %main::enginestats = ();
        local %main::enginecount = ();
        local %main::myvar = ( have_innodb => 'YES' );
        local %main::mystat = ( Uptime => 86400 );
        local @main::generalrec = ();
        local @main::tblist = ();
        local $main::myversion = '11.4.14-MariaDB';
        local $main::mysqlvar{version} = '11.4.14-MariaDB';
        local *main::is_mariadb = sub { return 1 };
        local *main::mysql_version_ge = sub { return 1 };

        main::mysql_stats() if defined &main::mysql_stats;
        @recs = @main::generalrec;
        ok( !grep( /skip-innodb/, @recs ), 'no skip-innodb advice when enginestats is empty' );
    }

    # Case 2: MySQL 8.4 with non-empty enginestats lacking InnoDB
    {
        local %main::enginestats = ( MyISAM => 1024 );
        local %main::enginecount = ( MyISAM => 1 );
        local %main::myvar = ( have_innodb => 'YES' );
        local %main::mystat = ( Uptime => 86400 );
        local @main::generalrec = ();
        local @main::tblist = ();
        local *main::is_mariadb = sub { return 0 };
        local *main::mysql_version_ge = sub { my ($maj) = @_; return 8 >= ( $maj // 0 ) ? 1 : 0 };

        main::mysql_stats() if defined &main::mysql_stats;
        @recs = @main::generalrec;
        ok( !grep( /skip-innodb/, @recs ), 'no skip-innodb advice on MySQL 8.0+' );
    }
};

done_testing();
