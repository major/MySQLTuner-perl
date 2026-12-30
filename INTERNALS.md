## MySQLTuner Internals

[!["Buy Us A Coffee"](https://www.buymeacoffee.com/assets/img/custom_images/orange_img.png)](https://www.buymeacoffee.com/jmrenouard)

## Table of contents

- [MySQLTuner Internals](#mysqltuner-internals)
- [Table of contents](#table-of-contents)
- [MySQLTuner steps](#mysqltuner-steps)
- [MySQLTuner get login information steps](#mysqltuner-get-login-information-steps)
- [MySQLTuner system checks](#mysqltuner-system-checks)
- [MySQLTuner Server version checks](#mysqltuner-server-version-checks)
- [Mysql error log file analysis](#mysql-error-log-file-analysis)
- [MySQL Storage engine general information](#mysql-storage-engine-general-information)
- [MySQLTuner security checks](#mysqltuner-security-checks)
- [MySQLTuner SSL/TLS security checks](#mysqltuner-ssltls-security-checks)
- [MySQLTuner authentication plugin auditing](#mysqltuner-authentication-plugin-auditing)
- [MySQLTuner CVE vulnerabilities detection](#mysqltuner-cve-vulnerabilities-detection)
- [MySQLTuner database information](#mysqltuner-database-information)
- [MySQLTuner index information](#mysqltuner-index-information)
- [MySQLTuner Connections information](#mysqltuner-connections-information)
- [MySQLTuner server information](#mysqltuner-server-information)
- [MySQLTuner sort, join and temp table information](#mysqltuner-sort-join-and-temp-table-information)
- [MySQLTuner global buffer information](#mysqltuner-global-buffer-information)
- [MySQLTuner query cache checks](#mysqltuner-query-cache-checks)
- [MySQLTuner memory checks](#mysqltuner-memory-checks)
- [MySQLTuner slow queries checks](#mysqltuner-slow-queries-checks)
- [MySQLTuner replication checks](#mysqltuner-replication-checks)
- [MySQLTuner InnoDB information](#mysqltuner-innodb-information)
- [MySQLTuner AriaDB information](#mysqltuner-ariadb-information)
- [MySQLTuner MyISAM information](#mysqltuner-myisam-information)
- [MySQLTuner Galera information](#mysqltuner-galera-information)
- [MySQLTuner TokuDB information](#mysqltuner-tokudb-information)
- [MySQLTuner XtraDB information](#mysqltuner-xtradb-information)
- [MySQLTuner Connect information](#mysqltuner-connect-information)
- [MySQLTuner Spider information](#mysqltuner-spider-information)
- [MySQLTuner RocksDb information](#mysqltuner-rocksdb-information)
- [MySQLTuner Thread pool information](#mysqltuner-thread-pool-information)
- [MySQLTuner performance schema and sysschema information](#mysqltuner-performance-schema-and-sysschema-information)
- [MySQLTuner Table Structure Analysis](#mysqltuner-table-structure-analysis)
- [MySQLTuner Naming Conventions Analysis](#mysqltuner-naming-conventions-analysis)
- [MySQLTuner Foreign Key Analysis](#mysqltuner-foreign-key-analysis)
- [MySQLTuner MySQL 8.0+ / MariaDB Modeling Checks](#mysqltuner-mysql-80--mariadb-modeling-checks)
- [MySQLTuner Data Type Optimization](#mysqltuner-data-type-optimization)
- [MySQLTuner Schema Sanitization](#mysqltuner-schema-sanitization)
- [MySQLTuner Cloud and SSH integration](#mysqltuner-cloud-and-ssh-integration)
- [MySQLTuner Cloud Autodiscovery](#mysqltuner-cloud-autodiscovery)
- [MySQLTuner Infrastructure Awareness](#mysqltuner-infrastructure-awareness)
- [MySQLTuner Container and Systemd log integration](#mysqltuner-container-and-systemd-log-integration)
- [MySQLTuner Weighted Health Score](#mysqltuner-weighted-health-score)
- [MySQLTuner Predictive Capacity Analysis](#mysqltuner-predictive-capacity-analysis)
- [MySQLTuner Guided Auto-Fix Engine](#mysqltuner-guided-auto-fix-engine)
- [MySQLTuner Query Anti-Pattern Detection](#mysqltuner-query-anti-pattern-detection)
- [MySQLTuner Sysbench Integration](#mysqltuner-sysbench-integration)
- [MySQLTuner Historical Trend Analysis](#mysqltuner-historical-trend-analysis)
- [MySQLTuner Aborted Connections Management](#mysqltuner-aborted-connections-management)
- [MySQLTuner AI Agent Remediation & MCP Server Architecture](#mysqltuner-ai-agent-remediation--mcp-server-architecture)
- [MySQLTuner Workload Profiling & Auto-Increment Optimization](#mysqltuner-workload-profiling--auto-increment-optimization)
- [MySQLTuner Enhanced Galera Cluster & Group Replication](#mysqltuner-enhanced-galera-cluster--group-replication)
- [MySQLTuner Modern Audit Engine & Subroutines (v2.9.4)](#mysqltuner-modern-audit-engine--subroutines-v294)
- [MySQLTuner Engine & Diagnostic Updates (v2.9.5)](#mysqltuner-engine--diagnostic-updates-v295)
- [MySQLTuner Indicator Catalog Export](#mysqltuner-indicator-catalog-export)

## MySQLTuner steps

- Header Print
- Validate MySQLTuner version (check for updates)
- Setup Cloud mode (Azure/AWS) and SSH if needed
- Setup OS variables and commands (SSH prefixing)
- Get login information and setup MySQL connection
- Toss variables/status into hashes
- Validate MySQL and MariaDB versions (EOL check)
- Suggest 64-bit upgrade and architecture check
- Analyze mysqld error log file (Local, Docker, Podman, Kubectl, Systemd)
- Detect Cloud Environment (AWS, GCP, Azure, DigitalOcean)
- Detect Infrastructure (Storage type, Hardware architecture)
- Show parameters impacting performance during analysis
- Show information about databases (option: --dbstat)
- Show information about tables (option: --tbstat)
- Show information about columns (option: --colstat)
- Show information about indexes (option: --idxstat)
- Show information about views, triggers, and routines
- Show information about plugins (option: --plugininfo)
- Show enabled storage engines
- Display security recommendations
- Display SSL/TLS security audit
- Display authentication plugin audit
- CVE vulnerabilities detection
- Calculate everything we need
- Print the server stats
- Print MyISAM stats
- Print InnoDB stats
- Print AriaDB stats
- Print Galera cluster stats
- Print replication info (Source/Replica, GTID, Semi-sync)
- Query Anti-Pattern Detection (Performance Schema digests)
- Print Storage Engine specific stats (TokuDB, RocksDB, Spider, etc.)
- Print Performance Schema stats
- Table structure analysis (option: --structstat)
- Naming conventions analysis (option: --structstat)
- Foreign key analysis (option: --structstat)
- MySQL 8.0+ / MariaDB modeling checks (option: --structstat)
- Data type optimization analysis (option: --structstat)
- Schema sanitization checks (option: --structstat)
- Weighted Health Score KPI calculation and display
- Predictive Capacity Analysis (memory headroom, disk growth)
- Sysbench result analysis (if provided via --sysbench-file)
- Historical Trend Analysis (if comparison file provided via --compare-file)
- Guided Auto-Fix Snippets generation
- Make recommendations based on stats
- Close reportfile if needed
- Dump result if debug is on

## MySQLTuner get login information steps

- Is a login possible?
  - Cloud setup (Azure/AWS)?
  - SSH prefixing?
  - Force socket, pipe, or specific protocol?
  - Remote connection?
    - _Specifying available RAM/Swap is required_
    - _Automatic detection if SSH is used_
  - SSL CA certificate?
  - Got user/pass on command line?
  - mysql-quickbackup credentials available?
  - Plesk credentials available?
  - DirectAdmin credentials available?
  - Debian maintenance account credentials available?
  - Defaults file or defaults extra file?
  - Just try a login
    - If working, and .my.cnf isn't there, **WARNING**
    - If working, and .my.cnf is there, okay
  - Prompt for creds on the console
- On login failure:
  - Print the real client error (`Client error: ERROR nnnn ...`) with a TLS hint (2026/SSL) or network hint (2002-2005)
  - Report "invalid credentials" only for authentication errors (1045/1698)
  - Explicit `--pass` / `--login-path` credentials: report once and exit 1 (no fallback to other methods)

## MySQLTuner system checks

- Check whether more than 2GB RAM present if on 32-bit OS

- Check number of opened ports (warn when more than 9 ports opened)
- Check 80, 8080, 443 and 8443 ports if warning is raised if they are opened
- Check if some banned ports are not opened (option --bannedports separated by comma)
- Check if non kernel and user process except mysqld are not using more than 15% of total physical memory
- Check vm.swappiness
- Check /etc/security/limits.conf
- Check sysctl entries: sunrpc.tcp_slot_table_entries, vm.swappiness, fs.aio-max-nr, fs.nr_open
- Check mount point
- Check Ethernet card
- Check load average

## MySQLTuner Server version checks

- EOL MySQL and MariaDB version check
- Currently MySQL < 8.4 (including MySQL 8.0, EOL 2026-04-30) and MariaDB < 10.11 are considered EOL (per official vendor lifecycle and mysql_support.md / mariadb_support.md)
- Using supported LTS releases for production stability and performance
- MySQL 9.x readiness: detection of removed variables and eliminated authentication methods
- Supported versions are labelled `(LTS)` or `(short-term support)`; cycles come from `build/ci_matrix.json` (`lts`, `legacy_supported`, `short_term`) via `build/sync_supported_versions.pl`
- MariaDB deprecated aliases (`tx_isolation` >= 11.1, `innodb_prefix_index_cluster_optimization` >= 10.10) are reported only when explicitly configured (`information_schema.SYSTEM_VARIABLES.GLOBAL_VALUE_ORIGIN` = CONFIG, COMMAND-LINE or SQL)
- Smart Migration LTS Advisor (`check_migration_advisor()`): flags removed or deprecated variables across MySQL 8.4/9.0 (`default_authentication_plugin`, `binlog_transaction_dependency_tracking`, `avoid_temporal_upgrade`, `expire_logs_days`, `character_set_server = utf8`) and MariaDB 11.x (`innodb_defragment`, `innodb_change_buffering`)
- Removed InnoDB variable scanner (`check_removed_innodb_variables()`): detects legacy InnoDB parameters removed across MySQL and MariaDB major versions

## Mysql error log file analysis

- Look for potential current error log file name

- Automatic detection for:
  - Docker containers
  - Podman containers
  - Kubectl/Kubernetes pods
  - Systemd journal (journalctl)
- Check permission on error log file
- Check size on error log file (warning if > 32MB)
- Check error and warning on error log file
- Find last start and shutdown on error log file

## MySQL Storage engine general information

- Get storage engine counts/stats
  - Check for DB engines that are enabled but unused
  - Look for fragmented tables
  - Look for auto-increments near capacity
    - Look for tables with auto-increment with value near max capacity

## MySQLTuner security checks

- Is anonymous user present?
- Users without passwords
- Users with username as password
- Users without host restriction
- Weak password check (possibly using cracklib later?)
- Using basic_passwords.txt as password database
- Password list checks can be avoided (option: --skippassword)
- Max password checks configurable (option: --max-password-checks, default: 100)

## MySQLTuner SSL/TLS security checks

- Current session encryption status (Ssl_cipher check)
- Global SSL support (have_ssl variable, then session `Ssl_cipher`, then `performance_schema.tls_channel_status` on MySQL 8.0.21+ since `have_ssl` was removed in MySQL 8.4)
- `require_secure_transport` enforcement (MySQL 5.7+, MariaDB 10.5+)
- TLS version audit:
  - Warn if TLSv1.0 or TLSv1.1 are enabled (insecure)
  - Verify TLSv1.2 or TLSv1.3 are available
- SSL certificate presence and local audit:
  - Certificate file existence and permissions
  - Certificate expiration date check
- Remote user SSL enforcement:
  - Check if remote users (`%` host) require SSL
- CSV export of SSL issues (with --dumpdir)
- Security Hardening 2.0 (`check_security_2_0()`): reports global TLS availability via `get_server_tls_status()`, minimum `tls_version`, and InnoDB redo log encryption at rest (`innodb_redo_log_encrypt = ON`)

## MySQLTuner authentication plugin auditing

- Detection of insecure authentication plugins:
  - `mysql_native_password` (SHA-1 based, deprecated in MySQL 8.0+)
  - `mysql_old_password` (legacy, insecure)
  - `sha256_password` (deprecated in favor of `caching_sha2_password`)
- MySQL 9.x readiness diagnostics:
  - Eliminated authentication methods detection
  - Migration path recommendations
- MariaDB-specific recommendations:
  - Suggest `ed25519` for modern password authentication
  - Suggest `unix_socket` for local root authentication
- Extended plugins support matrix (see [AUTHENTICATION_PLUGINS.md](documentation/AUTHENTICATION_PLUGINS.md))

## MySQLTuner CVE vulnerabilities detection

- option: --cvefile
- Check if your MariaDB or MySQL version contains CVE entries.

## MySQLTuner database information

- Performance analysis parameter checks (metadata performance)

- Per database information
        * Tables number
  - Rows number
  - Total size
  - Data size
  - Percentage of data size
  - Index size
  - Percentage of index size
  - Views number
  - Triggers number
  - Routines number
  - Collation number
  - Check that there is only one collation for all tables in database
  - Check that there is only one collation for all table columns in database
  - Check that there is only one storage engine per user database

## MySQLTuner index information

- Top 10 worth selectivity index
- Per index information
  - Index Cardinality
  - Index Selectivity
  - Misc information about index definition
  - Misc information about index size

## MySQLTuner Connections information

- Highest usage of available connections
- Percentage of used connections (<85%)
- Percentage of aborted connections (<3%)

## MySQLTuner server information

- Uptime: whether MySQL started within last 24 hours
- Bytes received and sent
- Number of connections
- Percentage between reads and writes
- Is binary log activated?
  - Is GTID mode activated?

## MySQLTuner sort, join and temp table information

- Max memory temporary table size allowed.
- Percentage of sort using temporary table (<10%)
- Number of join performed without using indexes (<250)
- Percentage of temporary table written on disk (<25%)
- Thread cache (=4)
- Thread cache hit ratio (>50%) if thread_handling is different of pools-of-threads
- Table cache hit ratio (>20%)
- Table cache definition should be upper that total number of tables or in autoresizing mode
- Percentage of open file and open file limit (<85%)
- Percentage of table locks (<95%)
- Percentage of binlog cache lock (<90%)

## MySQLTuner global buffer information

- Key Buffer
- Max Tmp Table
- Per Thread Buffer
  - Read Buffer
  - Read RND Buffer
  - Sort Buffer
  - Thread stack
  - Join Buffer
  - Binlog Cache Buffers size if activated

## MySQLTuner query cache checks

- Is Query cache activated?
  - Query Cache Buffers
  - Query Cache DISABLED, ALL REQUEST or ON DEMAND
  - Query Cache Size
  - Query cache hit ratio (cache efficiency)
- MariaDB `QUERY_CACHE_INFO` plugin audit (`mariadb_query_cache_info()`): inspects `information_schema.query_cache_info` when the plugin is `ACTIVE`

## MySQLTuner memory checks

- Get total RAM/swap
- Is there enough memory for max connections reached by MySQL?
- Is there enough memory for max connections allowed by MySQL?
- Max percentage of memory used (<85%)

## MySQLTuner slow queries checks

- Percentage of Slow queries (<5%)

## MySQLTuner replication checks

- Is server replication configured as replica?
- SQL replication thread running?
- IO replication thread running?
- Replication lag in seconds (Seconds_behind_replica)
- Is Replica configured in read only?
- Replication type ROW, MIX, STMT
- Replication Semisync source
- Replication Semisync replica
- XA support activated
- Replication started?
- Advanced replication & topology intelligence (`check_replication_advanced()`): runs `discover_cluster_topology()`, skips advanced checks on localhost-only instances, diagnoses IO vs SQL thread bottlenecks, and performs GTID gap checks

## MySQLTuner InnoDB information

- InnoDB Buffer Pool Size
  - If possible, innodb_buffer_pool_size should be greater than data and index size for Innodb Table
  - Innodb_buffer_pool_size should be around 75% to 80% of the available system memory.
- InnoDB Buffer Pool Instances
  - MySQL needs 1 instance per 1Go of Buffer Pool
  - innodb_buffer_pool instances = round(innodb_buffer_pool_size / 1Go)
  - innodb_buffer_pool instances must be equal to or lower than 64

  - A bug in MySQL 5.6 causes SHOW VARIABLES to report an innodb_buffer_pool_instances value of 8 when innodb_buffer_pool_size is less than 1GB and only one buffer pool instance is present (Bug #18343670).

- InnoDB Buffer Pool Usage
  - If more than 20% of InnoDB buffer pool is not used, raise an alert.
- InnoDB Buffer Pool Log Size
  - InnoDB total log file size should be 25% of innodb_buffer_pool_size
- InnoDB Read efficiency
  - Ratio of read without locks
- InnoDB Write efficiency
  - Ratio of write without locks
- InnoDB Log Waits
  - Checks that no lock is used on Innodb Log.
- InnoDB Chunk Size
  - Check InnoDB Buffer Pool size is a multiple of InnoDB Buffer Pool chunk size * InnoDB Buffer Pool instances

## MySQLTuner AriaDB information

- Is Aria indexes size greater than page cache size?
- Page cache read hit ratio (>95%)
- Page cache write hit ratio (>95%)

## MySQLTuner MyISAM information

- Key buffer usage (>90%)
- Is MyISAM indexes size is greater than key buffer size ?
- Key buffer read hit ratio (>95%)
- Key buffer write hit ratio (>95%)

## MySQLTuner Galera information

- wsrep_ready cluster is ready
- wsrep_connected node is connected to other nodes
- wsrep_cluster_name is defined.
- wsrep_node_name is defined.
- Check thet notification script wsrep_notify_cmd is defined
- wsrep_cluster_status PRIMARY /NON PRIMARY.
  - PRIMARY : Coherent cluster
  - NO PRIMARY : cluster gets several states
- wsrep_local_state_comment: Node state
  - SYNCED (uptodate),
  - DONOR (sending information to another node)
  - Joiner (try to reach cluster group)
  - SYNCED state able to read/write
- wsrep_cluster_conf_id configuration level must be identical in all nodes
- wsrep_slave_thread is between 3 or 4 times number of CPU core.
- gcs.fc_limit should be equal to wsrep_slave_threads * 5
- gcs.fc_factor should be equal to 0.8
- Flow control fraction should be lower than 0.02 (wsrep_flow_control_paused < 0.02)
- wsrep_last_committed committed level must be identical in all nodes
- Look for tables without primary keys
- Look for non InnoDB tables for Galera
- Variable innodb_flush_log_at_trx_commit should be set to 0.
- Check that there are 3 or 5 members in Galera cluster.
- Check that xtrabackup is used for SST method with wsrep_sst_method variable.
- Check variables wsrep_OSU_method is defined to TOI for updates.
- Check that there is no certification failures controlling wsrep_local_cert_failures status.

## MySQLTuner TokuDB information

- tokudb_cache_size
- tokudb_directio
- tokudb_empty_scan
- tokudb_read_block_size
- tokudb_commit_sync
- tokudb_checkpointing_period
- tokudb_block_size
- tokudb_cleaner_iterations
- tokudb_fanout

## MySQLTuner XtraDB information

- wsrep_node_name
- wsrep_cluster_name
- wsrep_cluster_address

## MySQLTuner Connect information

- connect_type
- connect_user
- connect_host

## MySQLTuner Spider information

- spider_nodes
- spider_direct_io

## MySQLTuner RocksDb information

- rocksdb_block_cache_size
- rocksdb_max_open_files

## MySQLTuner Thread pool information

- thread_pool_size between 16 to 36 for Innodb usage
- thread_pool_size between 4 to 8 for MyISAM usage

## MySQLTuner performance schema and sysschema information

- Check that Performance schema is activated for 5.6+ version
- Check that Performance schema is deactivated for 5.5- version
- Check that Sys schema is installed
- Sys Schema version
- Modular execution (`mysql_pfs()`): orchestrates 12 specialized helper subroutines (`mysql_pfs_stage_and_wait_profiling`, `mysql_pfs_sys_user_metrics`, `mysql_pfs_sys_host_metrics`, `mysql_pfs_io_and_stages`, `mysql_pfs_innodb_and_threads`, `mysql_pfs_statements`, `mysql_pfs_unused_and_full_scans`, `mysql_pfs_file_and_wait_io`, `mysql_pfs_index_and_table_latency`, `mysql_pfs_buffer_and_query_stats`, `mysql_pfs_sort_and_temp_queries`, `mysql_pfs_events_waits_summary`)
- Top user per connection
- Top user per statement
- Top user per statement latency
- Top user per lock latency
- Top user per full scans
- Top user per row_sent
- Top user per row modified
- Top user per io
- Top user per io latency
- Top host per connection
- Top host per statement
- Top host per statement latency
- Top host per lock latency
- Top host per full scans
- Top host per rows sent
- Top host per rows modified
- Top host per io
- Top 5 host per io latency
- Top IO type order by total io
- Top IO type order by total latency
- Top IO type order by max latency
- Top Stages order by total io
- Top Stages order by total latency
- Top Stages order by avg latency
- Top host per table scans
- InnoDB Buffer Pool by schema
- InnoDB Buffer Pool by table
- Process per allocated memory
- InnoDB Lock Waits
- Threads IO Latency
- High Cost SQL statements
- Top 5% slower queries
- Top 10 nb statement type
- Top statement by total latency
- Top statement by lock latency
- Top statement by full scans
- Top statement by rows sent
- Top statement by rows modified
- Use temporary tables
- Unused Indexes
- Full table scans
- Latest file IO by latency
- File by IO read bytes
- File by IO written bytes
- File per IO total latency
- File per IO read latency
- File per IO write latency
- Event Wait by read bytes
- Event Wait by write bytes
- Event per wait total latency
- Event per wait read latency
- Event per wait write latency
- Top 15 most read indexes
- Top 15 most modified indexes
- Top 15 high select latency index
- Top 15 high insert latency index
- Top 15 high update latency index
- Top 15 high delete latency index
- Top 15 most read tables
- Top 15 most modified tables
- Top 15 high select latency tables
- Top 15 high insert latency tables
- Top 15 high update latency tables
- Top 15 high delete latency tables
- Redundant indexes
- Tables not using InnoDb buffer
- Top 15 Tables using InnoDb buffer
- Top 15 Tables with InnoDb buffer free
- Top 15 Most executed queries
- Latest SQL queries in errors or warnings
- Top 20 queries with full table scans
- Top 15 reader queries (95% percentile)
- Top 15 row look queries (95% percentile)
- Top 15 total latency queries (95% percentile)
- Top 15 max latency queries (95% percentile)
- Top 15 average latency queries (95% percentile)
- Top 20 queries with sort
- Last 50 queries with sort
- Top 15 row sorting queries with sort
- Top 15 total latency queries with sort
- Top 15 merge queries with sort
- Top 15 average sort merges queries with sort
- Top 15 scans queries with sort
- Top 15 range queries with sort
- Top 20 queries with temp table
- Last 50 queries with temp table
- Top 15 total latency queries with temp table
- Top 15 queries with temp table to disk
- Top 15 class events by number
- Top 30 events by number
- Top 15 class events by total latency
- Top 30 events by total latency
- Top 15 class events by max latency
- Top 30 events by max latency

## MySQLTuner Cloud and SSH integration

- **Cloud mode**: Activated with `--cloud` or `--azure`.
- **SSH Support**: Allows running system commands on a remote host via SSH.
- **SSH Authentication**: Supports identity files (`--ssh-identity-file`) and passwords (`--ssh-password` using `sshpass`).
- **Remote Resource Detection**: Automatically detects RAM and Swap on the remote host if SSH is used.

## MySQLTuner Container and Systemd log integration

- **Docker/Podman**: Automatically detects logs from the most relevant database container based on ports and names.
- **Kubectl**: Supports retrieving logs from Kubernetes pods.
- **Systemd**: Supports retrieving logs from the systemd journal using `journalctl`.
- **Explicit Container**: Can be specified using `--container <type>:<name>`.

## MySQLTuner Infrastructure Awareness
 
- **Storage Type**: Detects SSD/NVMe vs HDD by checking /sys/block/*/queue/rotational. Use `--forcestorage <ssd|nvme|hdd|none>` to override detection.
- **Hardware Architecture**: Detects ARM64/Graviton vs x86_64.
- **Tuning Adjustments**: Suggestions for innodb_flush_neighbors and innodb_io_capacity based on storage type.
 
## MySQLTuner Cloud Autodiscovery
 
- **AWS**: Detects RDS/Aurora via @@version_comment and @@aurora_version.
- **GCP**: Detects Cloud SQL via @@version_comment and @@cloudsql_instance_id.
- **Azure**: Detects Flexible Server via @@version_comment.
- **DigitalOcean**: Detects Managed MySQL via @@version_comment.
 
## MySQLTuner Query Anti-Pattern Detection
 
- **Full Scans**: Analyzes events_statements_summary_by_digest for queries with high no_index_used or no_good_index_used.
- **Disk Temp Tables**: Identifies queries creating excessive internal disk-based temporary tables.
 
## MySQLTuner Sysbench Integration
 
- **Metrics**: Parses sysbench output for QPS, TPS, and latency (Avg/95th/Max).
- **Comparison**: Includes baseline performance metrics in the final report.
 
## MySQLTuner Historical Trend Analysis
 
- **JSON Snapshots**: Ingests JSON output from previous runs via --compare-file.
- **Comparisons**: Provides trends for QPS and Data Growth between snapshots.

## MySQLTuner Table Structure Analysis

Activated with `--structstat` or `--verbose`.

- Tables without primary keys detection
- Primary Key naming convention checks:
  - Expected: `id` or `<table_name>_id`
  - Deviations flagged and counted
- Surrogate key type validation:
  - Recommended: `BIGINT UNSIGNED AUTO_INCREMENT`
  - UUID optimization: recommend `BINARY(16)` instead of `VARCHAR`
- Large tables (>1GB) without secondary indexes
- Foreign Key data type mismatches between referencing and referenced columns
- Non-InnoDB tables detection (recommend migration to InnoDB)
- Non-UTF8 columns detection (character set and collation audit)
- FULLTEXT columns inventory
- CSV export of findings (with --dumpdir):
  - `tables_without_primary_keys.csv`
  - `primary_key_issues.csv`
  - `tables_non_innodb.csv`
  - `columns_non_utf8.csv`
  - `columns_utf8.csv`
  - `fulltext_columns.csv`

## MySQLTuner Naming Conventions Analysis

Activated with `--structstat` or `--verbose`.

- Automatic dominant style detection across the codebase:
  - Supported styles: `snake_case`, `camelCase`, `PascalCase`, `kebab-case`, `UPPER_SNAKE_CASE`
- Table naming checks:
  - Plural name detection (prefer singular table names)
  - Casing consistency vs dominant style
- View naming consistency checks
- Index naming consistency checks
- Column naming checks:
  - Casing consistency vs dominant style
  - Boolean column prefix convention (`is_`, `has_`, `was_`, `had_`)
  - Date/Time column suffix convention (`_at`, `_date`, `_time`)
- CSV export: `naming_convention_deviations.csv` (with --dumpdir)

## MySQLTuner Foreign Key Analysis

Activated with `--structstat` or `--verbose`.

- Unconstrained `_id` columns: columns ending in `_id` that lack a FOREIGN KEY constraint
- FK actions audit: warns when `ON DELETE CASCADE` is used (potential data loss risk)
- FK type mismatches: data type differences between FK column and referenced column
- CSV export: `missing_foreign_keys.csv` (with --dumpdir)

## MySQLTuner MySQL 8.0+ / MariaDB Modeling Checks

Requires MySQL 8.0+ or MariaDB 10.x+.

- JSON column indexability:
  - Detects JSON columns without Virtual Generated Columns for indexing
  - Recommends creating generated columns for frequently searched JSON attributes
- Invisible indexes detection:
  - MySQL: `IS_VISIBLE = 'NO'`
  - MariaDB: `IGNORED = 'YES'`
- CHECK constraints inventory (MySQL 8.0.16+)
- CSV export: `json_columns_without_virtual.csv` (with --dumpdir)

## MySQLTuner Data Type Optimization

Activated with `--structstat` or `--verbose`.

- NULLability audit: warns when more than 20 columns have `IS_NULLABLE = 'YES'`
- Recommends using `NOT NULL` where possible for better performance and index efficiency

## MySQLTuner Schema Sanitization

Activated with `--structstat` or `--verbose`.

- Empty schemas detection (no tables and no views)
- View-only schemas detection (views but no base tables)

## MySQLTuner Weighted Health Score

- Unified KPI aggregating findings across three dimensions:
  - **Performance (40 points)**:
    - Buffer Pool hit rate (10pts): >99% = 10, >95% = 5, else 0
    - Temp tables on disk (10pts): <10% = 10, <25% = 5, else 0
    - Thread cache hit rate (10pts): >90% = 10, >50% = 5, else 0
    - Connection usage (10pts): <80% = 10, else 0
  - **Security (30 points)**:
    - Deducted for anonymous users, empty passwords, users without host restriction
    - Deducted for insecure authentication plugins
    - Deducted for missing SSL configuration
  - **Resilience (30 points)**:
    - Replication lag (10pts)
    - Error log health (10pts)
    - Metadata consistency (10pts)
- Color-coded display: Green (>80), Yellow (>50), Red (≤50)
- Stored in JSON output as `WeightedHealthScore` and `HealthScoreDetails`

## MySQLTuner Predictive Capacity Analysis

- **Memory Headroom**:
  - Calculates theoretical peak memory usage vs available RAM+Swap
  - Alerts when peak memory exceeds available resources (OOM risk)
  - Reports headroom percentage of physical RAM
- **Disk Growth Forecasting**:
  - Estimates daily data growth based on current total data size and server uptime
  - Requires minimum 24 hours of uptime for reliable estimation
- Results stored in JSON: `Capacity.Memory.Peak`, `Capacity.Memory.Headroom`, `Capacity.Disk.DailyGrowth`

## MySQLTuner Guided Auto-Fix Engine

- Generates ready-to-apply SQL snippets from variable adjustment recommendations:
  - **SET GLOBAL statements**: Immediate application without restart
  - **[mysqld] configuration block**: For persistent my.cnf changes
- Only generated when variable adjustments are recommended
- Suppressed in `--silent` and `--json` modes

## MySQLTuner Aborted Connections Management

- Tracks aborted connections state across runs to avoid false positives
- State file protection:
  - Symlink verification before read/write
  - Atomic writes to prevent corruption
  - Transport-specific host and container identifiers in state file path to prevent collisions
- Adjusts the aborted connections count to subtract connections caused by MySQLTuner's own password strength checks

## MySQLTuner AI Agent Remediation & MCP Server Architecture

- **Actionable JSON (`--agent-json`)**:
  - Emits normalized JSON schema containing prioritized remediation recommendations.
  - Every finding includes: `category`, `rule_id`, `risk_level` (`Low`, `Medium`, `High`, `Critical`), `impact_score` (`1`-`10`), `fix_statement` (`SET GLOBAL ...`), and `rollback_statement`.
  - Machine-readable structure designed for deterministic AI agent execution without unstructured text parsing.
- **Model Context Protocol (MCP) Daemon**:
  - Lightweight Python wrapper (`build/mcp_server.py`) exposing MySQLTuner as a standardized JSON-RPC 2.0 stdio / SSE tool.
  - Exposes tools: `run_audit`, `get_latest_audit`, `apply_recommendation`, `rollback_recommendation`.

## MySQLTuner Workload Profiling & Auto-Increment Optimization

- **High-Performance Table Churn & Auto-Increment Scanning**:
  - Optimized SQL query combining `information_schema.TABLES` and `information_schema.COLUMNS` to evaluate AUTO_INCREMENT usage percentages in a single batch pass.
  - Detects exhausted keys near the max integer limit for `TINYINT`, `SMALLINT`, `MEDIUMINT`, `INT`, and `BIGINT`.
- **Fast-Track Workload Bypass (`--skipworkload`)**:
  - For massive enterprise deployments (>10,000 tables), `--skipworkload` bypasses heavy information_schema joins to complete connection, memory, buffer pool, and replication diagnostics in sub-second execution times.

## MySQLTuner Enhanced Galera Cluster & Group Replication

- **Galera Multi-Master Diagnostics**:
  - Evaluates `wsrep_flow_control_paused` to identify cluster-wide replication pauses and lag.
  - Inspects `wsrep_provider_options` (`gcs.fc_limit`, `gcs.fc_factor`) to detect misconfigured replication flow thresholds.
  - Warns on non-primary key tables (`wsrep_certify_non_pk = OFF`) and even cluster node counts risking split-brain scenarios.
- **MySQL Group Replication & InnoDB Cluster**:
  - Analyzes `performance_schema.replication_group_members` for node states (`ONLINE`, `RECOVERING`, `UNREACHABLE`).
  - Audits single-primary vs multi-primary configurations and transaction certification queues.

## MySQLTuner Modern Audit Engine & Subroutines (v2.9.4)

MySQLTuner v2.9.4 introduces specialized audit subroutines targeting modern engine architectures, security configurations, and cluster topologies:

### 1. `audit_pfs_stage_profiling($stages_ref, $waits_ref)`
- **Input Signature**:
  - `$stages_ref`: Hash reference of Performance Schema stage metrics (keyed by stage event name, e.g. `stage/sql/Creating tmp table`, `stage/sql/Sorting result`, containing `count` and `latency_ms`).
  - `$waits_ref`: Hash reference of wait events (keyed by wait event name, e.g. `wait/synch/mutex/innodb/*`, `wait/io/file/innodb/innodb_data_file`, containing `count` and `latency_ms`).
- **Audit Criteria & Thresholds**:
  - Flags high temporary table creation latency when executions $> 1,000$ and total latency $> 5,000\text{ ms}$.
  - Flags high sorting stage latency when sort operations $> 5,000$ and total latency $> 10,000\text{ ms}$.
  - Flags InnoDB mutex contention on `wait/synch/mutex/innodb/*` when wait latency exceeds $10,000\text{ ms}$.
  - Flags InnoDB data file I/O wait latency on `wait/io/file/innodb/innodb_data_file` when wait latency exceeds $50,000\text{ ms}$.
- **Outputs**:
  - Returns list of finding hash references (`severity`, `category`, `message`, `recommendation`).
  - Emits recommendations to optimize queries, increase `tmp_table_size`/`max_heap_table_size`, add composite indexes, tune `sort_buffer_size`, or increase `innodb_buffer_pool_instances` / `innodb_io_capacity`.

### 2. `audit_innodb_ahi($ahi_enabled, $ahi_searches, $non_ahi_searches, $ahi_parts, $bp_instances)`
- **Input Signature**:
  - `$ahi_enabled`: Boolean/string indicating whether `innodb_adaptive_hash_index` is ON/OFF.
  - `$ahi_searches`: Total adaptive hash index searches (`Innodb_adaptive_hash_searches` or equivalent).
  - `$non_ahi_searches`: Searches using B-tree navigation without AHI.
  - `$ahi_parts`: Number of AHI partitions (`innodb_adaptive_hash_index_parts`, default 1 or 8).
  - `$bp_instances`: Number of buffer pool instances (`innodb_buffer_pool_instances`).
- **Audit Criteria & Thresholds**:
  - Evaluates search efficiency when total searches $> 50,000$. Flags low search hit ratio when hit ratio $< 15.0\%$.
  - Evaluates latch contention: Flags when `bp_instances > 1` but `innodb_adaptive_hash_index_parts == 1`.
- **Outputs**:
  - Returns finding records advising disabling AHI on write-heavy workloads to eliminate `btr_search_latch` overhead, or partitioning AHI (`innodb_adaptive_hash_index_parts`) to match buffer pool instances.

### 3. `audit_tls_ciphers_protocols($have_ssl, $tls_version, $ssl_cipher)`
- **Input Signature**:
  - `$have_ssl`: Status of SSL subsystem (`have_ssl` / `have_openssl` = YES/ON).
  - `$tls_version`: Comma-separated list of enabled TLS protocol versions (e.g. `TLSv1,TLSv1.1,TLSv1.2,TLSv1.3`).
  - `$ssl_cipher`: Colon-separated or comma-separated list of permitted SSL cipher suites.
- **Audit Criteria & Thresholds**:
  - Flags deprecated and cryptographically broken TLS protocols (`TLSv1`, `TLSv1.0`, `TLSv1.1`).
  - Flags weak, broken, or insecure cipher algorithms: `RC4`, `DES`, `3DES`, `MD5`, `EXPORT`, `NULL`, `ADH`.
- **Outputs**:
  - Returns security findings recommending restricting `tls_version` to `'TLSv1.2,TLSv1.3'` and configuring modern AEAD/GCM cipher suites (e.g. `ECDHE-ECDSA-AES128-GCM-SHA256`).

### 4. `audit_table_definition_cache($table_definition_cache, $open_table_definitions, $opened_table_definitions, $uptime)`
- **Input Signature**:
  - `$table_definition_cache`: Configured cache capacity (`table_definition_cache`).
  - `$open_table_definitions`: Current number of cached table definitions (`Open_table_definitions`).
  - `$opened_table_definitions`: Cumulative table definitions opened since startup (`Opened_table_definitions`).
  - `$uptime`: Server uptime in seconds (`Uptime`).
- **Audit Criteria & Thresholds**:
  - Evaluates cache fill ratio: $\frac{\text{Open\_table\_definitions}}{\text{table\_definition\_cache}} \times 100$.
  - Evaluates eviction opening rate: $\frac{\text{Opened\_table\_definitions}}{\text{Uptime}}$.
  - Flags cache saturation when fill ratio $\ge 90\%$, eviction rate $> 5.0\text{ opened/sec}$, and total opened definitions $> 2 \times \text{table\_definition\_cache}$.
- **Outputs**:
  - Recommends increasing `table_definition_cache` (suggesting $1.5\times$ current size, minimum 2000) to minimize disk reads and metadata lock mutex contention.

### 5. `audit_deprecated_variables()`
- **Input Signature**: None (evaluates global `%myvar`, `%mystat`, and version indicators).
- **Audit Criteria & Thresholds**:
  - Detects obsolete configuration parameters across major release boundaries:
    - `log_slow_queries` (superseded by `slow_query_log`).
    - `table_cache` (removed in MySQL 5.5, superseded by `table_open_cache`).
    - `tx_isolation` (removed in MySQL 8.0, superseded by `transaction_isolation`; respects MariaDB user-configured origin check `is_user_configured_origin()`).
    - `innodb_prefix_index_cluster_optimization` (deprecated in MariaDB 10.10+; respects user-configured origin check).
    - `tx_read_only` (removed in MySQL 8.0, superseded by `transaction_read_only`).
    - `query_cache_*` parameters (removed in MySQL 8.0).
    - `default_authentication_plugin` (removed in MySQL 8.4, superseded by `authentication_policy`).
- **Outputs**:
  - Populates `$result{'Deprecated_Variables'}`, prints warnings via `badprint`, and pushes modernization advice into `@generalrec` and `@sysrec`.

### 6. `discover_cluster_topology()`
- **Input Signature**: None (evaluates `%myvar`, `%mystat`, `%myrepl`).
- **Audit Criteria & Topology Detection**:
  - **Galera Cluster / Percona XtraDB Cluster**: Detects `wsrep_on = ON`. Evaluates cluster size, members, and warns on 2-node clusters without an arbitrator (`garbd`) due to split-brain vulnerability.
  - **MySQL Group Replication / InnoDB Cluster**: Detects `group_replication_group_name`. Classifies role as Single-Primary or Multi-Primary based on `group_replication_single_primary_mode`.
  - **Asynchronous / Semi-Synchronous Replica**: Detects replication status (`Seconds_Behind_Source`, `Seconds_Behind_Master`, `Replica_IO_Running`, `Slave_IO_Running`). Reports replication role and latency.
  - **Replication Source**: Detects `log_bin = ON` without replica threads active.
  - **Standalone Node**: Fallback when no cluster or replication metadata is active.
- **Outputs**:
  - Populates `$result{'Topology'}` (string) and `$result{'HA_Discovery'}` (structured hash reference with `topology`, `cluster_type`, `role`, `members`, and `details`).
  - Emits recommendations and topology status badges in console output and JSON telemetry.

## MySQLTuner Engine & Diagnostic Updates (v2.9.5)

MySQLTuner v2.9.5 refines SQL error visibility, multi-schema scalability, and cross-version portability:

- **SQL Client Error Diagnostics (`select_array` / `select_one` / `report_client_error`)**: Captures local client `stderr` via `File::Temp`, exposes `$last_sql_rc` / `$last_sql_error`, and masks inline `-p` secrets before printing actionable diagnostics (#1047).
- **Scoped Per-Schema `AUTO_INCREMENT` Audits**: Replaces global `information_schema` scans in `check_storage_engines` and `check_workload_traffic` with user-schema-scoped `BASE TABLE` queries (`LIMIT 10001`), marking incomplete or truncated results explicitly in `%result` (#1047).
- **MariaDB `NO_AUTO_CREATE_USER` & Capacity Forecast Gating**: Gates `NO_AUTO_CREATE_USER` migration warnings on `!is_mariadb()`, and separates zero/missing database-size telemetry from insufficient uptime in `predictive_capacity_analysis` (#1047).
- **Catalog Export & Perl 5.16 Compatibility**: Exports normalized `clean_label` entries in `--list-indicators` JSON (`#80`) and moves `no strict 'refs'` outside `map { ... }` blocks for CentOS 7 Perl 5.16.3 compatibility (#1055).
- **Authoritative MariaDB Version Detection (`is_mariadb()`)**: Preserves MariaDB identity across single-hyphen version strings (for example `10.4.34-MariaDB`) during `calculations()` and routes downstream checks through `is_mariadb()` (#93).
- **CLI Security, Streaming CSV Dump & Modular `mysql_pfs` Decomposition**: Shell-quotes host, socket, pipe, and protocol arguments in `mysql_setup()`, migrates dump I/O to 3-argument `open` and Core `IO::Compress::Gzip`, decomposes `dump_result` and `mysql_pfs` into focused helpers, and routes `infoprintcmd` through `execute_system_command` (#94).
- **MCP Server Security & SSE Transport Hardening**: Passes `DB_PASSWORD` via `MYSQL_PWD`, enforces subprocess timeouts, constant-time Bearer token checks, bounded POST bodies, lazy cache fallback, SQL allowlists, and MCP `2024-11-05` SSE routing in `build/mcp_server.py` (#95).
- **CI Matrix & Zero-Warning Gate Modernization**: Removes EOL MySQL `8.0` from `legacy_supported` and `ci_default` in `build/ci_matrix.json`, enforces zero-warning test and SQL static lint gates, and aligns `docs/03-reference/architecture-specs/capabilities-and-indicators.md` with live `--list-indicators` output (#96, #97).

## MySQLTuner Indicator Catalog Export

Executing `perl mysqltuner.pl --list-indicators` exports the complete offline indicator catalog in JSON without connecting to a database (`version`: `2.9.5`).

- **Summary Totals**: `1,117` indicators (`163` `OK` / `good`, `320` `WARN` / `bad`, `581` `INFO` / `info`, `53` `REC` / `rec`) across `39` feature subroutines (`34` report sections + `5` standalone audit subroutines).
- **JSON Top-Level Contract**: `version`, `summary`, `features`, `cli_options`, `diagnostics` (`good`/`bad`/`info` unique `clean_label` buckets), and `indicators` (`id`, `subroutine`, `category`, `severity`, `status`, `type`, `description`, `clean_label`).
- **Category Breakdown**:

| Category | Total | `OK` | `WARN` | `INFO` | `REC` |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `Performance` | `361` | `30` | `55` | `276` | `0` |
| `General` | `238` | `34` | `88` | `116` | `0` |
| `Storage` | `192` | `32` | `53` | `107` | `0` |
| `HA` | `166` | `34` | `70` | `31` | `31` |
| `System` | `77` | `19` | `20` | `33` | `5` |
| `Security` | `63` | `10` | `22` | `14` | `17` |
| `Modeling` | `14` | `3` | `11` | `0` | `0` |
| `Capacity` | `5` | `1` | `1` | `3` | `0` |
| `Automation` | `1` | `0` | `0` | `1` | `0` |

For the full reference specification, Weighted Health Score weights, and storage engine matrix, see [docs/03-reference/architecture-specs/capabilities-and-indicators.md](docs/03-reference/architecture-specs/capabilities-and-indicators.md).

