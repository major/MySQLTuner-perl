# MySQLTuner-perl Version Memory

## Current Version: 2.9.5

## Project Evolution & Systemic Findings

### System Call & Core Perl Optimization (v2.8.35+)
Migrated several external commands to native Core Perl to reduce fork overhead and improve portability:
- `whoami` -> `(getpwuid($<))[0]`
- `env` / `printenv` -> `%ENV` hash access
- `hostname` -> `Sys::Hostname::hostname()`
- `grep ... /proc/meminfo` -> Native file parsing
- `grep -c ^processor /proc/cpuinfo` -> Native file parsing
- `which` -> Native PATH iteration
- `getconf PAGESIZE` -> `POSIX::sysconf(POSIX::_SC_PAGESIZE)`
- `uname` -> `POSIX::uname()` or `$^O`
- `stty` -> `POSIX::Termios`
- `uptime` -> `/proc/uptime` parsing or `$^T` calculation

### Recent Audits
- **v2.9.5**: Release tooling initialization (`v2.9.5` branch, `ChangelogSort`, `--list-indicators` `clean_label`, `release_gen.pl --check` CI gate, Docker Publish workflow guard & OCI labels, `README.vi.md` 809-line parity, hermetic zero-swap & gitless simulation), CentOS 7 Perl 5.16.3 `map` syntax fix, hermetic unit test fixes, and MariaDB diagnostics improvements.
- **v2.9.4**:
  - Remediated Ponytail audit issues 1-17 across SQL mutation removal, shell escaping, process memory, buffer pool calculations, and Windows swap metrics.
  - Hardened hermetic test execution in minimal chroot/sbuild environments without source tree mutation (#1010).
  - Modernized Windows metrics discovery using PowerShell `Get-CimInstance` with graceful WMIC fallback (#992).
  - Fixed false-positive threshold for `BIGINT UNSIGNED AUTO_INCREMENT` primary keys (#1007).
  - Corrected query cache type check using logical `||` instead of bitwise `|` (#1034).
  - Synchronized CLI metadata and POD documentation, removing 13 phantom options.
- **v2.9.3**:
  - Added `diagnose_replication_lag` and `detect_fragmented_tables` AI diagnostic skills to MCP server (#1005, #1007).
  - Implemented autonomous issue triage and diagnostic engine for major/MySQLTuner-perl (#1041-#1044).
  - Migrated build generators (`release_gen.pl`, `genFeatures.pl`) to pure Perl Core modules (#1023).
  - Synchronized supported versions matrix from `ci_matrix.json` across test suites and workflows.
- **v2.9.2**:
  - Comprehensive Model Context Protocol (MCP) AI Server integration guides in English and French.
  - Hardware RAID controller storage detection for AVAGO/LSI MegaRAID (`storcli` / `perccli` / `megacli`).
  - Unified E2E High Availability laboratory test suite across Galera, InnoDB Cluster, and Replication topologies.
  - Synchronized EOL API date auditing script (`build/sync_eol_dates.pl`) and active LTS version validation.
- **v2.9.1**:
  - Automated release orchestrator (`/release-manager`) for single-command version bumps, release notes, and tags.
  - Enhanced Docker log ingestion and systemd container diagnostics.
- **v2.8.44**:
  - Developed automated specification consistency auditor (`build/audit_specifications.pl`) and Spec-to-Test Mapping Matrix.
  - Developed LTS API auto-bumping utility (`build/lts_autobump.pl`) and GitHub Actions integration.
  - Refactored version parsing regexes and helpers (`mysql_version_eq`, `mysql_version_ge`, `mysql_version_le`) to prevent uninitialized value warnings.
  - Developed EOL dates synchronization check script (`build/sync_eol_dates.pl`).
  - Expanded unit tests with parameterized test matrix covering supported/outdated versions in `tests/test_vulnerabilities.t`.
  - Re-implemented HTML report option (`--reportfile`) removing Text::Template dependency.
- **v2.8.43**:
  - Added `--compress-dump` and `--dump-limit` options for schema exports.
  - Exported deviations (naming conventions, foreign keys) to CSV and created manifest files.
  - Prevented fake aborted connections count increase during password checking (#900).
  - Resolved invalid credentials login errors, prevented plaintext password leakage, and protected connection state files.
- **v2.8.42**: Empty project metadata release.
- **v2.8.41**: 
  - Completed project-wide refactoring to use standard Perl Boolean practices.
  - Restored Debian maintenance account automatic login functionality (#896).
  - Improved memory calculation accuracy by including `tmp_table_size` in per-thread buffers (#864).
  - Added retry mechanism for initial server connection checks to improve resilience (#782).
  - Resolved `AUTO_INCREMENT` capacity false positives for empty tables (#37).
  - Corrected `check_removed_innodb_variables` false positives for injected variables (#32).
  - Fixed `--defaults-file` usage to prevent dropping other connection options (#605).
  - Refactored InnoDB Redo Log Capacity logic to be workload-based for modern MySQL (#714, #737, #777).
  - Added recommendation for `table_open_cache_instances` based on CPU cores (#480).
  - Improved connection resilience with retry mechanism and fixed uninitialized `$mysqllogin` (#782, #490).
  - Added guards against division by zero in calculations for AWS Aurora compatibility (#435).
- **v2.8.40**: Enhanced SSL/TLS security checks and cloud discovery (AWS RDS/Aurora, GCP, Azure).
- **v2.8.38**: Fixed container startup failures in lab environments.
- **v2.8.31**: Improved SQL check syntax for redundant index detection.

---

## 📌 Versioning Configuration & Replication Reference

The following files track and contain the MySQLTuner version string. Below are the mechanisms to modify or regenerate each:

1. **[mysqltuner.pl](file:///mysqltuner.pl)** (Main script & POD documentation):
   - **Locations**: File header (`# mysqltuner.pl - Version X.Y.Z`), internal variable (`our $tunerversion = "X.Y.Z";`), and POD documentation.
   - **Update Command**: Makefile targets `make release VERSION=X.Y.Z` or `make increment_sub_version` automatically replace old versions using `sed`.

2. **[CURRENT_VERSION.txt](file:///CURRENT_VERSION.txt)** (Minimal version manifest):
   - **Update Command**: Run `make generate_version_file` to extract the version from the [mysqltuner.pl](file:///mysqltuner.pl) header.

3. **[USAGE.md](file:///USAGE.md)** (Markdown CLI manual):
   - **Update Command**: Run `rm -f USAGE.md && pod2markdown mysqltuner.pl > USAGE.md` or `make generate_usage`.

4. **[README.md](file:///README.md)** (Version badge and links):
   - **Update Command**: Handled automatically during `make release VERSION=X.Y.Z` using `sed` substitution.

5. **[SECURITY.md](file:///SECURITY.md)** (Supported versions table):
   - **Update Command**: Updated manually or via sed-based version bumps.

6. **[MEMORY_DB.md](file:///MEMORY_DB.md)** (Project version memory):
   - **Update Command**: Updated automatically during `make release VERSION=X.Y.Z` using `sed` substitution.

7. **[Changelog](file:///Changelog)** (History log):
   - **Update Command**: Updated automatically during `make release VERSION=X.Y.Z` using `sed` substitution.

8. **[releases/v[VERSION].md](file:///releases/)** (Release notes):
   - **Update Command**: Generated via `perl build/release_gen.pl`.

