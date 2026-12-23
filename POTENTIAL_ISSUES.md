# POTENTIAL ISSUES AUDIT

This file records genuinely open anomalies, architectural constraints, and audit-only observations discovered during laboratory and static testing.

## Current Baseline Status (v2.9.5)

- **Critical / High Open Anomalies**: None (all `v2.8.31`–`v2.9.3` findings resolved and pruned).
- **Unit & Compliance Verification**: Verified via `perl build/audit_tests.pl`, `perl build/check_compliance.pl`, and `perl build/check_doc_links.pl`.

---

## Open Findings & Architectural Constraints

### 🟡 Medium Issues

#### PI-007: Large monolithic subroutines in `mysqltuner.pl`
- **Source**: `mysqltuner.pl` (`mysql_pfs`, `mysql_stats`, `mysql_innodb`, `execute_system_command`, `calculations`)
- **Impact**: High cyclomatic complexity within single-file constraints.
- **Severity**: 🟡 MEDIUM — Constrained by single-file architecture; ongoing incremental helper extraction is tracked per release.
- **Status**: [ ] Open architectural constraint (mitigated incrementally via pure helpers and unit subtests).

### 🟢 Low Issues

#### PI-027: Aria pagecache hit-rate label and minimum-sample threshold
- **Source**: `mysqltuner.pl` (`mariadb_aria`)
- **Impact**: `Aria_pagecache_read_requests` prints as `"cached"` (e.g. `13 cached / 12 reads`) instead of `"requests"`, and idle servers lack a minimum-sample threshold.
- **Severity**: 🟢 LOW — Display label and idle-server threshold refinement.
- **Status**: [ ] Open.

---

## Roadmap Implementation Gaps (Tracking Only)

- **PI-011 (Phase 5 — Deep Engine Tuning)**: Read-ahead efficiency, deadlock analytics, storage alignment (`doublewrite_pages`, `fdatasync`), NUMA awareness, and purge lag (`history_list_length`) remain partially unimplemented.
- **PI-012 (Phase 6 — InnoDB Cluster)**: Full Group Replication deep diagnostics remain unimplemented.
- **PI-013 (Phase 7 — Replication)**: Binary log compression audit, parallel applier tuning, and semi-sync safety checks remain open.
- **PI-014 (Phase 8 — Galera)**: Streaming replication audit, `gcache` optimization, and certification failure deep-dive remain open.
- **PI-015 (Phase 9 — Data Integrity)**: Binary log checksum and doublewrite consistency checks remain open.
- **PI-016 (Phases 11–12 — Workload & Log Parsing)**: Workload traffic profiling and advanced log parser remain unstarted.

---

## Security Observations (Audit-Only)

- **S-001**: `$mysqllogin` shell command construction is mitigated by `_shell_quote()` and strict CLI option validation.
- **S-002**: `execute_system_command()` accepts internal command strings only; all user-supplied options are sanitized at boundaries.
- **S-003**: CVE database updates (`build/updateCVElist.pl`) query NVD feeds read-only.
- **S-004**: `basic_passwords.txt` is shipped intentionally for offline weak-password auditing.
- **S-005**: HTTP version-check client uses read-only version lookup only.
