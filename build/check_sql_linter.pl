#!/usr/bin/env perl
# ===========================================================================
# Script:      build/check_sql_linter.pl
# Description: Static SQL Linter validating queries embedded in mysqltuner.pl.
# Author:      Jean-Marie Renouard / Antigravity
# Usage:       perl build/check_sql_linter.pl [--file <path>] [--warn-case]
# ===========================================================================
use strict;
use warnings;
use File::Basename;
use Cwd 'abs_path';
use Getopt::Long;

my $script_dir      = dirname( abs_path(__FILE__) );
my $mysqltuner_path = abs_path("$script_dir/../mysqltuner.pl");
my $warn_case       = 0;

GetOptions(
    'file=s'    => \$mysqltuner_path,
    'warn-case' => \$warn_case,
) or die "Usage: perl build/check_sql_linter.pl [--file <path>] [--warn-case]\n";

open my $fh, '<', $mysqltuner_path or die "Could not open $mysqltuner_path: $!";
my $content = do { local $/; <$fh> };
close $fh;

# Track error count
my $errors = 0;

# Strip __END__ / __DATA__ and POD blocks while preserving line numbers
$content =~ s/^__(?:END|DATA)__.*$/''/ms;
$content =~ s/^=pod.*?^=cut/my $m = $&; $m =~ s{[^\n]}{}g; $m/msge;

# Standard SQL keywords to check for uppercase when --warn-case is enabled
my %SQL_KEYWORDS = map { $_ => 1 } qw(
    SELECT FROM WHERE INSERT UPDATE DELETE SHOW
    LEFT JOIN RIGHT JOIN INNER JOIN JOIN ON
    GROUP BY ORDER BY LIMIT HAVING AS IN LIKE
    AND OR NOT UNION DISTINCT DESC ASC SUM COUNT
);

# Strip inline Perl comments (#...) that sit outside single/double quotes
sub strip_inline_perl_comment {
    my ($line) = @_;
    return '' if $line =~ /^\s*#/;

    my $in_sq  = 0;
    my $in_dq  = 0;
    my $escape = 0;
    my $len    = length($line);

    for ( my $i = 0 ; $i < $len ; $i++ ) {
        my $ch = substr( $line, $i, 1 );
        if ($escape) {
            $escape = 0;
            next;
        }
        if ( $ch eq '\\' && ( $in_sq || $in_dq ) ) {
            $escape = 1;
            next;
        }
        if ( $ch eq "'" && !$in_dq ) {
            $in_sq = !$in_sq;
            next;
        }
        if ( $ch eq '"' && !$in_sq ) {
            $in_dq = !$in_dq;
            next;
        }
        if ( $ch eq '#' && !$in_sq && !$in_dq ) {
            return substr( $line, 0, $i );
        }
    }
    return $line;
}

# Heuristic: distinguish actual SQL queries from English prose strings
# (e.g. infoprint "Create a backup..." or badprint "Select an engine...")
sub looks_like_sql {
    my ( $sql, $before ) = @_;

    # Ignore strings passed directly to user-facing message/recommendation helpers
    if ( $before =~ /\b(?:infoprint|goodprint|badprint|debugprint|subheaderprint|prettyprint|push_recommendation|die|warn)\s*\(?\s*$/ ) {
        return 0;
    }

    # Explicit SQL execution call sites are always SQL
    return 1 if $before =~ /\b(?:select_one|select_array|select_array_with_headers|select_csv_file|execute_system_command)\s*\(/;
    return 1 if $before =~ /-e\s*$/;

    # Structural SQL checks by leading verb
    return 1 if $sql =~ /^\s*SELECT\b.*\bFROM\s+(?!the\b|a\b|an\b|this\b|that\b|your\b|our\b|its\b|their\b|all\b|any\b|each\b|every\b|some\b|many\b|which\b)[`"\w(]/i;
    return 1 if $sql =~ /^\s*SELECT\b\s*(?:\(|~0|\d+|['"]|COUNT\s*\(|SUM\s*\(|VERSION\s*\(|@@|\*)/i;
    return 1 if $sql =~ /^\s*SHOW\s+(?:GLOBAL\s+|SESSION\s+)?(?:VARIABLES|STATUS|DATABASES|TABLES|ENGINES|PLUGINS|SLAVE|REPLICA|MASTER|BINARY|PROCESSLIST|ENGINE|WARNINGS|ERRORS|GRANTS|CREATE|INDEX|COLUMNS|FIELDS|CHARACTER|COLLATION)\b/i;
    return 1 if $sql =~ /^\s*(?:INSERT\s+INTO|UPDATE\s+\S+\s+SET|DELETE\s+FROM|CREATE\s+(?:TABLE|DATABASE|INDEX|VIEW|USER)|ALTER\s+(?:TABLE|DATABASE|USER)|DROP\s+(?:TABLE|DATABASE|INDEX|VIEW|USER))\b/i;

    return 0;
}

# Scan the file line-by-line to report accurate line numbers
my @lines    = split /\n/, $content, -1;
my $line_num = 0;

foreach my $raw_line (@lines) {
    $line_num++;
    my $line = strip_inline_perl_comment($raw_line);
    next if $line =~ /^\s*$/;

    # Match double or single quoted strings containing SQL-like verbs
    while ( $line =~ /(["'])((?:\\.|(?!\1).)*)\1/g ) {
        my $sql       = $2;
        my $start_idx = $-[0];
        my $end_idx   = $+[0];

        next unless $sql =~ /^\s*(?:SELECT|SHOW|UPDATE|INSERT|DELETE|CREATE|ALTER|DROP)\b/i;

        my $before = substr( $line, 0, $start_idx );
        my $after  = substr( $line, $end_idx );

        next unless looks_like_sql( $sql, $before );

        # Check context for concatenation to avoid false positives on partial query strings
        my $next_line = ( $line_num < scalar(@lines) ) ? $lines[$line_num] : '';
        $next_line =~ s/^\s+//;

        my $is_concatenated = ( $before =~ /\.\s*$/ || $after =~ /^\s*\./ || $next_line =~ /^\./ || $line =~ /^\s*\./ ) ? 1 : 0;

        # 1. Parentheses balance verification (only for complete, non-concatenated queries)
        if ( !$is_concatenated ) {
            my $open_parens  = () = $sql =~ /\(/g;
            my $close_parens = () = $sql =~ /\)/g;
            if ( $open_parens != $close_parens ) {
                print "ERROR [SQL Linter] Line $line_num: Unbalanced parentheses in SQL query ($open_parens vs $close_parens) -> \"$sql\"\n";
                $errors++;
            }
        }

        # 2. Performance Schema events_errors_summary_global_by_error COUNT_STAR check
        if ( $sql =~ /events_errors_summary_global_by_error/i && $sql =~ /COUNT_STAR/i ) {
            print "ERROR [SQL Linter] Line $line_num: Query on events_errors_summary_global_by_error uses COUNT_STAR, which does not exist in this table. Use SUM_ERROR_RAISED instead.\n";
            $errors++;
        }

        # 3. Casing conventions for SQL keywords (advisory; opt-in via --warn-case)
        if ($warn_case) {
            my @words = split /\s+/, $sql;
            foreach my $word (@words) {
                $word =~ s/^[\(`'"]+|[,\)`'"]+$//g;
                if ( $SQL_KEYWORDS{ uc($word) } && $word ne uc($word) ) {
                    if ( $word =~ /^[a-z]+$/ && uc($word) =~ /^(?:SELECT|FROM|WHERE|JOIN|GROUP|ORDER|LIMIT|HAVING|UNION)$/ ) {
                        print "WARNING [SQL Linter] Line $line_num: SQL keyword '$word' should be uppercase -> \"$sql\"\n";
                    }
                }
            }
        }

        # 4. Schema casing conventions (only for qualified object references like schema.table)
        if ( $sql =~ /\b(performance_schema|information_schema|mysql)\s*\./i ) {
            my $schema = $1;
            if ( $schema ne lc($schema) ) {
                print "ERROR [SQL Linter] Line $line_num: Schema name '$schema' must be lowercase in qualified reference -> \"$sql\"\n";
                $errors++;
            }
        }
    }
}

if ( $errors > 0 ) {
    print "\n[FAIL] SQL Static Linter: $errors violations detected.\n";
    exit 1;
}

print "[OK] SQL Static Linter: No SQL issues or formatting anomalies detected.\n";
exit 0;
