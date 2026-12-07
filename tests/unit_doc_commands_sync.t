#!/usr/bin/env perl
# ===========================================================================
# Test:        tests/unit_doc_commands_sync.t
# Description: Verifies that every `make <target>` and `build/<script>`
#              referenced across docs/, README*.md, and .agent/workflows/
#              exists in Makefile and build/.
# Author:      Jean-Marie Renouard / Antigravity
# Project:     MySQLTuner-perl
# ===========================================================================
use strict;
use warnings;
use Test::More;
use FindBin;
use File::Find qw(find);
use File::Spec;
use File::Temp qw(tempdir);
use Cwd qw(abs_path);

my $PROJECT_ROOT = abs_path( File::Spec->catdir( $FindBin::Bin, '..' ) );

sub slurp_utf8 {
    my ($path) = @_;
    open my $fh, '<:raw', $path or die "Cannot read $path: $!";
    local $/;
    my $data = <$fh>;
    close $fh;
    return $data;
}

sub extract_makefile_targets {
    my ($makefile_path) = @_;
    my $content = slurp_utf8($makefile_path);
    my %targets;
    for my $line ( split /\r?\n/, $content ) {
        if ( $line =~ /^([A-Za-z0-9_.-]+):/ ) {
            $targets{$1} = 1;
        }
    }
    return \%targets;
}

sub collect_doc_files {
    my ($root) = @_;
    my @files;

    my $docs_dir = File::Spec->catdir( $root, 'docs' );
    if ( -d $docs_dir ) {
        find(
            sub {
                push @files, $File::Find::name if -f && /\.md$/;
            },
            $docs_dir
        );
    }

    if ( opendir my $dh, $root ) {
        for my $entry ( readdir $dh ) {
            next unless $entry =~ /^README(?:\.[a-z]{2})?\.md$/;
            my $full = File::Spec->catfile( $root, $entry );
            push @files, $full if -f $full;
        }
        closedir $dh;
    }

    my $wf_dir = File::Spec->catdir( $root, '.agent', 'workflows' );
    if ( -d $wf_dir ) {
        find(
            sub {
                push @files, $File::Find::name if -f && /\.md$/;
            },
            $wf_dir
        );
    }

    return sort @files;
}

sub scan_command_references {
    my ( $root, $doc_files, $targets ) = @_;
    my @missing_make;
    my @missing_build;
    my $make_count  = 0;
    my $build_count = 0;

    for my $file ( @{$doc_files} ) {
        my $rel     = File::Spec->abs2rel( $file, $root );
        my $content = slurp_utf8($file);
        my @lines   = split /\r?\n/, $content;

        my $fence_char;
        my $fence_len = 0;

        for ( my $idx = 0 ; $idx < @lines ; $idx++ ) {
            my $lineno = $idx + 1;
            my $line   = $lines[$idx];

            # Check build/<script|config> references everywhere (prose and code)
            while ( $line =~ m{(?<![A-Za-z0-9_./-])build/([A-Za-z0-9_./-]+\.(?:pl|py|sh|pm|json|conf))}g ) {
                my $rel_build = File::Spec->catfile( 'build', $1 );
                my $abs_build = File::Spec->catfile( $root, $rel_build );
                $build_count++;
                push @missing_build, "$rel:$lineno -> $rel_build" unless -f $abs_build;
            }

            if ( defined $fence_char ) {
                if ( $line =~ /^\s*\Q$fence_char\E{$fence_len,}\s*$/ ) {
                    undef $fence_char;
                    $fence_len = 0;
                    next;
                }
                next if $line =~ /vendor\/|multi-db-docker-env/;
                while ( $line =~ /(?:^|[\s;&|(])make\s+(?!-[A-Za-z])([A-Za-z0-9_-]+)/g ) {
                    my $target = $1;
                    $make_count++;
                    push @missing_make, "$rel:$lineno -> make $target" unless $targets->{$target};
                }
                next;
            }

            if ( $line =~ /^\s*(`{3,}|~{3,})(.*)$/ ) {
                my ( $marker, $info ) = ( $1, $2 );
                my $ch = substr( $marker, 0, 1 );
                if ( $ch eq '~' || index( $info, '`' ) == -1 ) {
                    $fence_char = $ch;
                    $fence_len  = length($marker);
                    next;
                }
            }

            # Outside code blocks, inspect inline code spans for `make <target>`
            my $pos = 0;
            my $len = length($line);
            while ( $pos < $len ) {
                my $start = index( $line, '`', $pos );
                last if $start == -1;
                my $tick_len = 0;
                $tick_len++ while ( $start + $tick_len < $len && substr( $line, $start + $tick_len, 1 ) eq '`' );
                my $search = $start + $tick_len;
                my $close  = -1;
                my $span_end;
                while ( $search < $len ) {
                    if ( substr( $line, $search, 1 ) ne '`' ) {
                        $search++;
                        next;
                    }
                    my $run = 0;
                    $run++ while ( $search + $run < $len && substr( $line, $search + $run, 1 ) eq '`' );
                    if ( $run == $tick_len ) {
                        $close    = $search + $run;
                        $span_end = $search;
                        last;
                    }
                    $search += $run;
                }
                if ( $close != -1 ) {
                    my $span = substr( $line, $start + $tick_len, $span_end - ( $start + $tick_len ) );
                    if ( $span !~ /vendor\/|multi-db-docker-env/ ) {
                        while ( $span =~ /(?:^|[\s;&|(])make\s+(?!-[A-Za-z])([A-Za-z0-9_-]+)/g ) {
                            my $target = $1;
                            $make_count++;
                            push @missing_make, "$rel:$lineno -> make $target" unless $targets->{$target};
                        }
                    }
                    $pos = $close;
                }
                else {
                    $pos = $start + $tick_len;
                }
            }
        }
    }

    return ( \@missing_make, \@missing_build, $make_count, $build_count );
}

subtest 'Subtest 1: Repository Makefile targets and build scripts referenced in docs exist' => sub {
    my $makefile = File::Spec->catfile( $PROJECT_ROOT, 'Makefile' );
    ok( -f $makefile, 'Makefile exists at repository root' );

    my $targets   = extract_makefile_targets($makefile);
    my @doc_files = collect_doc_files($PROJECT_ROOT);
    ok( scalar(@doc_files) >= 25, 'Discovered docs/, README*.md, and .agent/workflows/ files' );

    my ( $missing_make, $missing_build, $make_count, $build_count ) =
      scan_command_references( $PROJECT_ROOT, \@doc_files, $targets );

    ok( $make_count >= 20,  "Audited >= 20 make <target> references (found $make_count)" );
    ok( $build_count >= 10, "Audited >= 10 build/<script> references (found $build_count)" );
    is(
        scalar( @{$missing_make} ),
        0,
        'All documented make <target> commands exist in Makefile'
          . ( @{$missing_make} ? ': ' . join( '; ', @{$missing_make} ) : '' )
    );
    is(
        scalar( @{$missing_build} ),
        0,
        'All documented build/<script> paths exist in build/'
          . ( @{$missing_build} ? ': ' . join( '; ', @{$missing_build} ) : '' )
    );
};

subtest 'Subtest 2: Adversarial fixture detects phantom make target and missing build script' => sub {
    my $sandbox = tempdir( CLEANUP => 1 );
    mkdir File::Spec->catdir( $sandbox, 'docs' )  or die $!;
    mkdir File::Spec->catdir( $sandbox, 'build' ) or die $!;

    my $mock_makefile = File::Spec->catfile( $sandbox, 'Makefile' );
    open my $mfh, '>', $mock_makefile or die $!;
    print $mfh "docs-check:\n\techo ok\n";
    close $mfh;

    my $mock_script = File::Spec->catfile( $sandbox, 'build', 'existing_tool.pl' );
    open my $sfh, '>', $mock_script or die $!;
    print $sfh "#!/usr/bin/env perl\n";
    close $sfh;

    my $mock_doc = File::Spec->catfile( $sandbox, 'docs', 'sample.md' );
    open my $dfh, '>', $mock_doc or die $!;
    print $dfh "# Sample\n\n"
      . "Run `make docs-check` and `make phantom_target`.\n\n"
      . "~~~bash\nmake missing_in_tilde\nperl build/existing_tool.pl\npython3 build/ghost_script.py\n~~~\n\n"
      . "In prose, make sure you check ``make inline_double_missing``.\n";
    close $dfh;

    my $targets   = extract_makefile_targets($mock_makefile);
    my @doc_files = collect_doc_files($sandbox);
    my ( $missing_make, $missing_build ) =
      scan_command_references( $sandbox, \@doc_files, $targets );

    is( scalar( @{$missing_make} ), 3, 'Detects phantom make targets across single/double backticks and tilde fences without false-positiving on prose "make sure"' );
    like( join( "\n", @{$missing_make} ), qr/phantom_target/,      'Catches single-backtick missing make target' );
    like( join( "\n", @{$missing_make} ), qr/missing_in_tilde/,    'Catches tilde-fenced missing make target' );
    like( join( "\n", @{$missing_make} ), qr/inline_double_missing/, 'Catches double-backtick missing make target' );
    is( scalar( @{$missing_build} ), 1, 'Detects missing build/ghost_script.py while allowing build/existing_tool.pl' );
    like( $missing_build->[0], qr/build\/ghost_script\.py/, 'Reports exact missing build script path' );
};

done_testing();
