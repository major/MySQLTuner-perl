#!/usr/bin/env perl
use strict;
use warnings;
use Test::More;
use File::Basename;
use File::Spec;
use File::Temp qw(tempfile);
use Cwd 'abs_path';

my $script_dir   = dirname( abs_path(__FILE__) );
my $project_root = abs_path( File::Spec->catfile( $script_dir, '..' ) );

chdir $project_root or die "Can't chdir to $project_root: $!";

my $linter_script = File::Spec->catfile( 'build', 'check_sql_linter.pl' );

sub run_linter {
    my (@args) = @_;
    my $cmd = join( ' ', $^X, qq{"$linter_script"}, @args );
    my $output = qx($cmd 2>&1);
    return ( $? >> 8, $output );
}

subtest 'SQL Static Linter Verification on Repository' => sub {
    plan tests => 4;
    ok( -f $linter_script, "build/check_sql_linter.pl exists" );

    my ( $exit_code, $output ) = run_linter();
    is( $exit_code, 0, "check_sql_linter.pl executed successfully on mysqltuner.pl" );
    unlike( $output, qr/\b(?:WARNING|ERROR)\b/i, "check_sql_linter.pl produces zero warnings/errors on mysqltuner.pl" );
    like( $output, qr/No SQL issues or formatting anomalies detected/i, "check_sql_linter.pl reports success" );
};

subtest 'Non-SQL Comments and Prose Do Not Emit False Positives' => sub {
    plan tests => 3;
    my ( $fh, $tmp ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
    print {$fh} <<'EOF';
#!/usr/bin/env perl
use strict;
use warnings;
# Comment with unbalanced SQL-like text: "SELECT count( from mysql.user"
my $msg = "Select an option from the menu (example"; # inline comment "Information_Schema.TABLES"
infoprint("Create a backup (before upgrading from Information_Schema.TABLES");
badprint("Drop unused tables (like COUNT_STAR on events_errors_summary_global_by_error");
my $ok = select_one("SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA='app'");
EOF
    close $fh;

    my ( $exit_code, $output ) = run_linter( '--file', qq{"$tmp"} );
    is( $exit_code, 0, "Comments and prose exit 0 cleanly" );
    unlike( $output, qr/\b(?:WARNING|ERROR)\b/i, "Zero warnings/errors on comments and prose" );
    like( $output, qr/\[OK\]/, "Reports OK for valid SQL + non-SQL prose" );
};

subtest 'Real SQL Violations Exit Non-Zero' => sub {
    plan tests => 8;

    # 1. Unbalanced parentheses in a complete SQL query
    {
        my ( $fh, $tmp ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
        print {$fh} qq{my \$r = select_one("SELECT COUNT(* FROM information_schema.TABLES");\n};
        close $fh;
        my ( $rc, $out ) = run_linter( '--file', qq{"$tmp"} );
        isnt( $rc, 0, "Unbalanced parentheses exits non-zero" );
        like( $out, qr/ERROR \[SQL Linter\].*Unbalanced parentheses/i, "Reports unbalanced parentheses error" );
    }

    # 1b. Standalone scalar SELECT with unbalanced parentheses via custom helper
    {
        my ( $fh, $tmp ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
        print {$fh} qq{my \$r = custom_query("SELECT (1");\n};
        close $fh;
        my ( $rc, $out ) = run_linter( '--file', qq{"$tmp"} );
        isnt( $rc, 0, "Standalone scalar SELECT with unbalanced parentheses exits non-zero" );
        like( $out, qr/ERROR \[SQL Linter\].*Unbalanced parentheses/i, "Reports unbalanced parentheses on standalone scalar SELECT" );
    }

    # 2. Forbidden COUNT_STAR on events_errors_summary_global_by_error
    {
        my ( $fh, $tmp ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
        print {$fh} qq{my \$r = select_one("SELECT SUM(COUNT_STAR) FROM performance_schema.events_errors_summary_global_by_error");\n};
        close $fh;
        my ( $rc, $out ) = run_linter( '--file', qq{"$tmp"} );
        isnt( $rc, 0, "COUNT_STAR on events_errors_summary_global_by_error exits non-zero" );
        like( $out, qr/ERROR \[SQL Linter\].*SUM_ERROR_RAISED/i, "Reports SUM_ERROR_RAISED guidance" );
    }

    # 3. Uppercase/mixed-case schema name in qualified reference
    {
        my ( $fh, $tmp ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
        print {$fh} qq{my \$r = select_one("SELECT COUNT(*) FROM Information_Schema.TABLES");\n};
        close $fh;
        my ( $rc, $out ) = run_linter( '--file', qq{"$tmp"} );
        isnt( $rc, 0, "Mixed-case schema name exits non-zero" );
        like( $out, qr/ERROR \[SQL Linter\].*must be lowercase/i, "Reports lowercase schema violation" );
    }
};

done_testing();
