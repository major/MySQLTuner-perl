# Capabilities and Diagnostic Indicators

Technical specification of the indicator catalog, Weighted Health Score model,
and storage engine coverage in `mysqltuner.pl`.

## Indicator Catalog Summary (`--list-indicators`)

Executing `perl mysqltuner.pl --list-indicators` exports the static catalog in
offline JSON without connecting to a database (`version`: `2.9.5`).

| Metric | Count | JSON Field | Description |
| :--- | :--- | :--- | :--- |
| Total Indicators | `1117` | `summary.total` | Sum of all `good`, `bad`, `info`, and `rec` entries |
| Efficiency Checks (`OK`) | `163` | `summary.good` | Passing health checks (`goodprint`) |
| Risk Detections (`WARN`) | `320` | `summary.bad` | Warnings and failures (`badprint`) |
| Information Points (`INFO`) | `581` | `summary.info` | Telemetry and context outputs (`infoprint`) |
| Recommendations (`REC`) | `53` | `summary.rec` | Explicit advice items (`push_recommendation`) |
| Feature Subroutines | `39` | `summary.features` | `34` report sections + `5` standalone audit subroutines |

All indicators map to nine functional categories: `General`, `System`,
`Storage`, `Modeling`, `Performance`, `Security`, `HA`, `Capacity`, and
`Automation`.

### Category and Severity Breakdown

`_subroutine_to_category()` maps every indicator to one of nine functional
categories.

| Category | Total | `OK` | `WARN` | `INFO` | `REC` | Primary Subroutines |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `Performance` | `361` | `30` | `55` | `276` | `0` | `mysql_stats`, `mysql_pfs*`, `mysql_indexes`, `check_workload_traffic`, `check_query_anti_patterns`, `audit_pfs_stage_profiling` |
| `General` | `238` | `34` | `88` | `116` | `0` | `mysql_setup`, `discover_cluster_topology`, `mysql_naming_conventions`, `check_migration_advisor`, `validate_mysql_version`, `audit_deprecated_variables` |
| `Storage` | `192` | `32` | `53` | `107` | `0` | `mysql_innodb`, `mysql_databases`, `mysql_myisam`, `mysql_tables`, `mariadb_aria`, `audit_innodb_ahi`, `audit_table_definition_cache` |
| `HA` | `166` | `34` | `70` | `31` | `31` | `check_replication_advanced`, `mariadb_galera`, `get_replication_status` |
| `System` | `77` | `19` | `20` | `33` | `5` | `system_recommendations`, `log_file_recommendations` |
| `Security` | `63` | `10` | `22` | `14` | `17` | `security_recommendations`, `ssl_tls_recommendations`, `cve_recommendations`, `check_security_2_0`, `audit_tls_ciphers_protocols` |
| `Modeling` | `14` | `3` | `11` | `0` | `0` | `mysql_table_structures` |
| `Capacity` | `5` | `1` | `1` | `3` | `0` | `predictive_capacity_analysis` |
| `Automation` | `1` | `0` | `0` | `1` | `0` | `generate_auto_fix_snippets` |

### Live Build-Time Verification

The static table above keeps GitHub Markdown views current. During builds,
`build/mkdocs_hooks.py` refreshes the live snapshot below from
`perl mysqltuner.pl --list-indicators --json`.

<!-- AUTO_INDICATORS_SUMMARY -->

### Offline Catalog JSON Schema

`get_indicator_export_data()` serializes six top-level keys into deterministic
pretty-printed JSON.

| Top-Level Key | Type | Contents |
| :--- | :--- | :--- |
| `version` | String | Script semantic version from `$tunerversion` |
| `summary` | Object | Aggregate counts (`total`, `good`, `bad`, `info`, `rec`, `features`) |
| `features` | Array | Sorted list of `39` report sections and audit subroutines |
| `cli_options` | Object | Primary CLI flags from `%CLI_METADATA` (`cat`, `desc`, `type`, `default`) |
| `diagnostics` | Object | Unique non-empty `clean_label` keys grouped by `good`, `bad`, and `info` |
| `indicators` | Array | Ordered records indexed from `IND-0001` to `IND-1117` |

Each entry in `indicators[]` exposes eight normalized fields.

| Indicator Field | Type | Contract Details |
| :--- | :--- | :--- |
| `id` | String | Sequential identifier matching `^IND-\d{4,}$` |
| `subroutine` | String | Enclosing Perl subroutine name (or `main`) |
| `category` | String | Functional category assigned by `_subroutine_to_category()` |
| `severity` | String | Severity label (`OK`, `WARN`, `INFO`, or `REC`) |
| `status` | String | Normalized status key (`good`, `bad`, `info`, or `rec`) |
| `type` | String | Indicator emit bucket (`good`, `bad`, `info`, or `rec`) |
| `description` | String | Extracted source call argument string |
| `clean_label` | String | Backtick-free label (`>= 12` chars when non-empty) |

## Weighted Health Score (`40 / 30 / 30` Model)

`calculate_health_score()` computes `HealthScore` / `WeightedHealthScore` on a
`0` to `100` scale from three weighted pillars (`HealthScoreDetails`).

| Pillar (Max) | Detail Key | Source Metric | Scoring Rules | Undefined Fallback |
| :--- | :--- | :--- | :--- | :--- |
| Performance (`40`) | `perf_bp` | `pct_read_efficiency` | `> 99%` = `10`; `> 95%` = `5`; `<= 95%` = `0` | `5` |
| Performance (`40`) | `perf_temp` | `pct_temp_disk` | `< 10%` = `10`; `< 25%` = `5`; `>= 25%` = `0` | `5` |
| Performance (`40`) | `perf_thread` | `thread_cache_hit_rate` | `> 90%` = `10`; `> 50%` = `5`; `<= 50%` = `0` | `5` |
| Performance (`40`) | `perf_conn` | `pct_connections_used` | `< 80%` = `10`; `>= 80%` = `0` | `5` |
| Security (`30`) | `sec_total` | `scalar(@secrec)` | Starts at `30`; deducts `5` per `@secrec` entry; floor `0` | `30` |
| Resilience (`30`) | `res_lag` | `%myrepl` thread and lag state | `10` if standalone or `YES` with lag `< 1s`; `5` if `1..59s`; `0` if stopped/non-numeric/`>= 60s` | `10` |
| Resilience (`30`) | `res_logs` | `@adjvars` redo/log entries | Starts at `10`; deducts `5` if `innodb_log_file_size` or `innodb_redo_log_capacity` adjusted | `10` |
| Resilience (`30`) | `res_meta` | `scalar(@modeling)` | Starts at `10`; deducts `5` if `scalar(@modeling) > 5` | `10` |

### Display Bands and Auxiliary KPIs

| KPI Structure | Range / Bands | Components |
| :--- | :--- | :--- |
| `WeightedHealthScore` Display Color | `> 80` Green; `51..80` Yellow; `<= 50` Red | `perf_*` (`40`) + `sec_total` (`30`) + `res_*` (`30`) |
| `WeightedHealthScore` Console Verdict | `< 70` WARN; `70..89` INFO; `>= 90` OK | Emitted by `display_health_score()` |
| `SectionalHealthScore` | `0..100` per domain | `General`, `Storage`, `Security`, `Replication`, `Modeling` |
| `ResourceSaturation` | `0..100` percentage | `CPU`, `Memory`, `Connections`, `IO` |
| `ThroughputEfficiency` | Floating-point telemetry | `QPS`, `LogicalReadsSec`, `Index` (`QPS / LogicalReadsSec`) |

## Storage Engines Support Matrix

| Storage Engine | Subroutine | Support Status | Audited Metrics / Notes |
| :--- | :--- | :--- | :--- |
| `InnoDB` | `mysql_innodb` | Full support | Buffer pool size/instances/chunks, redo log, hit ratio, log waits, AHI, SSD/NVMe tuning, index/data ratio |
| `MyISAM` | `mysql_myisam` | Legacy maintenance | `key_buffer_size`, key cache read/write hit rates, index footprint |
| `Aria` | `mariadb_aria` | MariaDB supported | `aria_pagecache_buffer_size`, pagecache read hit rate, `.MAI` index total |
| `Galera / XtraDB Cluster` | `mariadb_galera` | Full support | `wsrep_ready`, cluster status, flow control (`gcs.fc_*`), SST, certification failures, PK checks |
| `TokuDB` | `mariadb_tokudb` | Status check only | Reports `have_tokudb` enabled/disabled; upstream unmaintained |
| `XtraDB` | `mariadb_xtradb` | Status check only | Reports `have_xtradb`; notes MariaDB 10.2+ uses InnoDB |
| `RocksDB` | `mariadb_rockdb` | Status check only | Reports `have_rocksdb` enabled/disabled; upstream unmaintained |
| `Spider` | `mariadb_spider` | Status check only | Reports `have_spider` enabled/disabled; unsupported for tuning |
| `Archive`, `ColumnStore`, `Connect`, `NDB` | `check_storage_engines` | Inventory only | Listed via `information_schema.ENGINES`; no tuning subroutine |
| `MEMORY`, `Federated`, `BDB`, `ISAM` | `check_storage_engines` | Inventory / legacy | Tracked in table size/count aggregation (`--skipsize` bypasses) |

## Specialized Audit and Diagnostic Subroutines

The core pipeline pairs five standalone audit subroutines with domain
diagnostic modules across performance, security, and topology checks.

| Subroutine / Module | Category | Primary Signals | Audit Scope |
| :--- | :--- | :--- | :--- |
| `audit_pfs_stage_profiling` | `Performance` | Performance Schema stages and waits | Temporary tables, sort latency, InnoDB mutexes, and data file I/O |
| `audit_innodb_ahi` | `Storage` | `innodb_adaptive_hash_index*` | AHI hit ratio below `15.0%` and partition vs buffer pool alignment |
| `audit_tls_ciphers_protocols` | `Security` | `tls_version`, `ssl_cipher` | Legacy TLS (`TLSv1`, `TLSv1.0`, `TLSv1.1`) and weak cipher detection |
| `audit_table_definition_cache` | `Storage` | `Open_table_definitions`, `Uptime` | Fill ratio (`>= 90%`) and open rate saturation (`> 5.0` per second) |
| `audit_deprecated_variables` | `General` | `%myvar`, `GLOBAL_VALUE_ORIGIN` | Obsolete parameters and user-configured MariaDB alias filtering |
| `check_replication_advanced` | `HA` | `discover_cluster_topology()`, GTID | IO vs SQL thread bottlenecks, lag diagnosis, and localhost skip guard |
| `check_security_2_0` | `Security` | `get_server_tls_status()`, TDE | Server TLS status, minimum `tls_version`, and `innodb_redo_log_encrypt` |
| `check_migration_advisor` | `General` | `%myvar`, `character_set_server` | Upgrade risks for MySQL `8.4`/`9.0` and MariaDB `11.x` |
| `check_removed_innodb_variables` | `General` | Engine version, `%myvar` | Removed InnoDB variables across MariaDB and MySQL boundaries |
| `mariadb_query_cache_info` | `Performance` | `information_schema.query_cache_info` | Active MariaDB `QUERY_CACHE_INFO` block and memory inspection |
| `mysql_pfs` (`12` helpers) | `Performance` | `performance_schema`, `sys` | Statements, user/host I/O, index latency, sorts, and wait summaries |

## Feature Subroutines Catalog

[FEATURES.md](../../../FEATURES.md)

<!-- INCLUDE_SOURCE: FEATURES.md -->

## Related Documentation

- Threshold details and data files:
  [Thresholds and Data Files](../configuration/thresholds-and-files.md)
- Deep dive on Health Score scoring:
  [Health Score and Version Rift](../../04-explanation/deep-dives/health-score-and-version-rift.md)
