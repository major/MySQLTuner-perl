#!/usr/bin/env perl
use strict;
use warnings;
no warnings 'once';
use Test::More;

# Load the script first to get the subroutines
{
    local @ARGV = (); 
    no warnings 'redefine';
    require './mysqltuner.pl';
}

my @mock_output;
# Mock functions
{
    no warnings 'redefine';
    *main::infoprint = sub { diag "MOCK INFO: $_[0]"; push @mock_output, "INFO: $_[0]" };
    *main::badprint = sub { diag "MOCK BAD: $_[0]"; push @mock_output, "BAD: $_[0]" };
    *main::goodprint = sub { diag "MOCK GOOD: $_[0]"; push @mock_output, "GOOD: $_[0]" };
    *main::debugprint = sub { diag "MOCK DEBUG: $_[0]"; push @mock_output, "DEBUG: $_[0]" };
    *main::subheaderprint = sub { diag "MOCK SUBHEADER: $_[0]"; push @mock_output, "SUBHEADER: $_[0]" };
    *main::prettyprint = sub { };
}

sub has_output {
    my ($pattern) = @_;
    return grep { $_ =~ /$pattern/ } @mock_output;
}

subtest 'CVE Recommendation Logic' => sub {
    # 1. Prepare Mock CVE file
    my $cve_file = "tests/test_vulnerabilities.csv";
    open(my $fh, ">", $cve_file) or die $!;
    # Format: version;major;minor;micro;CVE-ID;Status;Description
    print $fh "8.0.30;8;0;30;CVE-2023-1234;PUBLISHED;Critical vulnerability in the MySQL Server product\n";
    print $fh "8.0.32;8;0;32;CVE-2023-5678;PUBLISHED;Another vulnerability for 8.0.32\n";
    print $fh "5.7.40;5;7;40;CVE-2023-9999;PUBLISHED;Vulnerability for 5.7.40\n";
    close($fh);

    # 2. Test Case: Version 8.0.25 (User should see CVE-2023-1234 since 8.0.25 <= 8.0.30)
    @main::generalrec = ();
    @mock_output = ();
    $main::opt{'cvefile'} = $cve_file;
    $main::myvar{'version'} = "8.0.25";

    main::validate_mysql_version();
    main::cve_recommendations();

    ok(has_output(qr/BAD: CVE-2023-1234\(<= 8\.0\.30\) : Critical vulnerability/), 'CVE-2023-1234 detected for 8.0.25');
    ok(has_output(qr/BAD: CVE-2023-5678\(<= 8\.0\.32\) : Another vulnerability/), 'CVE-2023-5678 detected for 8.0.25');
    ok(!has_output(qr/CVE-2023-9999/), 'CVE-2023-9999 not detected for 8.0.25 (major mismatch)');

    # 3. Test Case: Version 8.0.31 (User should only see CVE-2023-5678 since 8.0.31 > 8.0.30)
    @main::generalrec = ();
    @mock_output = ();
    $main::myvar{'version'} = "8.0.31";

    main::validate_mysql_version();
    main::cve_recommendations();

    ok(!has_output(qr/CVE-2023-1234/), 'CVE-2023-1234 NOT detected for 8.0.31');
    ok(has_output(qr/BAD: CVE-2023-5678\(<= 8\.0\.32\) : Another vulnerability/), 'CVE-2023-5678 detected for 8.0.31');

    # 4. Test Case: Version 8.0.40 (No CVE found)
    @main::generalrec = ();
    @mock_output = ();
    $main::myvar{'version'} = "8.0.40";

    main::validate_mysql_version();
    main::cve_recommendations();
    ok(has_output(qr/GOOD: NO SECURITY CVE FOUND/), 'No CVE found for 8.0.40');

    # Cleanup
    unlink($cve_file);
};

subtest 'Validate MySQL Version LTS support' => sub {
    my @cases = (
        { version => "9.7.0", lts => 1, desc => "MySQL 9.7.0 is recognized as supported LTS" },
        { version => "9.6.0", lts => 0, desc => "MySQL 9.6.0 is recognized as EOL/unsupported" },
        { version => "9.5.0", lts => 0, desc => "MySQL 9.5.0 is recognized as EOL/unsupported" },
        { version => "8.0.35",  lts => 0, desc => "MySQL 8.0.35 is recognized as EOL/unsupported (8.0 EOL 2026-04-30)" },
        { version => "8.4.1",   lts => 1, desc => "MySQL 8.4.1 is recognized as supported LTS (8.4 matches)" },
        { version => "10.11.8", lts => 1, desc => "MariaDB 10.11.8 is recognized as supported LTS (10.11 matches)" },
        { version => "11.4.2",  lts => 1, desc => "MariaDB 11.4.2 is recognized as supported LTS (11.4 matches)" },
        { version => "11.8.1",  lts => 1, desc => "MariaDB 11.8.1 is recognized as supported LTS (11.8 matches)" },
        { version => "12.3.1",  lts => 1, desc => "MariaDB 12.3.1 is recognized as supported LTS (12.3 matches)" },
        { version => "13.0.0",  lts => 1, desc => "MariaDB 13.0.0 is recognized as supported (13.0 matches)" },
        { version => "26.10.0", lts => 1, desc => "MySQL 26.10.0 is recognized as supported (26.10 matches)" },
        { version => "26.7.0",  lts => 0, desc => "MySQL 26.7.0 is recognized as EOL/unsupported" },
        { version => "10.6.18", lts => 0, desc => "MariaDB 10.6.18 is recognized as EOL/unsupported" },
        { version => "12.2.0",  lts => 0, desc => "MariaDB 12.2.0 is recognized as EOL/unsupported" },
    );

    for my $case (@cases) {
        @main::generalrec = ();
        @mock_output = ();
        $main::myvar{'version'} = $case->{version};
        main::validate_mysql_version();

        if ($case->{lts}) {
            ok(has_output(qr/GOOD: Currently running supported MySQL\/MariaDB version \Q$case->{version}\E/), "$case->{version} is recognized as supported");
            is(scalar(@main::generalrec), 0, "No warning messages added for $case->{version}");
        } else {
            ok(has_output(qr/BAD: Your MySQL version \Q$case->{version}\E is EOL software/), "$case->{version} is recognized as EOL/unsupported");
            ok(grep { /You are using an unsupported version/ } @main::generalrec, "Warning message added for $case->{version}");
        }
    }
};

done_testing();
