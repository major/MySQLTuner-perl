[English](README.md) | [Français](README.fr.md) | [Italiano](README.it.md) | [Русский](README.ru.md) | [Tiếng Việt](README.vi.md) | [العربية](README.ar.md)

![MySQLTuner-perl](mtlogo2.png)

[![GitHub stars](https://img.shields.io/github/stars/major/MySQLTuner-perl?style=for-the-badge&logo=github)](https://github.com/major/MySQLTuner-perl)

[![Project Status](https://opensource.box.com/badges/active.svg)](https://opensource.box.com/badges)
[![GitHub Release](https://img.shields.io/github/v/release/jmrenouard/MySQLTuner-perl?style=flat-square&logo=github)](https://github.com/jmrenouard/MySQLTuner-perl/releases/latest)
[![Docker Image Version](https://img.shields.io/docker/v/jmrenouard/mysqltuner?sort=semver&style=flat-square&logo=docker&logoColor=white)](https://hub.docker.com/r/jmrenouard/mysqltuner)
[![MySQLTuner Version](https://img.shields.io/badge/version-2.9.5-blue.svg)](https://github.com/major/MySQLTuner-perl/releases/tag/v2.9.5)
[![Test Status](https://github.com/major/MySQLTuner-perl/actions/workflows/pull_request.yml/badge.svg)](https://github.com/major/MySQLTuner-perl/actions)
[![Average time to resolve an issue](https://isitmaintained.com/badge/resolution/major/MySQLTuner-perl.svg)](https://isitmaintained.com/project/major/MySQLTuner-perl "Average time to resolve an issue")
[![Percentage of open issues](https://isitmaintained.com/badge/open/major/MySQLTuner-perl.svg)](https://isitmaintained.com/project/major/MySQLTuner-perl "Percentage of issues still open")
[![GPL License](https://badges.frapsoft.com/os/gpl/gpl.png?v=103)](https://opensource.org/licenses/GPL-3.0/)

**MySQLTuner** is a script written in Perl that allows you to review a MySQL installation quickly and make adjustments to increase performance and stability. The current configuration variables and status data is retrieved and presented in a brief format along with some basic performance suggestions.

**MySQLTuner** supports ~1,100+ indicators, KPIs, and recommendations (including Weighted Health Score, Predictive Capacity Planning, and SSL/TLS Audit) for MySQL/MariaDB/Percona Server in this latest version.

**MySQLTuner** is actively maintained supporting many configurations such as [Galera Cluster](https://galeracluster.com/), [TokuDB](https://www.percona.com/software/mysql-database/percona-tokudb), [Performance schema](https://github.com/mysql/mysql-sys), Linux OS metrics, [InnoDB](https://dev.mysql.com/doc/refman/5.7/en/innodb-storage-engine.html), [MyISAM](https://dev.mysql.com/doc/refman/5.7/en/myisam-storage-engine.html), [Aria](https://mariadb.com/docs/server/server-usage/storage-engines/aria/aria-storage-engine), ...

You can find more details on these indicators here:
[Indicators description](https://github.com/major/MySQLTuner-perl/blob/master/INTERNALS.md).

![MysqlTuner](https://github.com/major/MySQLTuner-perl/blob/master/mysqltuner.png)

Useful Links
==

* **Active Development:** [https://github.com/major/MySQLTuner-perl](https://github.com/major/MySQLTuner-perl)
* **Releases/Tags:** [https://github.com/major/MySQLTuner-perl/tags](https://github.com/major/MySQLTuner-perl/tags)
* **Changelog:** [https://github.com/major/MySQLTuner-perl/blob/master/Changelog](https://github.com/major/MySQLTuner-perl/blob/master/Changelog)
* **Docker Images:** [https://hub.docker.com/repository/docker/jmrenouard/mysqltuner/tags](https://hub.docker.com/repository/docker/jmrenouard/mysqltuner/tags)
* **Useful References:** [Documentation/References](https://github.com/major/MySQLTuner-perl/blob/master/documentation/REFERENCES.md)
* **AI Agent & MCP Server Integration Guide:** [Documentation/AI MCP Server Guide](https://github.com/major/MySQLTuner-perl/blob/master/documentation/mcp_ai_integration_guide.md) | [Guide Serveur MCP (FR)](https://github.com/major/MySQLTuner-perl/blob/master/documentation/mcp_ai_integration_guide.fr.md) | [AGENT.md](https://github.com/major/MySQLTuner-perl/blob/master/AGENT.md)
* **Interactive HTML Reports (v2.9.0+):**
  * [MariaDB 11.4 E2E HTML Report Example](https://lightpath.fr/MySQLtuner_reports/MySQLTuner-v290_mariadb114/Schemadir/mysqltuner_report.html)
  * [MySQL 8.4 E2E HTML Report Example](https://lightpath.fr/MySQLtuner_reports/MySQLTuner-v290_mysql84/Schemadir/mysqltuner_report.html)
  * [Percona 8.0 E2E HTML Report Example](https://lightpath.fr/MySQLtuner_reports/MySQLTuner-v290_percona80/Schemadir/mysqltuner_report.html)

MySQLTuner needs you
===

**MySQLTuner** needs contributors for documentation, code and feedback:

* Please join us on our issue tracker at [GitHub tracker](https://github.com/major/MySQLTuner-perl/issues).
* Contribution guide is available following [MySQLTuner contributing guide](https://github.com/major/MySQLTuner-perl/blob/master/CONTRIBUTING.md)
* Star **MySQLTuner project** at [MySQLTuner Git Hub Project](https://github.com/major/MySQLTuner-perl/)
* Paid support for LightPath here: [jmrenouard@lightpath.fr](mailto:jmrenouard@lightpath.fr)
* Paid support for Releem available here: [Releem App](https://releem.com/)

### Sponsors

Active development is sponsored by:

<p align="center">
  <a href="https://www.lightpath.fr">
    <img src="https://lightpath.fr/img/logo.png" alt="LightPath" width="200"/>
  </a>
</p>

Thanks to LightPath for providing resources (dev servers, AI subscriptions, staging & features).

![jmrenouard's GitHub stats](https://github-readme-stats.vercel.app/api?username=jmrenouard&show_icons=true&theme=radical)

[!["Buy Us A Coffee"](https://www.buymeacoffee.com/assets/img/custom_images/orange_img.png)](https://www.buymeacoffee.com/jmrenouard)

## Star History

[![Star History Chart](https://star-history.dera.page/svg?repos=major/MySQLTuner-perl&type=Date)](https://star-history.dera.page/#major/MySQLTuner-perl&Date)

Compatibility
====

Test result are available here for LTS only:

* MySQL (full support)
* Percona Server (full support)
* MariaDB (full support)
* Galera replication (full support)
* Percona XtraDB cluster (full support)
* MySQL Replication (partial support, no test environment)

Thanks to [endoflife.date](https://endoflife.date/)

* Refer to [MariaDB Supported versions](https://github.com/major/MySQLTuner-perl/blob/master/mariadb_support.md).
* Refer to [MySQL Supported versions](https://github.com/major/MySQLTuner-perl/blob/master/mysql_support.md).

***Windows Support is partial***

* Windows is now supported at this time
* Successfully run MySQLtuner across WSL2 (Windows Subsystem Linux)
* [https://docs.microsoft.com/en-us/windows/wsl/](https://docs.microsoft.com/en-us/windows/wsl/)

***UNSUPPORTED ENVIRONMENTS - NEED HELP WITH THAT***

***Advanced Intelligence & Ecosystem***

* **Weighted Health Score KPI**: Overall database health assessment (0-100) based on Performance (40pts), Security (30pts), and Resilience (30pts).
* **Smart Migration LTS Advisor**: Identification of risks when migrating to modern LTS versions (MySQL 8.4/9.0+, MariaDB 11.x), including removed variables and deprecated authentication methods.
* **Predictive Capacity Planning**: Memory headroom analysis (peak vs available RAM+Swap), disk growth forecasting, and AUTO_INCREMENT capacity near max value detection.
* **Cloud Autodiscovery**: Native support for AWS RDS/Aurora, GCP Cloud SQL, Azure (Flexible/Managed), and DigitalOcean. Automatic detection via `@@version_comment` and provider-specific variables.
* **Infrastructure-Aware Tuning**: Detection of SSD/NVMe vs HDD storage types and ARM64/Graviton vs x86_64 architectures. Adjusts recommendations for `innodb_flush_neighbors` and `innodb_io_capacity`.
* **SSL/TLS Security Audit**: Session encryption check, TLS version audit (warn on TLSv1.0/1.1), certificate expiration, `require_secure_transport` enforcement, and remote user SSL checks. Server TLS status is detected via `have_ssl`, then `Ssl_cipher`, then `performance_schema.tls_channel_status` (MySQL 8.4+ no longer exposes `have_ssl`).
* **Authentication Plugin Auditing**: Detection of insecure plugins (`mysql_native_password`, `sha256_password`), MySQL 9.x readiness diagnostics, and MariaDB `ed25519`/`unix_socket` recommendations.
* **Schema Modeling & Naming Conventions**: Comprehensive table structure analysis (missing PKs, surrogate key types, UTF-8 compliance, non-InnoDB tables), naming convention audit (snake_case/camelCase consistency, plural detection, boolean/date column prefixes), and foreign key analysis (unconstrained `_id` columns, type mismatches, CASCADE audit).
* **MySQL 8.0+ / MariaDB Modeling**: JSON column indexability (virtual generated columns), invisible indexes, CHECK constraints.
* **Guided Auto-Fix Engine**: Generation of ready-to-apply `SET GLOBAL` SQL statements and `[mysqld]` configuration blocks from the variable adjustment recommendations.
* **Historical Trend Analysis**: Ingest JSON output from previous runs via `--compare-file` to track QPS and data growth trends.
* **Sysbench Integration**: Parse sysbench output for QPS, TPS, and latency metrics (Avg/95th/Max) via `--sysbench-file`.
* **Container & Systemd Log Integration**: Automatic log detection from Docker, Podman, Kubectl/Kubernetes, and Systemd journal.
* **AI, MCP Protocol & Skills Support**: Native JSON-RPC stdio Model Context Protocol (MCP) server daemon, specialized domain heuristics in `.agent/skills/`, and `--agent-json` structured output for AI client tools (Claude Desktop, Cursor, VS Code / Cline, Antigravity).

---

## 🤖 AI Agent, Model Context Protocol (MCP) & Skills Integration

MySQLTuner natively supports modern Artificial Intelligence (AI) workflows, autonomous DBA agents, and developer assistants (e.g., Antigravity IDE, Claude Desktop, Cursor IDE, VS Code / Cline, and LangChain/LlamaIndex frameworks).

For complete technical documentation, refer to the [AI & MCP Integration Guide](documentation/mcp_ai_integration_guide.md), [Guide Serveur MCP IA (FR)](documentation/mcp_ai_integration_guide.fr.md), and [AGENT.md](AGENT.md).

### Operating Modes & Capabilities

1. **AI Agent Skills Subsystem (`.agent/skills/`)**:
   Pre-packaged diagnostic heuristics with mathematical evaluation thresholds and safety guardrails:
   - `analyze-buffer-pool`: Deep InnoDB buffer pool sizing, hit ratio, and dirty page flush analysis.
   - `detect-fragmented-tables`: Fragmentation ratio detection, disk space reclaim calculation, and online defrag commands.
   - `diagnose-replication-lag`: Replication latency, GTID synchronization, and worker saturation diagnostics.
   - `db-version-rift`: MySQL 5.5-8.4 vs MariaDB 10.3-11.8 version rift resolution.
   - `cli-execution-mastery`: Safe connection flags, SSH tunnels, and credential masking.
   - `isolated-test-guard`: Hermetic test execution and tree mutation defense in chroot/sbuild environments.
   - `legacy-perl-patterns`: Perl 5.8+ backward compatibility rules and core-only patterns.
   - `testing-orchestration`: Tripartite testing (`--verbose`, `--container`, `--dumpdir`), lab validation, and unit test decomposition.
   - `windows-powershell-metrics`: PowerShell CIM metrics extraction with WMIC fallback and error suppression.

2. **Model Context Protocol (MCP) Server**:
   A lightweight microservice ([build/mcp_server.py](build/mcp_server.py) and [Dockerfile.mcp](Dockerfile.mcp)) communicating over standard I/O (stdio) via JSON-RPC 2.0.
   - **Resources**: `mysqltuner://reports/latest.json`, `mysqltuner://reports/latest.html`
   - **Tools**: `get_latest_audit`, `run_audit`, `analyze_buffer_pool`, `diagnose_replication_lag`, `detect_fragmented_tables`, `apply_recommendation`, `rollback_recommendation`
   ```bash
   docker run -d \
     --name mysqltuner-mcp \
     -e DB_HOST=127.0.0.1 -e DB_USER=root -e DB_PASSWORD=secret \
     mysqltuner-mcp
   ```

3. **Direct CLI Telemetry (`--agent-json`)**:
   Outputs zero-dependency structured JSON containing findings, impact scores (`1`-`10`), risk levels (`Low`, `Medium`, `High`, `Critical`), executable `SET GLOBAL` SQL statements, and pre-calculated `rollback_statement` baselines.
   ```bash
   perl mysqltuner.pl --agent-json --host 127.0.0.1 --user root --pass secret
   ```

---

***Unsupported storage engines: PRs welcome***
--

* NDB is not supported feel free to create a Pull Request
* Archive
* Spider
* ColummStore
* Connect

Unmaintenained stuff from MySQL or MariaDB
--

* MyISAM is too old and no longer active
* RockDB is not maintained anymore
* TokuDB is not maintained anymore
* XtraDB is not maintained anymore

* CVE vulnerabilities detection support from [https://cve.mitre.org](https://cve.mitre.org)

***MINIMAL REQUIREMENTS***

* Perl 5.6 or later (with [perl-doc](https://metacpan.org/release/DAPM/perl-5.14.4/view/pod/perldoc.pod) package)
* Unix/Linux based operating system (tested on Linux, BSD variants, and Solaris variants)
* Unrestricted read access to the MySQL server (see Privileges below)

***PRIVILEGES***
--

To run MySQLTuner with all features, the following privileges are required:

**MySQL 8.0+**:

```sql
GRANT SELECT, PROCESS, SHOW DATABASES, EXECUTE, REPLICATION SLAVE, REPLICATION CLIENT, SHOW VIEW ON *.* TO 'mysqltuner'@'localhost';
```

**MariaDB 10.5+**:

```sql
GRANT SELECT, PROCESS, SHOW DATABASES, EXECUTE, BINLOG MONITOR, SHOW VIEW, REPLICATION MASTER ADMIN, REPLICA MONITOR ON *.* TO 'mysqltuner'@'localhost';
```

**Legacy versions**:

```sql
GRANT SELECT, PROCESS, EXECUTE, REPLICATION CLIENT, SHOW DATABASES, SHOW VIEW ON *.* TO 'mysqltuner'@'localhost';
```

OS root access recommended for MySQL < 5.1

***WARNING***
--

It is **important** for you to fully understand each change
you make to a MySQL database server.  If you don't understand portions
of the script's output, or if you don't understand the recommendations,
**you should consult** a knowledgeable DBA or system administrator
that you trust.  **Always** test your changes on staging environments, and
always keep in mind that improvements in one area can **adversely affect**
MySQL in other areas.

It's **also important** to wait at least 24 hours of uptime to get accurate results. In fact, running
**mysqltuner** on a fresh restarted server is completely useless.

**Also review the FAQ section below.**

Security recommendations
--

Hi directadmin user!
We detected that you run mysqltuner with da_admin's credentials taken from `/usr/local/directadmin/conf/my.cnf`, which might bring to a password discovery!
Read link for more details [Issue #289](https://github.com/major/MySQLTuner-perl/issues/289).

What is MySQLTuner checking exactly ?
--

All checks done by **MySQLTuner** are documented in [MySQLTuner Internals](https://github.com/major/MySQLTuner-perl/blob/master/INTERNALS.md) documentation.

**MySQLTuner** analyzes the following areas:

* **System & OS**: RAM, swap, open ports, kernel parameters, load average, mount points, network cards
* **Server Version**: EOL detection, architecture, 64-bit recommendations
* **Error Logs**: Local files, Docker/Podman containers, Kubernetes pods, Systemd journal
* **Cloud & Infrastructure**: AWS RDS/Aurora, GCP, Azure, DigitalOcean; SSD/NVMe vs HDD; ARM64/x86_64
* **Storage Engines**: InnoDB (buffer pool, redo log, chunk size), MyISAM, Aria, Galera, TokuDB, RocksDB
* **Security**: Anonymous users, weak passwords, SSL/TLS audit, authentication plugins, CVE vulnerabilities
* **Connections**: Usage percentages, aborted connections, thread cache
* **Performance**: Sort/join/temp tables, global buffers, query cache, slow queries, memory usage
* **Replication**: Source/Replica status, lag, GTID, semi-sync, multi-source
* **Performance Schema**: Top users/hosts/statements, IO latency, lock waits, unused indexes, redundant indexes
* **Schema Modeling**: Primary key analysis, naming conventions, foreign keys, data types, UTF-8 compliance, JSON indexability
* **Predictive**: Memory headroom, disk growth forecasting, AUTO_INCREMENT capacity
* **Health Score**: Weighted KPI (0-100) aggregating Performance, Security, and Resilience findings

Download/Installation
--

> **Note:** Linux distribution packages (e.g. `apt install mysqltuner` on Ubuntu/Debian, `yum`/`dnf` on RHEL/CentOS/Fedora) often ship a significantly older version of MySQLTuner. There is no official distribution-maintained repository that tracks the latest release. To always get the latest version, use one of the direct download methods below.

Choose one of these methods:

1) Script direct download (the simplest and shortest method):

```bash
wget https://mysqltuner.pl/ -O mysqltuner.pl
wget https://raw.githubusercontent.com/major/MySQLTuner-perl/master/basic_passwords.txt -O basic_passwords.txt
wget https://raw.githubusercontent.com/major/MySQLTuner-perl/master/vulnerabilities.csv -O vulnerabilities.csv
```

2) You can download the entire repository by using `git clone` or `git clone --depth 1 -b master` followed by the cloning URL above.

```bash
git clone --depth 1 -b master https://github.com/major/MySQLTuner-perl.git
```

3) On Apple macOS, install via [Homebrew](https://brew.sh/):

```bash
brew install mysqltuner
```

4) If you are in an **air-gapped environment** without direct internet access, download the files on a machine that has internet access (or via a proxy host), then copy `mysqltuner.pl`, `basic_passwords.txt`, and `vulnerabilities.csv` to your target server.

5) Docker: Pull and run the official Docker container (Docker hub tags are available at [jmrenouard/mysqltuner tags](https://hub.docker.com/r/jmrenouard/mysqltuner/tags?name=latest)):

```bash
docker pull jmrenouard/mysqltuner:latest
# Basic execution
docker run --rm -it jmrenouard/mysqltuner --host <database_host> --user <username> --pass <password>

# Save generated reports (HTML/TXT) to host filesystem:
docker run --rm -it -v $(pwd)/results:/results jmrenouard/mysqltuner --host <database_host> --user <username> --pass <password>

# Mount custom configuration / defaults file:
docker run --rm -it -v $(pwd)/my.cnf:/defaults.cnf -v $(pwd)/results:/results jmrenouard/mysqltuner --host <database_host> --user <username> --pass <password>
```

### Releases Location

* Official release notes and history are documented in the [releases/](releases/) directory of this repository (e.g., [releases/v2.9.5.md](releases/v2.9.5.md)).
* Git release tags and downloadable source tarballs are available on [GitHub Releases](https://github.com/major/MySQLTuner-perl/releases).

Optional Sysschema installation for MySQL 5.6
--

Sysschema is installed by default under MySQL 5.7 and MySQL 8 from Oracle.
By default, on MySQL 5.6/5.7/8, performance schema is enabled.
For previous MySQL 5.6 version, you can follow this command to create a new database sys containing very useful view on Performance schema:

Sysschema for MySQL old version
--

```bash
curl "https://codeload.github.com/mysql/mysql-sys/zip/master" > sysschema.zip
# check zip file
unzip -l sysschema.zip
unzip sysschema.zip
cd mysql-sys-master
mysql -uroot -p < sys_56.sql
```

Performance schema setup
--

By default, performance_schema is enabled and sysschema is installed on latest version.

By default, on MariaDB, performance schema is disabled (MariaDB<10.6).

Consider activating performance schema across your `my.cnf` configuration file:

```ini
[mysqld]
performance_schema = on
performance-schema-consumer-events-statements-history-long = ON
performance-schema-consumer-events-statements-history = ON
performance-schema-consumer-events-statements-current = ON
performance-schema-consumer-events-stages-current=ON
performance-schema-consumer-events-stages-history=ON
performance-schema-consumer-events-stages-history-long=ON
performance-schema-consumer-events-transactions-current=ON
performance-schema-consumer-events-transactions-history=ON
performance-schema-consumer-events-transactions-history-long=ON
performance-schema-consumer-events-waits-current=ON
performance-schema-consumer-events-waits-history=ON
performance-schema-consumer-events-waits-history-long=ON
performance-schema-instrument='%=ON'
max-digest-length=2048
performance-schema-max-digest-length=2048
```

Sysschema installation for MariaDB < 10.6
--

Sysschema is not installed by default under MariaDB prior to 10.6 [MariaDB sys](https://mariadb.com/kb/en/sys-schema/)

You can follow this command to create a new database sys containing a useful view on Performance schema:

```bash
curl "https://codeload.github.com/FromDual/mariadb-sys/zip/master" > mariadb-sys.zip
# check zip file
unzip -l mariadb-sys.zip
unzip mariadb-sys.zip
cd mariadb-sys-master/
mysql -u root -p < ./sys_10.sql
```

Errors & solutions for performance schema installation
--

ERROR 1054 (42S22) at line 78 in file: './views/p_s/metrics_56.sql': Unknown column 'STATUS' in 'field list'
--

This error can be safely ignored
Consider using a recent MySQL/MariaDB version to avoid this kind of issue during sysschema installation

In recent versions, sysschema is installed and integrated by default as sys schema (SHOW DATABASES)

ERROR at line 21: Failed to open file './tables/sys_config_data_10.sql -- ported', error: 2
Have a look at #452 solution given by @ericx
--

Fixing sysctl configuration (/etc/sysctl.conf)

--
It is a system wide setting and not a database setting: [Linux FS Kernel settings](https://www.kernel.org/doc/html/latest/admin-guide/sysctl/fs.html#id1)

You can check its values via:

```bash
$ cat /proc/sys/fs/aio-*
65536
2305
```

For example, to set the aio-max-nr value, add the following line to the `/etc/sysctl.conf` file:

```bash
fs.aio-max-nr = 1048576
```

To activate the new setting:

```bash
sysctl -p /etc/sysctl.conf
```

Specific usage
--

**Usage:** Minimal usage locally

```bash
perl mysqltuner.pl --host 127.0.0.1
```

Of course, you can add the execute bit (`chmod +x mysqltuner.pl`) so you can execute it without calling Perl directly.

**Usage:** Minimal usage remotely

In previous version, `--forcemem` shoud be set manually, in order to be able to run an MySQLTuner analysis

Since 2.1.10, memory and swap are defined to 1Gb by default.

If you want a more accurate value according to your remote server, feel free to setup `--forcemem` and `--forceswap` to real RAM value

```bash
perl mysqltuner.pl --host targetDNS_IP --user admin_user --pass admin_password
```

**Usage:** Enable maximum output information around MySQL/MariaDb without debugging

```bash
perl mysqltuner.pl --verbose
perl mysqltuner.pl --buffers --dbstat --idxstat --sysstat --pfstat --tbstat
```

**Usage:** Enable CVE vulnerabilities check for your MariaDB or MySQL version

```bash
perl mysqltuner.pl --cvefile=vulnerabilities.csv
```

**Usage:** Write your result in a file with information displayed

```bash
perl mysqltuner.pl --outputfile /tmp/result_mysqltuner.txt
```

**Usage:** Write your result in a file **without outputting information**

```bash
perl mysqltuner.pl --silent --outputfile /tmp/result_mysqltuner.txt
```

**Usage:** Generate a standalone HTML report file (built-in, requires no CPAN or external modules)

```bash
perl mysqltuner.pl --reportfile=mysqltuner.html
```

**Usage:** Dumping all information_schema and sysschema views as csv file into results subdirectory

```bash
perl mysqltuner.pl --verbose --dumpdir=./result
```

**Usage:** Enable debugging information

```bash
perl mysqltuner.pl --debug
```

**Usage:** Update MySQLTuner and data files (password and cve) if needed

```bash
perl mysqltuner.pl --checkversion --updateversion
```

**Usage:** Integrating Sysbench performance results

```bash
perl mysqltuner.pl --sysbench-file=/path/to/sysbench_output.txt
```

**Usage:** Historical Trend Analysis (compare with previous run)

```bash
perl mysqltuner.pl --json --outputfile=run1.json
# ... some time later ...
perl mysqltuner.pl --compare-file=run1.json
```

**Usage:** Export one Markdown file per schema (schema documentation)

```bash
perl mysqltuner.pl --verbose --schemadir=./schemas
```

**Usage:** Dump data with row limits and gzip compression

```bash
perl mysqltuner.pl --verbose --dumpdir=./result --dump-limit=10000 --compress-dump
```

**Usage:** Container mode (analyze a database running in Docker)

```bash
perl mysqltuner.pl --verbose --container docker:mysql_container_name
```

**Usage:** Table structure and naming convention analysis

```bash
perl mysqltuner.pl --structstat
```

**Usage:** Filter output (show only problems)

```bash
perl mysqltuner.pl --nogood --noinfo
```

**Usage:** JSON output (for automation and reporting pipelines)

```bash
perl mysqltuner.pl --json --outputfile=report.json
perl mysqltuner.pl --prettyjson
```

**Usage:** Non-dedicated server mode (shared hosting)

```bash
perl mysqltuner.pl --nondedicated
```

**Usage:** Fast Analysis by Bypassing Table Workload Scans (Issue #986)

```bash
perl mysqltuner.pl --skipworkload
```

**Usage:** AI Agent Remediation Schema (Actionable JSON)

```bash
perl mysqltuner.pl --agent-json --outputfile=remediation.json
```

**Usage:** Use credentials from environment variables

```bash
export MYSQL_USER=mysqltuner
export MYSQL_PASS=secret
perl mysqltuner.pl --userenv=MYSQL_USER --passenv=MYSQL_PASS
```

**Usage:** Use a custom defaults file

```bash
perl mysqltuner.pl --defaults-file=/path/to/my.cnf
```

For a complete list of all available options, run `perl mysqltuner.pl --help` or refer to the [USAGE.md](USAGE.md) documentation.

Cloud Support
--

MySQLTuner now has experimental support for cloud-based MySQL services.

* `--cloud`: Enable cloud mode. This is a generic flag for any cloud provider.
* `--azure`: Enable Azure-specific support.
* `--ssh-host <hostname>`: The SSH host for cloud connections.
* `--ssh-user <username>`: The SSH user for cloud connections.
* `--ssh-password <password>`: The SSH password for cloud connections.
* `--ssh-identity-file <path>`: The path to the SSH identity file for cloud connections.

HTML Report & Weighted Health Score
--

MySQLTuner calculates a **Weighted Health Score KPI** (overall database health assessment on a scale of 0 to 100) dynamically based on three categories:

1. **Performance (40 points max)**: Evaluation of buffer pool read efficiency, disk temporary tables ratio, thread cache hit rate, and connection utilization.
2. **Security (30 points max)**: Evaluation of user account configurations, weak passwords (checked offline), SSL/TLS session encryption, and authentication plugin usage.
3. **Resilience (30 points max)**: Evaluation of replication status and lag, log setups, and database modeling findings.

**Generating the HTML Report**

You can generate a standalone HTML report directly with:

```bash
perl mysqltuner.pl --reportfile=mysqltuner.html
```

This feature is built natively in pure Perl and has **zero external dependencies** (no CPAN modules or Python packages are required). The generated report provides an interactive dark-themed dashboard displaying:
- Overall Health Score gauge
- Detailed KPI metrics breakdown (Performance, Security, Resilience)
- Categorized recommendations lists (General, Variables to Adjust, Database Modeling, Security, System)
- Collapsible full console output log



FAQ
--

**Question: What are the prerequisites for running MySQL tuner ?**

Before running MySQL tuner, you should have the following:

* A MySQL server installation
* Perl installed on your system
* Administrative access to your MySQL server

**Question: Can MySQL tuner make changes to my configuration automatically ?**

**No.**, MySQL tuner only provides recommendations. It does not make any changes to your configuration files automatically. It is up to the user to review the suggestions and implement them as needed.

**Question: How often should I run MySQL tuner ?**

It is recommended to run MySQL tuner periodically, especially after significant changes to your MySQL server or its workload.

For optimal results, run the script after your server has been running for at least 24 hours to gather sufficient performance data.

**Question: How do I interpret the results from MySQL tuner ?**

MySQL tuner provides output in the form of suggestions and warnings.

Review each recommendation and consider implementing the changes in your MySQL configuration file (usually `my.cnf` or `my.ini`).

Be cautious when making changes and always backup your configuration file before making any modifications.

**Question: Can MySQL tuner cause harm to my database or server ?**

While MySQL tuner itself will not make any changes to your server, blindly implementing its recommendations without understanding the impact can cause issues.

Always ensure you understand the implications of each suggestion before applying it to your server.

**Question: Does MySQL tuner support MariaDB and Percona Server ?**

Yes, MySQL tuner supports MariaDB and Percona Server since they are derivatives of MySQL and share a similar architecture. The script can analyze and provide recommendations for these systems as well.

**Question: What should I do if I need help with MySQL tuner or have questions about the recommendations ?**

If you need help with MySQL tuner or have questions about the recommendations provided by the script, you can consult the MySQL tuner documentation, seek advice from online forums, or consult a MySQL expert.

Be cautious when implementing changes to ensure the stability and performance of your server.

**Question: Will MySQLTuner fix my slow MySQL server ?**

**No.**  MySQLTuner is a read only script.  It won't write to any configuration files, change the status of any daemons.  It will give you an overview of your server's performance and make some basic recommendations for improvements that you can make after it completes.

**Question: Can I fire my DBA now?**

**MySQLTuner will not replace your DBA in any form or fashion.**

If your DBA constantly takes your parking spot and steals your lunch from the fridge, then you may want to consider it - but that's your call.

**Question: How can I configure MySQLTuner to run automatically without prompting for credentials?**

The script checks for `~/.my.cnf` files, Plesk credentials, and empty password root logins. If you would like the script to run unattended without interactive prompts, create a `~/.my.cnf` configuration file in your home directory:

```ini
[client]
user=someusername
password=thatuserspassword
```

Once you create it, make sure it's owned by your user and the mode on the file is `0600`.  This should prevent the prying eyes from getting your database login credentials under normal conditions.

**Question: I get "ERROR 1524 (HY000): Plugin 'unix_socket' is not loaded" even with unix_socket=OFF. How to fix?**

This occurs because the MariaDB client attempts to use the `unix_socket` plugin by default when no user/password is provided.

* **Solution 1 (Recommended):** Use a `~/.my.cnf` file as described above to provide explicit credentials.
* **Solution 2:** Pass credentials directly: `perl mysqltuner.pl --user root --pass your_password`.

**Question: How to securely re-enable `unix_socket` authentication?**

If you decide to use `unix_socket` (which allows the OS `root` user to log in to MariaDB `root` without a password), follow these steps:

1. Ensure the plugin is enabled in `/etc/my.cnf`: `unix_socket=ON` (or remove `OFF`).
2. In MariaDB, set the authentication plugin for the root user:

   ```sql
   ALTER USER 'root'@'localhost' IDENTIFIED VIA unix_socket;
   ```

3. Verify that the `auth_socket` or `unix_socket` plugin is `ACTIVE` in `SHOW PLUGINS`.

**Question: Is there another way to secure credentials on latest MySQL and MariaDB distributions ?**

You could use mysql_config_editor utilities.

~~~bash
 $ mysql_config_editor set --login-path=client --user=someusername --password --host=localhost
 Enter password: ********
~~~

After which, `~/.mylogin.cnf` will be created with the appropriate access.

To get information about stored credentials, use the following command:

```bash
$mysql_config_editor print
[client]
user = someusername
password = *****
host = localhost
```

**Question: It's not working on my OS! What gives?!**

These kinds of things are bound to happen. Here are the details I need from you to investigate the issue:

* OS and OS version
* Architecture (x86, x86_64, IA64, Commodore 64)
* Exact MySQL version
* Where you obtained your MySQL version (OS package, source, etc)
* The full text of the error
* A copy of `SHOW VARIABLES` and `SHOW GLOBAL STATUS` output (if possible)

**Question: How to perform CVE vulnerability checks?**

* Download vulnerabilities.csv from this repository.
* use option `--cvefile` to perform CVE checks

**Question: How to use mysqltuner from a remote host?**
Thanks to  [@rolandomysqldba](https://dba.stackexchange.com/users/877/rolandomysqldba)

* You will still have to connect like a mysql client:

Connection and Authentication

```
 --host <hostname> Connect to a remote host to perform tests (default: localhost)
 --socket <socket> Use a different socket for a local connection
 --port <port>     Port to use for connection (default: 3306)
 --user <username> Username to use for authentication
 --pass <password> Password to use for authentication
 --defaults-file <path> defaults file for credentials
```

* On login failure, the real client error is printed (e.g. `Client error: ERROR 2026 ... self-signed certificate`) with a TLS or network hint; "invalid credentials" is only reported for authentication errors (1045/1698).
* A failure with explicit `--pass` or `--login-path` credentials stops immediately (exit 1) without falling back to other login methods (`debian.cnf`, defaults file, prompt).

Since you are using a remote host, use parameters to supply values from the OS

```
 --forcemem <size>  Amount of RAM installed (in megabytes or with units, e.g. 15G, 1024M)
 --forceswap <size> Amount of swap memory configured (in megabytes or with units)
```

* You may have to contact your remote SysAdmin to ask how much RAM and swap you have

If the database has too many tables, or very large table, use this:

```
 --skipsize           Don't enumerate tables and their types/sizes (default: on)
                      (Recommended for servers with many tables)
```

**Question: Can I install this project using homebrew on Apple Macintosh?**

Yes! `brew install mysqltuner` can be used to install this application using [homebrew](https://brew.sh/) on Apple Macintosh.

**Question: I installed MySQLTuner via my Linux distribution's package manager (apt/yum/dnf). How do I get the latest version?**

Linux distributions such as Ubuntu, Debian, RHEL, and CentOS often ship an older version of MySQLTuner in their official repositories. For example, Ubuntu 22.04 ships version 1.7.17 while the latest release may be significantly newer.

There is currently **no official APT/YUM/DNF repository** that tracks the latest release.
To install or upgrade to the latest version, follow the official instructions in [Download/Installation](#downloadinstallation).

MySQLTuner and Vagrant (Legacy)
--

> **Note:** The Vagrant-based test environment is considered legacy. For modern testing, use the Docker-based test suite via `make test` or `build/test_envs.sh`.

**Vagrant File** is stored in the Vagrant subdirectory.

## Setup Docker test environments

MySQLTuner includes a Docker-based test infrastructure for multi-version validation:

```bash
# Run targeted baseline containers (e.g., mysql84, mariadb114)
make test CONFIGS="mysql84 mariadb114"

# Run all supported database engines
make test-all

# Run against a specific running container
make test-container CONTAINER=my_db
```

**Supported test targets** (refer to [MariaDB support](mariadb_support.md) and [MySQL support](mysql_support.md) for the current compatibility matrix):

* MySQL 8.4, 9.7 (LTS), 8.0 (legacy supported) and 26.10 (short-term support)
* MariaDB 10.11, 11.4, 11.8, 12.3 (LTS) and 13.0 (short-term support)
* Percona Server 8.0

The supported cycles are defined once in `build/ci_matrix.json` (`lts`, `legacy_supported`, `short_term`) and propagated to `mysqltuner.pl` with `make sync_versions` (`make check_versions` verifies them in CI).

Contributions welcome
--

How to contribute using Pull Request ? Follow this guide : [Pull request creation](https://opensource.com/article/19/7/create-pull-request-github)

Simple steps to create a pull request
--

* Fork this Github project
* Clone it to your local system
* Make a new branch
* Make your changes
* Push it back to your repo
* Click the Compare & pull request button
* Click Create pull request to open a new pull request
