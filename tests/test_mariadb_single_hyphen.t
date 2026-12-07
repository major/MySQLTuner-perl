#!/usr/bin/env perl
# ===========================================================================
# Test:        tests/test_mariadb_single_hyphen.t
# Description: Regression tests verifying that single-hyphen MariaDB version
#              strings (e.g. 10.4.34-MariaDB, 11.4.4-MariaDB) preserve
#              MariaDB identity across calculations() and all downstream
#              is_mariadb() checks (check_auth_plugins, security_recommendations,
#              mysql_stats, check_migration_advisor, ssl_tls_recommendations).
# ===========================================================================
use strict;
use warnings;
use Test::More;
use File::Basename qw(dirname);
use File::Spec;
use File::Temp qw(tempfile);
use Cwd qw(abs_path);

my $PROJECT_ROOT = abs_path( File::Spec->catdir( dirname(__FILE__), '..' ) );
my $script = File::Spec->catfile( $PROJECT_ROOT, 'mysqltuner.pl' );
my $helper = File::Spec->catfile( $PROJECT_ROOT, 'tests', 'MySQLTuner', 'TestHelper.pm' );

require $script;
require $helper;

sub _setup_base_metrics {
    my ( $version, $comment ) = @_;
    $comment = 'Source distribution' unless defined $comment;

    {
        no warnings 'once';
        $main::physical_memory = 16 * 1024 * 1024 * 1024;
        $main::swap_memory     = 2 * 1024 * 1024 * 1024;
        %main::myvar = (
            'version'                    => $version,
            'version_comment'            => $comment,
            'read_buffer_size'           => 131072,
            'read_rnd_buffer_size'       => 262144,
            'sort_buffer_size'           => 2097152,
            'thread_stack'               => 299008,
            'join_buffer_size'           => 262144,
            'binlog_cache_size'          => 32768,
            'tmp_table_size'             => 16777216,
            'max_heap_table_size'        => 16777216,
            'max_connections'            => 100,
            'key_buffer_size'            => 134217728,
            'innodb_buffer_pool_size'    => 134217728,
            'innodb_log_buffer_size'     => 16777216,
            'query_cache_size'           => 67108864,
            'query_cache_type'           => 'ON',
            'aria_pagecache_buffer_size' => 134217728,
            'long_query_time'            => 10,
            'log_bin'                    => 'OFF',
            'have_innodb'                => 'YES',
            'open_files_limit'           => 65535,
            'thread_cache_size'          => 8,
            'concurrent_insert'          => 'AUTO',
            'skip_name_resolve'          => 'ON',
            'performance_schema'         => 'OFF',
            'table_open_cache'           => 64,
            'table_open_cache_instances' => 1,
        );
        %main::mystat = (
        'Questions'                => 5000,
        'Max_used_connections'     => 10,
        'Uptime'                   => 100000,
        'Qcache_free_memory'       => 33554432,
        'Qcache_hits'              => 500,
        'Com_select'               => 1000,
        'Qcache_lowmem_prunes'     => 0,
        'Connections'              => 200,
        'Aborted_connects'         => 0,
        'Key_read_requests'        => 100,
        'Key_reads'                => 1,
        'Key_write_requests'       => 10,
        'Key_writes'               => 0,
        'Slow_queries'             => 0,
        'Key_blocks_unused'        => 1000,
        'Table_locks_immediate'    => 100,
        'Table_locks_waited'       => 0,
        'Created_tmp_tables'       => 10,
        'Created_tmp_disk_tables'  => 0,
        'Opened_tables'            => 5000,
        'Open_tables'              => 64,
        'Table_open_cache_hits'    => 10,
        'Table_open_cache_misses'  => 990,
        'Threads_cached'           => 5,
        'Bytes_sent'               => 10000,
        'Bytes_received'           => 5000,
        'Threads_created'          => 2,
        );
    }
}

subtest 'Subtest 1: calculations() preserves MariaDB identity on single-hyphen versions' => sub {
    no warnings 'redefine', 'once';
    local *main::infoprint      = sub { };
    local *main::badprint       = sub { };
    local *main::goodprint      = sub { };
    local *main::debugprint     = sub { };
    local *main::subheaderprint = sub { };
    local *main::select_one     = sub { return 0 };
    local *main::get_pf_memory  = sub { return 0 };
    local *main::get_gcache_memory = sub { return 0 };
    local *main::is_remote      = sub () { return 0 };
    local *main::mysql_cloud_discovery = sub { return 'none' };

    for my $ver ( '10.4.34-MariaDB', '11.4.4-MariaDB' ) {
        MySQLTuner::TestHelper::reset_state();
        _setup_base_metrics($ver);

        main::calculations();
        is( main::is_mariadb(), 1, "$ver retains is_mariadb() == 1 after calculations()" );
        is( $main::real_vars{'version'} // '', $ver, "$ver raw version preserved in %real_vars" );
    }

    # Switching from MySQL 8.0.36 to single-hyphen 5.5.68-MariaDB without resetting %real_vars
    MySQLTuner::TestHelper::reset_state();
    _setup_base_metrics( '8.0.36', 'MySQL Community Server - GPL' );
    main::calculations();
    is( main::is_mariadb(), 0, '8.0.36 MySQL returns is_mariadb() == 0' );

    _setup_base_metrics( '5.5.68-MariaDB', 'Source distribution' );
    main::calculations();
    is( main::is_mariadb(), 1, '5.5.68-MariaDB preserves is_mariadb() == 1 even after prior MySQL 8.0.36 run' );
    is( $main::real_vars{'version'} // '', '5.5.68-MariaDB', '%real_vars updated to 5.5.68-MariaDB' );

    # Switching on same numeric base (5.5.68-MariaDB <-> 5.5.68-log) without clearing %real_vars
    _setup_base_metrics( '5.5.68-log', 'Source distribution' );
    main::calculations();
    is( main::is_mariadb(), 0, '5.5.68-log returns is_mariadb() == 0 after 5.5.68-MariaDB on same base' );
    is( $main::real_vars{'version'} // '', '5.5.68-log', '%real_vars updated to 5.5.68-log on same numeric base' );

    _setup_base_metrics( '5.5.68-MariaDB', 'Source distribution' );
    main::calculations();
    is( main::is_mariadb(), 1, '5.5.68-MariaDB returns is_mariadb() == 1 after 5.5.68-log on same base' );
    is( $main::real_vars{'version'} // '', '5.5.68-MariaDB', '%real_vars restored to 5.5.68-MariaDB on same numeric base' );

    # Repeated calculations() on multi-hyphen string preserves full raw metadata
    %main::real_vars = ();
    _setup_base_metrics( '10.11.8-MariaDB-ubu2204', 'Ubuntu 22.04' );
    main::calculations();
    main::calculations();
    is( $main::real_vars{'version'} // '', '10.11.8-MariaDB-ubu2204', 'Repeated calculations() preserves full multi-hyphen raw version' );
};

subtest 'Subtest 2: check_auth_plugins treats post-calculations single-hyphen MariaDB as MariaDB (not MySQL 9.0+)' => sub {
    no warnings 'redefine', 'once';
    local *main::infoprint      = sub { };
    local *main::goodprint      = sub { };
    local *main::debugprint     = sub { };
    local *main::subheaderprint = sub { };
    local *main::select_one     = sub { return 0 };
    local *main::get_pf_memory  = sub { return 0 };
    local *main::get_gcache_memory = sub { return 0 };
    local *main::is_remote      = sub () { return 0 };
    local *main::mysql_cloud_discovery = sub { return 'none' };

    for my $ver ( '10.4.34-MariaDB', '11.4.4-MariaDB' ) {
        MySQLTuner::TestHelper::reset_state();
        _setup_base_metrics($ver);
        main::calculations();

        my @queries;
        my @bad_msgs;
        local *main::badprint = sub { push @bad_msgs, $_[0] };
        local *main::select_array = sub {
            push @queries, $_[0];
            return ("'app'\@'localhost'\tmysql_native_password");
        };

        main::check_auth_plugins();

        ok( scalar( grep { /mysql\.global_priv/i } @queries ) > 0, "$ver queries mysql.global_priv" );
        ok( !scalar( grep { /FROM mysql\.user/i } @queries ), "$ver does not fall back to mysql.user" );
        ok( !scalar( grep { /REMOVED\/INSECURE/ } @bad_msgs ), "$ver does not falsely report MySQL 9.0+ REMOVED plugin" );
        ok( scalar( grep { /SHA-1 based insecure plugin/ } @bad_msgs ) > 0, "$ver reports MariaDB SHA-1 insecure plugin message" );
        ok( scalar( grep { /ed25519.*parsec.*unix_socket/ } @main::secrec ) > 0, "$ver pushes per-user MariaDB recommendation to \@secrec" );
        ok( scalar( grep { /ed25519.*parsec.*unix_socket/ } @main::generalrec ) > 0, "$ver recommends MariaDB auth plugins" );
        ok( !scalar( grep { /caching_sha2_password/ } @main::generalrec ), "$ver does not recommend MySQL caching_sha2_password" );
    }
};

subtest 'Subtest 3: security_recommendations uses MariaDB global_priv and FLUSH HOSTS post-calculations' => sub {
    no warnings 'redefine', 'once';
    local *main::infoprint      = sub { };
    local *main::goodprint      = sub { };
    local *main::badprint       = sub { };
    local *main::debugprint     = sub { };
    local *main::subheaderprint = sub { };
    local *main::get_pf_memory  = sub { return 0 };
    local *main::get_gcache_memory = sub { return 0 };
    local *main::is_remote      = sub () { return 0 };
    local *main::mysql_cloud_discovery = sub { return 'none' };

    my ( $pw_fh, $pw_file ) = tempfile( UNLINK => 1 );
    for my $i ( 1 .. 105 ) {
        print $pw_fh "pw$i\n";
    }
    close $pw_fh;

    for my $ver ( '10.4.34-MariaDB', '11.4.4-MariaDB' ) {
        MySQLTuner::TestHelper::reset_state();
        _setup_base_metrics($ver);
        $main::myvar{'performance_schema'} = 'ON';

        {
            local *main::select_one = sub { return 0 };
            main::calculations();
        }

        my @arr_queries;
        my @one_queries;
        local *main::select_one = sub {
            push @one_queries, $_[0];
            return 0;
        };
        local *main::select_array = sub {
            push @arr_queries, $_[0];
            if ( $_[0] =~ /information_schema\.columns/i ) {
                return ('authentication_string');
            }
            if ( $_[0] =~ /mysql\.global_priv/i ) {
                return ("root\tlocalhost\tunix_socket\t");
            }
            return ();
        };
        local *main::execute_system_command = sub { return '' };
        local $main::basic_password_files   = $pw_file;
        local %main::opt = (
            'skippassword'        => 0,
            'user'                => 'root',
            'max-password-checks' => 105,
        );
        local $main::mysqlcmd   = 'mysql';
        local $main::mysqllogin = '';

        main::security_recommendations();

        ok( scalar( grep { /mysql\.global_priv/i } @arr_queries ) > 0, "$ver security_recommendations queries mysql.global_priv" );
        ok( !scalar( grep { /FROM mysql\.user WHERE user != ''/i } @arr_queries ), "$ver security_recommendations does not query mysql.user for plugin list" );
        ok( !scalar( grep { /performance_schema\.host_cache/i } @one_queries ), "$ver does not truncate MySQL host_cache" );
        ok( scalar( grep { /FLUSH HOSTS/i } @one_queries ) > 0, "$ver runs FLUSH HOSTS on MariaDB" );
    }
};

subtest 'Subtest 4: mysql_stats handles table_open_cache_instances and query cache as MariaDB post-calculations' => sub {
    no warnings 'redefine', 'once';
    local *main::goodprint      = sub { };
    local *main::badprint       = sub { };
    local *main::debugprint     = sub { };
    local *main::subheaderprint = sub { };
    local *main::get_pf_memory  = sub { return 0 };
    local *main::get_gcache_memory = sub { return 0 };
    local *main::is_remote      = sub () { return 0 };
    local *main::mysql_cloud_discovery = sub { return 'none' };
    local *main::pretty_uptime  = sub { return '1 day' };
    local *main::get_other_process_memory = sub { return 0 };
    local *main::logical_cpu_cores = sub { return 8 };
    local *main::select_array   = sub { return () };
    local *main::select_one     = sub { return 0 };

    for my $ver ( '10.4.34-MariaDB', '11.4.4-MariaDB' ) {
        MySQLTuner::TestHelper::reset_state();
        _setup_base_metrics($ver);
        main::calculations();

        my @info_msgs;
        local *main::infoprint = sub { push @info_msgs, $_[0] };
        @main::adjvars    = ();
        @main::generalrec = ();

        main::mysql_stats();

        ok(
            !scalar( grep { /table_open_cache_instances/ } @main::adjvars ),
            "$ver does not push MySQL table_open_cache_instances adjustment"
        );
        ok(
            scalar( grep { /MariaDB 10\.2\.2\+ autosizes table_open_cache_instances/ } @info_msgs ) > 0,
            "$ver reports MariaDB table_open_cache_instances autosizing"
        );
        ok(
            !scalar( grep { /Query cache has been removed since MySQL 8\.0/ } @info_msgs ),
            "$ver does not claim query cache was removed in MySQL 8.0"
        );
        is( $main::mycalc{'query_cache_efficiency'}, '50.0', "$ver uses MariaDB Com_select query cache denominator" );
    }
};

subtest 'Subtest 5: check_migration_advisor and ssl_tls_recommendations treat single-hyphen MariaDB properly' => sub {
    no warnings 'redefine', 'once';
    local *main::infoprint      = sub { };
    local *main::badprint       = sub { };
    local *main::debugprint     = sub { };
    local *main::subheaderprint = sub { };
    local *main::get_pf_memory  = sub { return 0 };
    local *main::get_gcache_memory = sub { return 0 };
    local *main::is_remote      = sub () { return 0 };
    local *main::mysql_cloud_discovery = sub { return 'none' };
    local *main::select_one     = sub { return '' };
    local *main::select_array   = sub { return () };

    for my $ver ( '10.4.34-MariaDB', '11.4.4-MariaDB' ) {
        MySQLTuner::TestHelper::reset_state();
        _setup_base_metrics($ver);
        $main::myvar{'sql_mode'}                      = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER';
        $main::myvar{'default_authentication_plugin'} = 'mysql_native_password';
        $main::myvar{'max_tmp_tables'}                = 32;
        main::calculations();

        @main::generalrec = ();
        main::check_migration_advisor();

        ok(
            !scalar( grep { /NO_AUTO_CREATE_USER/ } @main::generalrec ),
            "$ver skips MySQL NO_AUTO_CREATE_USER migration risk"
        );
        ok(
            !scalar( grep { /default_authentication_plugin/ } @main::generalrec ),
            "$ver skips MySQL default_authentication_plugin migration risk"
        );
        ok(
            scalar( grep { /max_tmp_tables/ } @main::generalrec ) > 0,
            "$ver reports MariaDB max_tmp_tables migration risk"
        );
    }

    # Verify MariaDB 11.4.4-MariaDB zero-config TLS is recognized post-calculations
    MySQLTuner::TestHelper::reset_state();
    _setup_base_metrics('11.4.4-MariaDB');
    $main::myvar{'have_ssl'}    = 'YES';
    $main::myvar{'tls_version'} = 'TLSv1.2,TLSv1.3';
    main::calculations();

    my @good_msgs;
    local *main::goodprint = sub { push @good_msgs, $_[0] };
    @main::generalrec = ();
    @main::secrec     = ();
    main::ssl_tls_recommendations();
    ok(
        scalar( grep { /MariaDB zero-configuration TLS active/ } @good_msgs ) > 0,
        '11.4.4-MariaDB recognizes zero-config TLS after calculations()'
    );
};

done_testing();
