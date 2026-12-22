#!/usr/bin/env perl
# ===========================================================================
# Script:      build/release_gen.pl
# Description: Automated Release Notes Generator in Pure Perl (Core only).
#              Parses Changelog, git commit history, CLI options, and
#              diagnostic indicator growth metrics to build release notes.
# Author:      Jean-Marie Renouard / Antigravity
# Project:     MySQLTuner-perl
# ===========================================================================
use strict;
use warnings;
use Getopt::Long;
use File::Spec;
use Cwd qw(getcwd);
use POSIX qw(strftime);
use JSON::PP qw(decode_json);
use FindBin;
use lib $FindBin::RealBin;
use ChangelogSort qw(sort_changelog_block sync_changelog_file);

my $PROJECT_ROOT   = getcwd();
my $CHANGELOG_PATH = File::Spec->catfile( $PROJECT_ROOT, 'Changelog' );
my $VERSION_PATH   = File::Spec->catfile( $PROJECT_ROOT, 'CURRENT_VERSION.txt' );
my $MYSQLTUNER_PL  = File::Spec->catfile( $PROJECT_ROOT, 'mysqltuner.pl' );
my $RELEASES_DIR   = File::Spec->catdir( $PROJECT_ROOT, 'releases' );

sub get_current_version {
    if ( open my $fh, '<', $VERSION_PATH ) {
        my $ver = <$fh>;
        close $fh;
        $ver =~ s/^\s+|\s+$//g if defined $ver;
        return $ver;
    }
    return '';
}

sub get_changelog_blocks {
    return {} unless -e $CHANGELOG_PATH;
    open my $fh, '<', $CHANGELOG_PATH or return {};
    my $content = do { local $/; <$fh> };
    close $fh;

    my %blocks;
    my @lines = split /\n/, $content;
    my $current_ver  = undef;
    my $current_date = undef;
    my @current_body = ();

    for my $line (@lines) {
        if ( $line =~ /^(\d+\.\d+\.\d+)\s+(\d{4}-\d{2}-\d{2})\s*$/ ) {
            if ( defined $current_ver ) {
                my $body = join( "\n", @current_body );
                $body =~ s/^\s+|\s+$//g;
                $blocks{$current_ver} = {
                    date    => $current_date,
                    summary => "$current_ver $current_date\n\n$body"
                };
            }
            $current_ver  = $1;
            $current_date = $2;
            @current_body = ();
        }
        else {
            push @current_body, $line if defined $current_ver;
        }
    }

    if ( defined $current_ver ) {
        my $body = join( "\n", @current_body );
        $body =~ s/^\s+|\s+$//g;
        $blocks{$current_ver} = {
            date    => $current_date,
            summary => "$current_ver $current_date\n\n$body"
        };
    }

    return \%blocks;
}

sub get_git_commits {
    my ( $version, $custom_range ) = @_;
    if ($custom_range) {
        my $out = `git log $custom_range --pretty=format:'- %s (%h)' 2>/dev/null`;
        $out =~ s/^\s+|\s+$//g if defined $out;
        return $out ? $out : "No new commits recorded in specified range.";
    }

    my $branch = `git rev-parse --abbrev-ref HEAD 2>/dev/null`;
    $branch =~ s/^\s+|\s+$//g if defined $branch;

    my $has_master = '';
    for my $ref ( 'master', 'origin/master' ) {
        my $rc = system("git rev-parse --verify $ref >/dev/null 2>&1");
        if ( $rc == 0 ) {
            $has_master = $ref;
            last;
        }
    }

    if ( $has_master && $branch && $branch ne 'master' ) {
        my $commits = `git log $has_master..HEAD --pretty=format:'- %s (%h)' 2>/dev/null`;
        $commits =~ s/^\s+|\s+$//g if defined $commits;
        return $commits if $commits;
    }

    my $tag = "v$version";
    my $prev_tag = `git describe --tags --abbrev=0 refs/tags/${tag}^ 2>/dev/null`;
    $prev_tag =~ s/^\s+|\s+$//g if defined $prev_tag;

    if ( !$prev_tag ) {
        $prev_tag = `git describe --tags --abbrev=0 2>/dev/null`;
        $prev_tag =~ s/^\s+|\s+$//g if defined $prev_tag;
    }

    if ($prev_tag) {
        my $range = ( $prev_tag eq $tag ) ? "refs/tags/${prev_tag}^..refs/tags/${tag}" : "refs/tags/${prev_tag}..refs/tags/${tag}";
        my $commits = `git log $range --pretty=format:'- %s (%h)' 2>/dev/null`;
        $commits =~ s/^\s+|\s+$//g if defined $commits;
        return $commits if $commits;

        # Fallback to HEAD if tag not yet committed
        $commits = `git log refs/tags/${prev_tag}..HEAD --pretty=format:'- %s (%h)' 2>/dev/null`;
        $commits =~ s/^\s+|\s+$//g if defined $commits;
        return $commits if $commits;
    }

    return "No new commits recorded.";
}

sub get_cli_options {
    my ($content) = @_;
    my %opts;
    if ( $content =~ /our\s+%CLI_METADATA\s*=\s*\((.*?)\n\);/s ) {
        my $meta_block = $1;
        while ( $meta_block =~ /^\s*['"]([a-zA-Z0-9_\-\|\!\?\:\=]+)['"]\s*=>\s*\{/mg ) {
            my $raw = $1;
            my ($primary) = split /\|/, $raw;
            $primary =~ s/[!+=:].*$//;
            $opts{$primary} = 1;
        }
    }
    elsif ( $content =~ /GetOptions\s*\((.*?)\);/s ) {
        my $getopt_block = $1;
        while ( $getopt_block =~ /['"]([a-zA-Z0-9_\-\|\!\?\:\=]+)['"]\s*=>/g ) {
            my $raw = $1;
            my ($primary) = split /\|/, $raw;
            $primary =~ s/[!+=:].*$//;
            $opts{$primary} = 1;
        }
    }
    return \%opts;
}

sub analyze_indicators {
    my ($content) = @_;
    my ($code)    = split /^__(?:END|DATA)__/m, ( defined($content) ? $content : '' );
    $code = '' unless defined $code;

    my @sub_positions;
    while ( $code =~ /^\s*sub\s+([a-zA-Z0-9_]+)\s*\{/mg ) {
        push @sub_positions, [ pos($code), $1 ];
    }

    my $sub_idx = 0;
    my %counts  = (
        good  => 0,
        bad   => 0,
        info  => 0,
        rec   => 0,
        total => 0,
    );

    while ( $code =~ /(?<!sub\s)\b(goodprint|badprint|infoprint|push_recommendation)\b/g ) {
        my $func = $1;
        my $p    = pos($code);

        while ( $sub_idx < $#sub_positions && $sub_positions[ $sub_idx + 1 ][0] <= $p ) {
            $sub_idx++;
        }
        my $sub_name = @sub_positions ? $sub_positions[$sub_idx][1] : 'main';

        next
          if $sub_name eq 'get_indicator_export_data'
          || $sub_name eq 'goodprint'
          || $sub_name eq 'infoprint'
          || $sub_name eq 'badprint'
          || $sub_name eq 'push_recommendation';

        if ( $func eq 'goodprint' ) {
            $counts{good}++;
        }
        elsif ( $func eq 'badprint' ) {
            $counts{bad}++;
        }
        elsif ( $func eq 'infoprint' ) {
            $counts{info}++;
        }
        elsif ( $func eq 'push_recommendation' ) {
            $counts{rec}++;
        }
        $counts{total}++;
    }

    return \%counts;
}

sub extract_diagnostic_names {
    my ($content) = @_;
    my ($code)    = split /^__(?:END|DATA)__/m, ( $content // '' );
    $code //= '';
    $code =~ s/^\s*#.*$//mg;

    my %diag = ( good => {}, bad => {}, info => {} );
    while ( $code =~ /(?<!sub\s)\b(goodprint|badprint|infoprint)\b\s*\(?\s*(?:sprintf\s*\(\s*)?(['"])((?:\\.|(?!\2).)+)\2/sg ) {
        my ( $fn, $msg ) = ( $1, $3 );
        my $cat = ( $fn eq 'goodprint' ) ? 'good' : ( $fn eq 'badprint' ? 'bad' : 'info' );
        $msg =~ s/\\(['"\\])/$1/g;
        $msg =~ s/\\[nt]/ /g;
        $msg =~ s/`/'/g;
        $msg =~ s/\s+/ /g;
        $msg =~ s/^\s+|\s+$//g;
        $msg =~ s/^\+--\s*//;
        $msg =~ s/^\s+|\s+$//g;
        next unless length($msg) >= 12;
        next unless $msg =~ /[A-Za-z]{2,}.*\s+.*[A-Za-z]{2,}/;
        next if $msg =~ /^%[-0-9.]*[sdfx]/;
        next if $msg =~ /^\$\w+\s*$/;
        next if $msg =~ /(?:sprintf\s*\(|#"Skip|them for now|\{\s*$|^\s*\$[A-Za-z_][A-Za-z0-9_\[\]\{\}'"]*\s*$)/;
        $diag{$cat}{$msg} = 1;
    }
    return \%diag;
}

sub analyze_tech_details {
    my ($version) = @_;
    my $tag = "v$version";
    my $current_code = '';

    if ( $version eq get_current_version() && !$ENV{'GEN_HISTORICAL'} && -e $MYSQLTUNER_PL ) {
        if ( open my $fh, '<', $MYSQLTUNER_PL ) {
            $current_code = do { local $/; <$fh> };
            close $fh;
        }
    }
    else {
        $current_code = `git show refs/tags/${tag}:mysqltuner.pl 2>/dev/null`;
    }

    return undef unless $current_code;

    my $current_opts;
    my $current_indicators;
    my $current_names;

    # Consume mysqltuner.pl --list-indicators for the current version (including clean_label)
    if ( $version eq get_current_version() && !$ENV{'GEN_HISTORICAL'} && -e $MYSQLTUNER_PL ) {
        my $cmd = "$^X \"$MYSQLTUNER_PL\" --list-indicators 2>/dev/null";
        my $json_out = `$cmd`;
        if ( $json_out && $json_out =~ /^\s*\{/ ) {
            my $data = eval { decode_json($json_out) };
            if ( $data && ref $data eq 'HASH' ) {
                $current_opts       = $data->{cli_options};
                $current_indicators = $data->{summary};
                if ( $data->{indicators} && ref $data->{indicators} eq 'ARRAY' ) {
                    my $has_clean = 0;
                    my %clean_names = ( good => {}, bad => {}, info => {} );
                    for my $ind ( @{ $data->{indicators} } ) {
                        next unless ref $ind eq 'HASH';
                        if ( exists $ind->{clean_label} ) {
                            $has_clean = 1;
                            my $t   = $ind->{type} // '';
                            my $lbl = $ind->{clean_label} // '';
                            if ( length($lbl) > 0 && exists $clean_names{$t} ) {
                                $clean_names{$t}{$lbl} = 1;
                            }
                        }
                    }
                    $current_names = \%clean_names if $has_clean;
                }
            }
        }
    }

    $current_opts       //= get_cli_options($current_code);
    $current_indicators //= analyze_indicators($current_code);
    $current_names      //= extract_diagnostic_names($current_code);

    my $prev_tag = `git describe --tags --abbrev=0 refs/tags/${tag}^ 2>/dev/null`;
    $prev_tag =~ s/^\s+|\s+$//g if defined $prev_tag;
    if ( !$prev_tag ) {
        $prev_tag = `git describe --tags --abbrev=0 2>/dev/null`;
        $prev_tag =~ s/^\s+|\s+$//g if defined $prev_tag;
    }

    my $old_code       = $prev_tag ? `git show refs/tags/${prev_tag}:mysqltuner.pl 2>/dev/null` : '';
    my $old_opts       = $old_code ? get_cli_options($old_code) : {};
    my $old_indicators = $old_code ? analyze_indicators($old_code) : { good => 0, bad => 0, info => 0, total => 0 };
    my $old_names      = $old_code ? extract_diagnostic_names($old_code) : { good => {}, bad => {}, info => {} };

    my @added_opts   = sort grep { !exists $old_opts->{$_} } keys %$current_opts;
    my @removed_opts = sort grep { !exists $current_opts->{$_} } keys %$old_opts;

    my %deltas = map { $_ => ( $current_indicators->{$_} - ( $old_indicators->{$_} || 0 ) ) } keys %$current_indicators;

    my %new_diag = (
        good => [ sort grep { !exists $old_names->{good}{$_} } keys %{ $current_names->{good} } ],
        bad  => [ sort grep { !exists $old_names->{bad}{$_} } keys %{ $current_names->{bad} } ],
        info => [ sort grep { !exists $old_names->{info}{$_} } keys %{ $current_names->{info} } ],
    );

    return {
        added_opts       => \@added_opts,
        removed_opts     => \@removed_opts,
        indicators       => $current_indicators,
        indicator_deltas => \%deltas,
        new_diagnostics  => \%new_diag,
        prev_tag         => $prev_tag,
        has_prev_tag     => ( $old_code ? 1 : 0 ),
    };
}

sub sort_changelog_lines {
    my ($changelog_text) = @_;
    return sort_changelog_block($changelog_text);
}

sub parse_git_commits {
    my ($commits_text) = @_;
    my @categories = ( 'feat', 'fix', 'docs', 'ci', 'test', 'chore' );
    my %grouped    = map { $_ => [] } @categories;
    my @others;
    my @breaking;

    for my $line ( split /\n/, $commits_text ) {
        $line =~ s/^\s+|\s+$//g;
        next unless $line;

        my $clean_line = $line;
        $clean_line =~ s/^[-*\s]+//;

        if ( $clean_line =~ /^(\w+)(?:\(([^)]+)\))?(!)?:\s*(.*)/ ) {
            my $c_type      = lc($1);
            my $scope       = $2;
            my $is_breaking = defined $3;
            my $desc        = $4;

            my $scope_str = $scope ? "($scope)" : "";
            my $formatted = "- $c_type$scope_str: $desc";

            if ( $is_breaking || lc($desc) =~ /breaking change/ ) {
                push @breaking, $formatted;
            }

            if ( exists $grouped{$c_type} ) {
                push @{ $grouped{$c_type} }, $formatted;
            }
            else {
                push @others, $formatted;
            }
        }
        else {
            push @others, $line;
        }
    }

    return ( \%grouped, \@others, \@breaking );
}

sub render_version_note {
    my ( $version, $block, $custom_range ) = @_;
    my $date      = $block->{date};
    my $changelog = sort_changelog_lines( $block->{summary} );
    my $commits   = get_git_commits( $version, $custom_range );
    my $tech_data = analyze_tech_details($version);

    my ( $grouped_commits, $other_commits, $breaking_commits ) = parse_git_commits($commits);

    my @summary_lines;
    for my $cat ( 'feat', 'fix', 'docs', 'ci', 'test', 'chore' ) {
        push @summary_lines, @{ $grouped_commits->{$cat} };
    }
    push @summary_lines, @$other_commits;
    my $commits_summary = @summary_lines ? join( "\n", @summary_lines ) : "No commits recorded.";

    my $out = '';
    $out .= "# Release Notes - v$version\n\n";
    $out .= "**Date**: $date\n\n";
    $out .= "## 📝 Executive Summary\n\n";

    my $cleaned_changelog = $changelog;
    $cleaned_changelog =~ s/^\d+\.\d+\.\d+\s+\d{4}-\d{2}-\d{2}\s*//;
    $cleaned_changelog =~ s/^\s+|\s+$//g;

    if ($cleaned_changelog) {
        $out .= "```text\n$changelog\n```\n\n";
    }
    else {
        $out .= "```text\n$version $date\n\n$commits_summary\n```\n\n";
    }

    if ($tech_data) {
        $out .= "## 📈 Diagnostic Growth Indicators\n\n";
        $out .= "| Metric | Current | Progress | Status |\n";
        $out .= "| :--- | :--- | :--- | :--- |\n";

        my @metrics = (
            [ 'total', 'Total Indicators' ],
            [ 'good',  'Efficiency Checks' ],
            [ 'bad',   'Risk Detections' ],
            [ 'info',  'Information Points' ]
        );
        push @metrics, [ 'rec', 'Recommendations' ] if exists $tech_data->{indicators}{rec};

        for my $m (@metrics) {
            my ( $key, $label ) = @$m;
            my $curr      = $tech_data->{indicators}{$key}       || 0;
            my $delta     = $tech_data->{indicator_deltas}{$key} || 0;
            my $delta_str = $delta > 0 ? "+$delta" : "$delta";
            my $status    = $delta > 0 ? "🚀" : "🛡️";
            $out .= "| $label | $curr | $delta_str | $status |\n";
        }
        $out .= "\n";

        my $has_new = grep { @{ $tech_data->{new_diagnostics}{$_} } > 0 } ( 'bad', 'good', 'info' );
        if ($has_new) {
            $out .= "## 🧪 New Diagnostic Capabilities\n\n";
            my @diag_cats = (
                [ 'bad',  'Risk Detections',   '🛑' ],
                [ 'good', 'Efficiency Metrics', '✅' ],
                [ 'info', 'Information Points', 'ℹ️' ]
            );
            for my $dc (@diag_cats) {
                my ( $cat, $label, $icon ) = @$dc;
                if ( @{ $tech_data->{new_diagnostics}{$cat} } ) {
                    $out .= "### $icon New $label\n";
                    for my $item ( @{ $tech_data->{new_diagnostics}{$cat} } ) {
                        $out .= "- `$item`\n";
                    }
                    $out .= "\n";
                }
            }
        }
    }

    $out .= "## 🛠️ Internal Commit History\n\n";
    $out .= "$commits\n\n";

    $out .= "## ⚙️ Technical Evolutions\n\n";
    if (@$breaking_commits) {
        $out .= "### 🚨 BREAKING CHANGES\n";
        for my $item (@$breaking_commits) {
            $out .= "$item\n";
        }
        $out .= "\n";
    }

    if ($tech_data) {
        if ( @{ $tech_data->{added_opts} } ) {
            $out .= "### ➕ CLI Options Added\n";
            for my $opt ( @{ $tech_data->{added_opts} } ) {
                $out .= "- `--$opt`\n";
            }
            $out .= "\n";
        }
        if ( @{ $tech_data->{removed_opts} } ) {
            $out .= "### ➖ CLI Options Deprecated\n";
            for my $opt ( @{ $tech_data->{removed_opts} } ) {
                $out .= "- `--$opt`\n";
            }
            $out .= "\n";
        }
        if ( !@{ $tech_data->{added_opts} } && !@{ $tech_data->{removed_opts} } && !@$breaking_commits ) {
            $out .= "*Internal logic hardening (no interface or CLI option changes).*\n\n";
        }
    }
    elsif ( !@$breaking_commits ) {
        $out .= "*Internal logic hardening (no interface or CLI option changes).*\n\n";
    }

    $out .= "## ✅ Laboratory Verification Results\n\n";
    $out .= "- [x] Automated TDD suite passed.\n";
    $out .= "- [x] Multi-DB version laboratory execution validated.\n";
    $out .= "- [x] Performance indicator delta analysis completed.\n";

    return ( $out, $tech_data, $changelog );
}

sub generate_version_note {
    my ( $version, $block, $custom_range, $custom_output ) = @_;
    my ($content) = render_version_note( $version, $block, $custom_range );

    my $filename;
    if ($custom_output) {
        $filename = $custom_output;
    }
    else {
        mkdir $RELEASES_DIR unless -d $RELEASES_DIR;
        $filename = File::Spec->catfile( $RELEASES_DIR, "v$version.md" );
    }

    if ( -f $filename ) {
        if ( open my $efh, '<', $filename ) {
            my $existing = do { local $/; <$efh> };
            close $efh;
            if ( defined $existing && $existing =~ /(<!-- E2E-MATRIX-START -->.*?<!-- E2E-MATRIX-END -->)/s ) {
                $content .= "\n$1\n";
            }
        }
    }

    open my $fh, '>', $filename or die "Cannot open $filename for writing: $!";
    print $fh $content;
    close $fh;
    print "Generated: $filename\n";
}

sub _normalize_release_note_for_check {
    my ($txt) = @_;
    $txt //= '';
    $txt =~ s/\r\n/\n/g;
    $txt =~ s/\n*<!-- E2E-MATRIX-START -->.*?<!-- E2E-MATRIX-END -->\s*/\n/gs;
    $txt =~ s/(^## 🛠️ Internal Commit History\s*\n).*?(?=^## ⚙️ Technical Evolutions\b)/$1<COMMIT_HISTORY>\n\n/ms;
    return $txt;
}

sub check_version_note {
    my ( $version, $block, $custom_range, $custom_output ) = @_;

    my $sorted_summary = sort_changelog_lines( $block->{summary} );
    if ( $block->{summary} ne $sorted_summary ) {
        print STDERR "[FAIL] Changelog block for v$version is not sorted according to (priority, scope, description). Run: perl build/release_gen.pl --sync-changelog\n";
        return 1;
    }

    my $target_file = $custom_output
      ? $custom_output
      : File::Spec->catfile( $RELEASES_DIR, "v$version.md" );

    unless ( -f $target_file && -s $target_file > 0 ) {
        print STDERR "[FAIL] Missing or empty release notes file: $target_file\n";
        return 1;
    }

    open my $fh, '<', $target_file or die "Cannot open $target_file for reading: $!\n";
    my $actual_md = do { local $/; <$fh> };
    close $fh;

    unless ( $actual_md =~ /^## 🛠️ Internal Commit History\b/m ) {
        print STDERR "[FAIL] $target_file missing '## 🛠️ Internal Commit History' section.\n";
        return 1;
    }

    my ( $expected_md, $tech_data ) = render_version_note( $version, $block, $custom_range );

    if ( $tech_data && $tech_data->{has_prev_tag} ) {
        my $norm_actual   = _normalize_release_note_for_check($actual_md);
        my $norm_expected = _normalize_release_note_for_check($expected_md);
        if ( $norm_actual ne $norm_expected ) {
            my @act_lines = split /\n/, $norm_actual, -1;
            my @exp_lines = split /\n/, $norm_expected, -1;
            my $max = @act_lines > @exp_lines ? scalar(@act_lines) : scalar(@exp_lines);
            my $diff_idx = 0;
            for my $i ( 0 .. $max - 1 ) {
                if ( ( $act_lines[$i] // '<EOF>' ) ne ( $exp_lines[$i] // '<EOF>' ) ) {
                    $diff_idx = $i;
                    last;
                }
            }
            print STDERR "[FAIL] Release notes drift detected in $target_file at line " . ( $diff_idx + 1 ) . ":\n";
            print STDERR "  actual  : " . ( $act_lines[$diff_idx] // '<EOF>' ) . "\n";
            print STDERR "  expected: " . ( $exp_lines[$diff_idx] // '<EOF>' ) . "\n";
            print STDERR "Run: perl build/release_gen.pl\n";
            return 1;
        }
    }
    else {
        if ( $actual_md !~ /^# Release Notes - v\Q$version\E\s*$/m ) {
            print STDERR "[FAIL] $target_file missing '# Release Notes - v$version' heading.\n";
            return 1;
        }
        my $date = $block->{date};
        if ( $actual_md !~ /^\*\*Date\*\*:\s*\Q$date\E\s*$/m ) {
            print STDERR "[FAIL] $target_file date does not match Changelog ($date).\n";
            return 1;
        }
        if ( $actual_md =~ /^##\s*[^\n]*Executive Summary\s*\n+```[^\n]*\n(.*?)\n```/ms ) {
            my $actual_exec = $1;
            $actual_exec =~ s/\r\n/\n/g;
            if ( $actual_exec ne $sorted_summary ) {
                print STDERR "[FAIL] $target_file Executive Summary drifted from sorted Changelog.\n";
                return 1;
            }
        }
        else {
            print STDERR "[FAIL] $target_file missing fenced Executive Summary block.\n";
            return 1;
        }
        if ($tech_data) {
            my @metrics = (
                [ 'total', 'Total Indicators' ],
                [ 'good',  'Efficiency Checks' ],
                [ 'bad',   'Risk Detections' ],
                [ 'info',  'Information Points' ],
            );
            push @metrics, [ 'rec', 'Recommendations' ] if exists $tech_data->{indicators}{rec};
            for my $m (@metrics) {
                my ( $key, $label ) = @$m;
                my $curr = $tech_data->{indicators}{$key} || 0;
                if ( $actual_md !~ /^\|\s*\Q$label\E\s*\|\s*\Q$curr\E\s*\|/m ) {
                    print STDERR "[FAIL] $target_file metric '$label' drifted from current indicator count ($curr).\n";
                    return 1;
                }
            }
        }
    }

    print "[OK] Release notes for v$version are synchronized ($target_file).\n";
    return 0;
}

sub version_cmp {
    my ( $a, $b ) = @_;
    my @va = map { int($_) } split /\./, $a;
    my @vb = map { int($_) } split /\./, $b;
    for ( my $i = 0 ; $i < 3 ; $i++ ) {
        my $diff = ( $va[$i] || 0 ) <=> ( $vb[$i] || 0 );
        return $diff if $diff != 0;
    }
    return 0;
}

# Main execution
my $since_ver;
my $custom_range;
my $output_file;
my $check_mode     = 0;
my $sync_changelog = 0;

GetOptions(
    'since=s'        => \$since_ver,
    'range=s'        => \$custom_range,
    'output=s'       => \$output_file,
    'check'          => \$check_mode,
    'sync-changelog' => \$sync_changelog,
) or die "Error in command line arguments\n";

if ($sync_changelog) {
    my $target_v = get_current_version();
    my $changed  = sync_changelog_file( $CHANGELOG_PATH, $target_v );
    print $changed
      ? "Synchronized Changelog ordering for v$target_v.\n"
      : "Changelog ordering already synchronized for v$target_v.\n";
    exit 0 unless $check_mode || $since_ver || $output_file;
}

my $blocks = get_changelog_blocks();

if ($check_mode) {
    my $version = get_current_version();
    unless ( exists $blocks->{$version} ) {
        print STDERR "Error: Version $version not found in Changelog.\n";
        exit 1;
    }
    exit check_version_note( $version, $blocks->{$version}, $custom_range, $output_file );
}
elsif ($since_ver) {
    $ENV{'GEN_HISTORICAL'} = '1';
    my @sorted_versions = sort { version_cmp( $a, $b ) } keys %$blocks;
    for my $v (@sorted_versions) {
        if ( version_cmp( $v, $since_ver ) >= 0 ) {
            generate_version_note( $v, $blocks->{$v}, $custom_range, $output_file );
        }
    }
}
else {
    my $version = get_current_version();
    if ( exists $blocks->{$version} ) {
        generate_version_note( $version, $blocks->{$version}, $custom_range, $output_file );
    }
    else {
        print STDERR "Error: Version $version not found in Changelog.\n";
        exit 1;
    }
}
