#!/usr/bin/env perl
# ===========================================================================
# Test:        tests/test_issue_1060.t
# Description: Regression test for Issue #1060 (locked system accounts such as
#              mariadb.sys were reported for using an insecure plugin).
# ===========================================================================
use strict;
use warnings;
no warnings qw(once redefine);
use Test::More;
use File::Basename qw(dirname);
use File::Spec;
use Cwd qw(abs_path);

my $script =
  abs_path( File::Spec->catfile( dirname(__FILE__), '..', 'mysqltuner.pl' ) );
require $script;

my @queries;
my @badprints;

*main::select_array        = sub { push @queries, $_[0]; return ("'app'\@'localhost'\tmysql_native_password"); };
*main::badprint            = sub { push @badprints, $_[0]; };
*main::goodprint           = sub { };
*main::subheaderprint      = sub { };
*main::push_recommendation = sub { };

sub check_version {
    my ($version) = @_;
    @queries   = ();
    @badprints = ();
    $main::myvar{'version'} = $version;
    main::check_auth_plugins();
}

subtest 'MariaDB 10.4+ skips locked accounts' => sub {
    check_version('11.4.14-MariaDB');
    is( scalar @queries, 1, 'one query' );
    like( $queries[0], qr/FROM mysql\.global_priv/, 'reads mysql.global_priv' );
    like(
        $queries[0],
        qr/AND NOT JSON_CONTAINS\(Priv, 'true', '\$\.account_locked'\)/,
        'without the locked accounts'
    );
    is( scalar @badprints, 1, 'other accounts are still reported' );
};

subtest 'MySQL 5.7.6+ skips locked accounts' => sub {
    check_version('5.7.44');
    is( scalar @queries, 1, 'one query' );
    like( $queries[0], qr/FROM mysql\.user/, 'reads mysql.user' );

    # account_locked exists since MySQL 5.7.6, older servers and MariaDB
    # ignore the versioned comment
    like(
        $queries[0],
        qr{/\*!50706 AND account_locked = 'N' \*/},
        'without the locked accounts'
    );
    is( scalar @badprints, 1, 'other accounts are still reported' );
};

done_testing();
