#!/usr/bin/env perl
# ===========================================================================
# Test:        tests/test_issue_1047.t
# Description: Unit tests for Issue #1047 (MariaDB SQL stderr diagnostics,
#              scoped per-schema AUTO_INCREMENT audit with incomplete status,
#              NO_AUTO_CREATE_USER MariaDB gating, and capacity forecasting).
# ===========================================================================
use strict;
use warnings;
use Test::More;
use File::Basename qw(dirname);
use File::Spec;
use File::Temp qw(tempdir);
use Cwd qw(abs_path);

my $PROJECT_ROOT = abs_path( File::Spec->catdir( dirname(__FILE__), '..' ) );
my $script = File::Spec->catfile( $PROJECT_ROOT, 'mysqltuner.pl' );
my $helper = File::Spec->catfile( $PROJECT_ROOT, 'tests', 'MySQLTuner', 'TestHelper.pm' );

require $script;
require $helper;

subtest 'Subtest 1: select_array and select_one capture real client stderr diagnostics and mask secrets' => sub {
    no warnings 'redefine', 'once';
    MySQLTuner::TestHelper::reset_state();

    my $tmpdir   = tempdir( CLEANUP => 1 );
    my $mock_cli = File::Spec->catfile( $tmpdir, 'mock_mysql' );
    open my $fh, '>', $mock_cli or die "Cannot create $mock_cli: $!";
    print $fh <<'EOF';
#!/usr/bin/env perl
use strict;
use warnings;
my $q = $ARGV[-1] // '';
if ($q eq 'SELECT 2') {
    print "ok_val\n";
    exit 0;
}
print STDERR "mysql: Using a password on the command line interface can be insecure.\n";
print STDERR "ERROR 126 (HY000) at line 1: Incorrect key file for table '/tmp/#sql.MAI'; try to repair it (cmd -p'secret123')\n";
exit 1;
EOF
    close $fh;
    chmod 0755, $mock_cli;

    local $main::mysqlcmd       = $mock_cli;
    local $main::mysqllogin     = '';
    local $main::opt{'ssh-host'} = undef;
    local $main::opt{container}  = undef;
    local $main::opt{debug}      = 0;
    local $main::opt{nocolor}    = 0;

    my ( @bad_msgs, @info_msgs, @debug_msgs );
    local *main::badprint   = sub { push @bad_msgs,   $_[0] };
    local *main::infoprint  = sub { push @info_msgs,  $_[0] };
    local *main::debugprint = sub { push @debug_msgs, $_[0] };

    my @arr = main::select_array('SELECT 1');
    is_deeply( \@arr, [], 'select_array returns empty list on client failure' );
    is( $main::last_sql_rc, 256, 'select_array exposes non-zero exit status via $last_sql_rc (256)' );
    like( $main::last_sql_error, qr/ERROR 126/, 'select_array populates $last_sql_error with real SQL error' );
    unlike( $main::last_sql_error, qr/secret123/, 'select_array masks inline -p password in $last_sql_error' );
    like( $main::last_sql_error, qr/-p'\*\*\*'/, 'select_array replaces inline -p password with ***' );
    ok( scalar( grep { /Client error: ERROR 126/ } @bad_msgs ), 'select_array reports client error via badprint' );

    @bad_msgs = ();
    my $val = main::select_one('SELECT 1');
    is( $val, '', 'select_one returns empty string on client failure' );
    is( $main::last_sql_rc, 256, 'select_one exposes non-zero exit status via $last_sql_rc (256)' );
    like( $main::last_sql_error, qr/ERROR 126/, 'select_one populates $last_sql_error with real SQL error' );
    unlike( $main::last_sql_error, qr/secret123/, 'select_one masks inline -p password in $last_sql_error' );
    ok( scalar( grep { /Client error: ERROR 126/ } @bad_msgs ), 'select_one reports client error via badprint' );

    my $ok_val = main::select_one('SELECT 2');
    is( $ok_val, 'ok_val', 'Subsequent successful select_one returns expected value' );
    is( $main::last_sql_rc, 0, 'select_one resets $last_sql_rc to 0 on success' );
    is( $main::last_sql_error, undef, 'select_one resets $last_sql_error to undef on success' );

    my @fail_arr = main::select_array('SELECT 1');
    is_deeply( \@fail_arr, [], 'select_array fails before recovery check' );
    is( $main::last_sql_rc, 256, 'select_array sets non-zero $last_sql_rc before recovery check' );
    my @ok_arr = main::select_array('SELECT 2');
    is_deeply( \@ok_arr, ['ok_val'], 'Subsequent successful select_array returns expected row' );
    is( $main::last_sql_rc, 0, 'select_array resets $last_sql_rc to 0 on success' );
    is( $main::last_sql_error, undef, 'select_array resets $last_sql_error to undef on success' );

    # Mask single-quoted with '\'' escapes, double-quoted, and unquoted -p passwords (including --debug)
    my $sq_err = main::extract_client_error("ERROR 1045 (28000): Access denied (cmd -p'foo'\\''bar' --host=db)");
    unlike( $sq_err, qr/foo|bar/, 'extract_client_error masks single-quoted password with escaped quote' );
    like( $sq_err, qr/-p'\*\*\*'/, 'extract_client_error preserves masked single-quoted token' );

    my $dq_err = main::extract_client_error('ERROR 1045 (28000): Access denied (cmd -p"my\"secret99" --host=db)');
    unlike( $dq_err, qr/secret99/, 'extract_client_error masks double-quoted password' );
    like( $dq_err, qr/-p"\*\*\*"/, 'extract_client_error replaces double-quoted password with ***' );

    my $uq_err = main::extract_client_error('ERROR 1045 (28000): Access denied (cmd -pplainsecret88 --host=db)');
    unlike( $uq_err, qr/plainsecret88/, 'extract_client_error masks unquoted -p password' );
    like( $uq_err, qr/-p\*\*\*/, 'extract_client_error replaces unquoted -p password with ***' );

    {
        local $main::opt{debug} = 1;
        @debug_msgs = ();
        main::select_array('SELECT 1');
        ok( scalar( grep { /ERROR 126/ } @debug_msgs ), 'debugprint receives client stderr when debug=1' );
        ok( !scalar( grep { /secret123/ } @debug_msgs ), 'debugprint masks inline -p password when debug=1' );
    }
};

subtest 'Subtest 2: Scoped per-schema BASE TABLE AUTO_INCREMENT checks and incomplete/truncated reporting' => sub {
    no warnings 'redefine', 'once';
    local $main::opt{nocolor} = 0;

    my @noop = ();
    local *main::goodprint       = sub { };
    local *main::infoprint       = sub { };
    local *main::subheaderprint  = sub { };
    local *main::debugprint      = sub { };
    local *main::prettyprint     = sub { };
    local *main::execute_system_command = sub { return '' };
    local *main::dump_into_file  = sub { };

    # Case A: Clean per-schema scoping with BASE TABLE and LIMIT 10001
    {
        MySQLTuner::TestHelper::reset_state();
        $main::myvar{'version'} = '10.11.8-MariaDB';
        @main::generalrec = ();
        my @bad_msgs;
        local *main::badprint = sub { push @bad_msgs, $_[0] };
        local *main::select_one = sub {
            my $q = shift;
            return '18446744073709551615' if $q =~ /SELECT ~0/;
            return '0';
        };
        my @ai_queries;
        local *main::select_array = sub {
            my $q = shift;
            if ( $q =~ /^SHOW DATABASES/i ) {
                return ( 'information_schema', 'performance_schema', 'mysql', 'sys', 'app_db' );
            }
            if ( $q =~ /information_schema\.ENGINES/i ) {
                return ("InnoDB\tYES");
            }
            if ( $q =~ /information_schema\.TABLES.*information_schema\.COLUMNS/i ) {
                push @ai_queries, $q;
                return ("app_db\tusers\t10\t5\tint\tint(11)") if $q =~ /TABLE_SCHEMA\s*=\s*'app_db'/i;
                return ("app_db\tusers\tid\tint\t5\tint(11)") if $q =~ /c\.COLUMN_NAME/i;
            }
            return ();
        };

        main::check_storage_engines();
        is( $main::result{'AutoIncrementCheck'}{'Status'}, 'complete', 'check_storage_engines marks complete status on success' );

        main::check_workload_traffic();
        is( $main::result{'Workload'}{'AutoIncrementAudit'}, 'complete', 'check_workload_traffic marks complete status on success' );

        is( scalar(@ai_queries), 2, 'Exactly two user-schema AUTO_INCREMENT queries executed (engine + workload)' );
        for my $idx ( 0 .. 1 ) {
            like( $ai_queries[$idx], qr/TABLE_SCHEMA\s*=\s*'app_db'/i, "Query $idx scoped specifically to user schema app_db" );
            like( $ai_queries[$idx], qr/TABLE_TYPE\s*=\s*'BASE TABLE'/i, "Query $idx restricts TABLE_TYPE to BASE TABLE" );
            like( $ai_queries[$idx], qr/LIMIT\s+10001\b/i, "Query $idx includes bounded LIMIT 10001" );
            unlike( $ai_queries[$idx], qr/NOT IN \('information_schema'/i, "Query $idx avoids unscoped global TABLE_SCHEMA NOT IN scan" );
        }
    }

    # Case B: Failed schema metadata query marks check incomplete and warns loudly
    {
        MySQLTuner::TestHelper::reset_state();
        $main::myvar{'version'} = '10.11.8-MariaDB';
        @main::generalrec = ();
        my @bad_msgs;
        local *main::badprint = sub { push @bad_msgs, $_[0] };
        local *main::select_one = sub { return '0' };
        local *main::select_array = sub {
            my $q = shift;
            return ('app_db') if $q =~ /^SHOW DATABASES/i;
            return ("InnoDB\tYES") if $q =~ /information_schema\.ENGINES/i;
            if ( $q =~ /information_schema\.TABLES/i ) {
                $main::last_sql_rc = 256;
                return ();
            }
            return ();
        };

        main::check_storage_engines();
        is( $main::result{'AutoIncrementCheck'}{'Status'}, 'incomplete', 'check_storage_engines sets Status=incomplete when query fails' );
        ok( scalar( grep { /AUTO_INCREMENT capacity check is incomplete/ } @bad_msgs ), 'check_storage_engines emits badprint on incomplete check' );
        ok( scalar( grep { /Re-run AUTO_INCREMENT capacity audit/ } @main::generalrec ), 'check_storage_engines adds recommendation on incomplete check' );

        @bad_msgs = ();
        main::check_workload_traffic();
        is( $main::result{'Workload'}{'AutoIncrementAudit'}, 'incomplete', 'check_workload_traffic sets AutoIncrementAudit=incomplete when query fails' );
        ok( scalar( grep { /Workload AUTO_INCREMENT exhaustion audit is incomplete/ } @bad_msgs ), 'check_workload_traffic emits badprint on incomplete check' );
    }

    # Case C: Row limit (> 10000) truncation explicitly marks check truncated and incomplete
    {
        MySQLTuner::TestHelper::reset_state();
        $main::myvar{'version'} = '10.11.8-MariaDB';
        @main::generalrec = ();
        my @bad_msgs;
        local *main::badprint = sub { push @bad_msgs, $_[0] };
        local *main::select_one = sub { return '0' };
        local *main::select_array = sub {
            my $q = shift;
            return ('big_db') if $q =~ /^SHOW DATABASES/i;
            return ("InnoDB\tYES") if $q =~ /information_schema\.ENGINES/i;
            if ( $q =~ /information_schema\.TABLES.*information_schema\.COLUMNS/i ) {
                if ( $q =~ /c\.COLUMN_NAME/i ) {
                    return map { "big_db\tt_$_\tid\tint\t1\tint(11)" } ( 1 .. 10001 );
                }
                return map { "big_db\tt_$_\t10\t5\tint\tint(11)" } ( 1 .. 10001 );
            }
            return ();
        };

        main::check_storage_engines();
        is( $main::result{'AutoIncrementCheck'}{'Truncated'}, 1, 'check_storage_engines flags Truncated=1 at 10001 rows' );
        is( $main::result{'AutoIncrementCheck'}{'Status'}, 'incomplete', 'check_storage_engines flags Status=incomplete on truncation' );

        main::check_workload_traffic();
        is( $main::result{'Workload'}{'AutoIncrementTruncated'}, 1, 'check_workload_traffic flags AutoIncrementTruncated=1 at 10001 rows' );
        is( $main::result{'Workload'}{'AutoIncrementAudit'}, 'incomplete', 'check_workload_traffic flags AutoIncrementAudit=incomplete on truncation' );
    }

    # Case D: Failed SHOW DATABASES in check_storage_engines propagates incomplete status to check_workload_traffic
    {
        MySQLTuner::TestHelper::reset_state();
        $main::myvar{'version'} = '10.11.8-MariaDB';
        @main::generalrec = ();
        my @bad_msgs;
        local *main::badprint = sub { push @bad_msgs, $_[0] };
        local *main::select_one = sub { return '0' };
        local *main::select_array = sub {
            my $q = shift;
            if ( $q =~ /^SHOW DATABASES/i ) {
                $main::last_sql_rc = 256;
                return ();
            }
            return ("InnoDB\tYES") if $q =~ /information_schema\.ENGINES/i;
            return ();
        };

        main::check_storage_engines();
        is( $main::result{'Databases'}{'ListFailed'}, 1, 'check_storage_engines marks ListFailed=1 when SHOW DATABASES fails' );
        is( $main::result{'AutoIncrementCheck'}{'Status'}, 'incomplete', 'check_storage_engines sets Status=incomplete when SHOW DATABASES fails' );

        @bad_msgs = ();
        main::check_workload_traffic();
        is( $main::result{'Workload'}{'AutoIncrementAudit'}, 'incomplete', 'check_workload_traffic inherits SHOW DATABASES failure as incomplete' );
        ok( scalar( grep { /Workload AUTO_INCREMENT exhaustion audit is incomplete/ } @bad_msgs ), 'check_workload_traffic warns on inherited SHOW DATABASES failure' );
    }
};

subtest 'Subtest 3: check_migration_advisor gates NO_AUTO_CREATE_USER on !is_mariadb()' => sub {
    no warnings 'redefine', 'once';
    local *main::goodprint      = sub { };
    local *main::infoprint      = sub { };
    local *main::subheaderprint = sub { };
    local *main::debugprint     = sub { };

    # MariaDB 10.11 with NO_AUTO_CREATE_USER enabled by default -> must NOT trigger risk
    MySQLTuner::TestHelper::reset_state();
    %main::myvar = (
        'version'         => '10.11.8-MariaDB',
        'version_comment' => 'MariaDB Server',
        'sql_mode'        => 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION',
    );
    @main::generalrec = ();
    my @mariadb_bad;
    local *main::badprint = sub { push @mariadb_bad, $_[0] };
    main::check_migration_advisor();
    ok( !scalar( grep { /NO_AUTO_CREATE_USER/ } @main::generalrec ), 'MariaDB 10.11 with NO_AUTO_CREATE_USER does not push recommendation' );
    ok( !scalar( grep { /NO_AUTO_CREATE_USER/ } @mariadb_bad ), 'MariaDB 10.11 with NO_AUTO_CREATE_USER does not emit badprint warning' );

    # MariaDB with suffix stripped (version => '10.11.8') -> is_mariadb() still detects MariaDB
    MySQLTuner::TestHelper::reset_state();
    %main::myvar = (
        'version'  => '10.11.8',
        'sql_mode' => 'NO_AUTO_CREATE_USER',
    );
    @main::generalrec = ();
    @mariadb_bad      = ();
    main::check_migration_advisor();
    ok( !scalar( grep { /NO_AUTO_CREATE_USER/ } @main::generalrec ), 'MariaDB with stripped suffix skips NO_AUTO_CREATE_USER risk' );

    # MySQL 8.0 -> MUST still report NO_AUTO_CREATE_USER migration risk
    MySQLTuner::TestHelper::reset_state();
    %main::myvar = (
        'version'         => '8.0.36',
        'version_comment' => 'MySQL Community Server - GPL',
        'sql_mode'        => 'NO_AUTO_CREATE_USER',
    );
    @main::generalrec = ();
    my @mysql_bad;
    local *main::badprint = sub { push @mysql_bad, $_[0] };
    main::check_migration_advisor();
    ok( scalar( grep { /NO_AUTO_CREATE_USER/ } @main::generalrec ), 'MySQL 8.0 with NO_AUTO_CREATE_USER still pushes migration recommendation' );
};

subtest 'Subtest 4: predictive_capacity_analysis distinguishes < 24h uptime from missing/zero DB size' => sub {
    no warnings 'redefine', 'once';
    local *main::goodprint      = sub { };
    local *main::badprint       = sub { };
    local *main::subheaderprint = sub { };
    local *main::debugprint     = sub { };

    # Case 1: Uptime <= 86400s -> insufficient uptime message
    MySQLTuner::TestHelper::reset_state();
    $main::mystat{'Uptime'}                                  = 3600;
    $main::result{'Databases'}{'All databases'}{'Total Size'} = 104857600;
    my @info_1;
    local *main::infoprint = sub { push @info_1, $_[0] };
    main::predictive_capacity_analysis();
    ok( scalar( grep { /Insufficient uptime \(< 24h\)/ } @info_1 ), 'Reports insufficient uptime when Uptime <= 86400' );

    # Case 2: Uptime > 86400s (7 days) and Total Size == 0 -> missing/zero size message (NOT < 24h uptime)
    MySQLTuner::TestHelper::reset_state();
    $main::mystat{'Uptime'}                                  = 604800;
    $main::result{'Databases'}{'All databases'}{'Total Size'} = 0;
    my @info_2;
    local *main::infoprint = sub { push @info_2, $_[0] };
    main::predictive_capacity_analysis();
    ok( scalar( grep { /Database size telemetry unavailable or zero/ } @info_2 ), 'Reports missing/zero database size when Total Size <= 0' );
    ok( !scalar( grep { /Insufficient uptime/ } @info_2 ), 'Does not falsely claim < 24h uptime when Uptime is 7 days' );
    is( $main::result{'Capacity'}{'Disk'}{'DailyGrowth'}, undef, 'Does not populate DailyGrowth when Total Size is 0' );

    # Case 3: Uptime > 86400s (2 days) and Total Size > 0 -> calculates daily growth
    MySQLTuner::TestHelper::reset_state();
    $main::mystat{'Uptime'}                                  = 172800;
    $main::result{'Databases'}{'All databases'}{'Total Size'} = 209715200;
    my @info_3;
    local *main::infoprint = sub { push @info_3, $_[0] };
    main::predictive_capacity_analysis();
    ok( scalar( grep { /Estimated data growth:/ } @info_3 ), 'Prints estimated daily growth when uptime > 24h and size > 0' );
    is( $main::result{'Capacity'}{'Disk'}{'DailyGrowth'}, 104857600, 'DailyGrowth equals 100 MiB/day' );

    # Case 4: Non-numeric Total Size ('NULL' from empty --dbstat) emits zero warnings
    MySQLTuner::TestHelper::reset_state();
    %main::result                                           = ();
    $main::mystat{'Uptime'}                                  = 604800;
    $main::result{'Databases'}{'All databases'}{'Total Size'} = 'NULL';
    my @info_4;
    my @warns_4;
    local *main::infoprint = sub { push @info_4, $_[0] };
    local $SIG{__WARN__}   = sub { push @warns_4, $_[0] };
    main::predictive_capacity_analysis();
    is_deeply( \@warns_4, [], 'predictive_capacity_analysis emits zero Perl warnings on NULL Total Size' );
    ok( scalar( grep { /Database size telemetry unavailable or zero/ } @info_4 ), 'Reports unavailable/zero size for NULL Total Size' );
    is( $main::result{'Capacity'}{'Disk'}{'DailyGrowth'}, undef, 'Does not populate DailyGrowth when Total Size is NULL' );
};

done_testing();
