#!/usr/bin/env perl
# ===========================================================================
# Test:        tests/unit_docker_publish_workflow.t
# Description: Validates Docker Publish workflow upstream repository guard,
#              Docker Hub secret guard, SHA-pinned actions, OCI labels, and
#              bounded Docker Hub README/overview sync.
# ===========================================================================
use strict;
use warnings;
use Test::More;
use File::Spec;
use File::Temp qw(tempfile tempdir);
use Cwd qw(getcwd);
use FindBin;

my $PROJECT_ROOT = File::Spec->catdir( $FindBin::Bin, '..' );
my $WF_PATH      = File::Spec->catfile( $PROJECT_ROOT, '.github', 'workflows', 'docker_publish.yml' );
my $DF_PATH      = File::Spec->catfile( $PROJECT_ROOT, 'Dockerfile' );

open my $wfh, '<', $WF_PATH or die "Cannot open $WF_PATH: $!\n";
my $wf = do { local $/; <$wfh> };
close $wfh;

open my $dfh, '<', $DF_PATH or die "Cannot open $DF_PATH: $!\n";
my $df = do { local $/; <$dfh> };
close $dfh;

subtest 'YAML Syntax and Upstream Repository Guard' => sub {
    my $py_rc = system("python3 -c 'import yaml' >/dev/null 2>&1");
    SKIP: {
        skip 'python3 PyYAML module unavailable', 1 if $py_rc != 0;
        my $val_rc = system(
            'python3', '-c',
            "import yaml; wf=yaml.safe_load(open('$WF_PATH')); assert wf['jobs']['build-and-push']['if'] == \"github.repository == 'jmrenouard/MySQLTuner-perl'\""
        );
        is( $val_rc >> 8, 0, 'YAML parses cleanly and build-and-push guards on jmrenouard/MySQLTuner-perl' );
    }

    like(
        $wf,
        qr/if:\s*github\.repository\s*==\s*'jmrenouard\/MySQLTuner-perl'/,
        'docker_publish.yml enforces upstream jmrenouard/MySQLTuner-perl repository guard'
    );
};

subtest 'Docker Hub Secret Guard and Gated Login/Push' => sub {
    like( $wf, qr/id:\s*check_secrets/, 'Defines check_secrets guard step' );
    like( $wf, qr/has_secrets=true/, 'Outputs has_secrets=true when credentials present' );
    like( $wf, qr/has_secrets=false/, 'Outputs has_secrets=false when credentials missing' );
    like(
        $wf,
        qr/Log in to Docker Hub\s*\n\s+if:\s*steps\.check_secrets\.outputs\.has_secrets\s*==\s*'true'/,
        'Gates docker/login-action behind has_secrets == true'
    );
    like(
        $wf,
        qr/push:\s*\$\{\{\s*steps\.check_secrets\.outputs\.has_secrets\s*==\s*'true'\s*\}\}/,
        'Gates docker/build-push-action push behind has_secrets == true'
    );
};

subtest 'SHA-Pinned Actions and Script Injection Safety' => sub {
    my @uses = ( $wf =~ /^\s*(?:-\s*)?uses:\s*(\S+)/mg );
    cmp_ok( scalar(@uses), '>=', 5, 'Found at least 5 action steps in docker_publish.yml' );
    my $unpinned = 0;
    for my $ref (@uses) {
        $unpinned++ unless $ref =~ /\@[0-9a-f]{40}$/;
    }
    is( $unpinned, 0, 'All GitHub Actions in docker_publish.yml are pinned to 40-hex commit SHAs' );
};

subtest 'OCI Labels in Dockerfile and Workflow' => sub {
    for my $key (qw(title description url source licenses)) {
        like( $df, qr/org\.opencontainers\.image\.\Q$key\E=/, "Dockerfile defines org.opencontainers.image.$key" );
    }
    for my $key (qw(title description version revision created url source licenses)) {
        like( $wf, qr/org\.opencontainers\.image\.\Q$key\E=/, "docker_publish.yml emits org.opencontainers.image.$key" );
    }
    like( $wf, qr/labels:\s*\$\{\{\s*steps\.resolve_tags\.outputs\.labels\s*\}\}/, 'Passes OCI labels to build-push-action' );
};

subtest 'Docker Hub Overview Sync for jmrenouard/mysqltuner' => sub {
    like( $wf, qr/Prepare Docker Hub overview/, 'Defines bounded Docker Hub overview preparation step' );
    like( $wf, qr/limit\s*=\s*24000/, 'Caps Docker Hub overview below 25000-byte API limit' );
    like( $wf, qr/peter-evans\/dockerhub-description\@[0-9a-f]{40}/, 'Uses SHA-pinned dockerhub-description action' );
    like( $wf, qr/repository:\s*jmrenouard\/mysqltuner/, 'Targets jmrenouard/mysqltuner Docker Hub repository' );
    like(
        $wf,
        qr/Sync Docker Hub README\/overview\s*\n\s+if:\s*steps\.check_secrets\.outputs\.has_secrets\s*==\s*'true'/,
        'Gates Docker Hub README sync on check_secrets'
    );

    if ( $wf =~ /Prepare Docker Hub overview.*?python3 - << 'PY'\n(.*?)\n\s+PY\b/s ) {
        my $py_block = $1;
        $py_block =~ s/^ {10}//mg;

        my ( $py_fh, $py_file ) = tempfile( SUFFIX => '.py', CLEANUP => 1 );
        print $py_fh $py_block;
        close $py_fh;

        my $runner_temp = tempdir( CLEANUP => 1 );
        my $orig_cwd    = getcwd();
        chdir($PROJECT_ROOT) or die "Cannot chdir to $PROJECT_ROOT: $!";
        my $py_exit;
        {
            local $ENV{RUNNER_TEMP} = $runner_temp;
            $py_exit = system( 'python3', $py_file ) >> 8;
        }
        chdir($orig_cwd) or die "Cannot restore cwd $orig_cwd: $!";

        is( $py_exit, 0, 'Embedded Prepare Docker Hub overview Python block exits 0 against README.md' );

        my $out_file = File::Spec->catfile( $runner_temp, 'dockerhub_overview.md' );
        ok( -f $out_file && -s $out_file > 0, 'Writes non-empty dockerhub_overview.md' );

        open my $ofh, '<:raw', $out_file or die "Cannot open $out_file: $!";
        my $overview_bytes = do { local $/; <$ofh> };
        close $ofh;
        cmp_ok( length($overview_bytes), '<=', 24000, 'Generated dockerhub_overview.md is <= 24000 UTF-8 bytes' );
    }
    else {
        fail('Could not extract Prepare Docker Hub overview Python snippet from docker_publish.yml');
    }
};

done_testing();
