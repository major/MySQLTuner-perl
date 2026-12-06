# ===========================================================================
# Script:      build/ChangelogSort.pm
# Description: Shared Conventional Commits Changelog parser and
#              (priority, scope, description) sorter.
# Author:      Jean-Marie Renouard / Antigravity
# Dependencies: strict, warnings, Exporter
# ===========================================================================
package ChangelogSort;

use strict;
use warnings;
use Exporter 'import';

our @EXPORT_OK = qw(
  @CATEGORIES
  %CATEGORY_PRIORITY
  parse_changelog_entry
  changelog_entry_cmp
  sort_changelog_entries
  sort_changelog_block
  sync_changelog_file
);

our @CATEGORIES = (
    'chore', 'feat', 'fix', 'test', 'ci',
    'docs',  'perf', 'refactor', 'style'
);

our %CATEGORY_PRIORITY = do {
    my $idx = 1;
    map { $_ => $idx++ } @CATEGORIES;
};

sub parse_changelog_entry {
    my ($line) = @_;
    return undef unless defined $line;

    my $trimmed = $line;
    $trimmed =~ s/^\s+|\s+$//g;
    return undef unless $trimmed ne '';

    if ( $trimmed =~ /^-\s*([a-zA-Z]+)(?:\(([^)]+)\))?(!)?:\s*(.+)$/ ) {
        my $type      = lc($1);
        my $raw_scope = defined $2 ? $2 : '';
        my $bang      = defined $3 ? $3 : '';
        my $desc      = $4;
        $desc =~ s/^\s+|\s+$//g;

        my $scope_str = $raw_scope ne '' ? "($raw_scope)" : '';
        return {
            type      => $type,
            prio      => exists( $CATEGORY_PRIORITY{$type} ) ? $CATEGORY_PRIORITY{$type} : 99,
            scope     => lc($raw_scope),
            raw_scope => $raw_scope,
            bang      => $bang,
            desc      => $desc,
            sort_desc => lc($desc),
            raw       => "- $type$scope_str$bang: $desc",
        };
    }

    return undef;
}

sub changelog_entry_cmp {
    my ( $left, $right ) = @_;
    $left  = defined($left)  ? $left  : {};
    $right = defined($right) ? $right : {};

    my $lp = defined( $left->{prio} )  ? $left->{prio}  : 99;
    my $rp = defined( $right->{prio} ) ? $right->{prio} : 99;

    return (
        $lp <=> $rp
          || ( $left->{scope} // '' ) cmp ( $right->{scope} // '' )
          || ( $left->{sort_desc} // '' ) cmp ( $right->{sort_desc} // '' )
          || ( $left->{raw} // '' ) cmp ( $right->{raw} // '' )
    );
}

sub sort_changelog_entries {
    my (@lines) = @_;
    my @parsed;
    my @others;

    for my $line (@lines) {
        my $trimmed = defined($line) ? $line : '';
        $trimmed =~ s/^\s+|\s+$//g;
        next unless $trimmed ne '';

        my $entry = parse_changelog_entry($trimmed);
        if ( defined $entry ) {
            push @parsed, $entry;
        }
        else {
            push @others, $trimmed;
        }
    }

    my @sorted = sort { changelog_entry_cmp( $a, $b ) } @parsed;
    return ( ( map { $_->{raw} } @sorted ), @others );
}

sub sort_changelog_block {
    my ($changelog_text) = @_;
    return '' unless defined $changelog_text;

    my @lines = grep { /\S/ } map {
        my $s = $_;
        $s =~ s/^\s+|\s+$//g;
        $s;
    } split /\r?\n/, $changelog_text;
    return '' unless @lines;

    my $header    = '';
    my $start_idx = 0;
    if ( $lines[0] =~ /^\d+\.\d+\.\d+\s+\d{4}-\d{2}-\d{2}$/ ) {
        $header    = $lines[0] . "\n\n";
        $start_idx = 1;
    }

    my @body = @lines[ $start_idx .. $#lines ];
    my @sorted_body = sort_changelog_entries(@body);

    return $header . join( "\n", @sorted_body );
}

sub sync_changelog_file {
    my ( $changelog_path, $target_ver ) = @_;
    die "Missing changelog path\n" unless defined $changelog_path && $changelog_path ne '';

    open my $fh, '<:encoding(UTF-8)', $changelog_path
      or die "Cannot open $changelog_path: $!\n";
    my $orig_content = do { local $/; <$fh> };
    close $fh;

    my $has_trailing_nl = ( $orig_content =~ /\n\z/ ) ? 1 : 0;
    my @lines = split /\r?\n/, $orig_content, -1;
    pop @lines if $has_trailing_nl && @lines && $lines[-1] eq '';

    my $block_start = -1;
    my $block_end   = scalar(@lines);
    for my $i ( 0 .. $#lines ) {
        if ( $lines[$i] =~ /^(\d+\.\d+\.\d+)\s+\d{4}-\d{2}-\d{2}\s*$/ ) {
            my $ver = $1;
            if ( $block_start >= 0 ) {
                $block_end = $i;
                last;
            }
            if ( !defined($target_ver) || $target_ver eq '' || $ver eq $target_ver ) {
                $block_start = $i;
            }
        }
    }

    return 0 if $block_start < 0;

    my @body_slice = @lines[ ( $block_start + 1 ) .. ( $block_end - 1 ) ];

    my @leading_blanks;
    while ( @body_slice && $body_slice[0] =~ /^\s*$/ ) {
        push @leading_blanks, shift @body_slice;
    }

    my @trailing_blanks;
    while ( @body_slice && $body_slice[-1] =~ /^\s*$/ ) {
        unshift @trailing_blanks, pop @body_slice;
    }

    my @sorted_body = sort_changelog_entries(@body_slice);

    my @updated_lines;
    push @updated_lines, @lines[ 0 .. $block_start ];
    push @updated_lines, @leading_blanks;
    push @updated_lines, @sorted_body;
    push @updated_lines, @trailing_blanks;
    if ( $block_end <= $#lines ) {
        push @updated_lines, @lines[ $block_end .. $#lines ];
    }

    my $new_content = join( "\n", @updated_lines ) . ( $has_trailing_nl ? "\n" : '' );
    return 0 if $new_content eq $orig_content;

    open my $out, '>:encoding(UTF-8)', $changelog_path
      or die "Cannot write $changelog_path: $!\n";
    print $out $new_content;
    close $out;

    return 1;
}

1;
