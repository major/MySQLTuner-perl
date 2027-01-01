[English](README.md) | [Français](README.fr.md) | [Italiano](README.it.md) | [Русский](README.ru.md) | [Tiếng Việt](README.vi.md) | [简体中文](README.zh-CN.md)

![MySQLTuner-perl](mtlogo2.png)

[![GitHub 星标](https://img.shields.io/github/stars/major/MySQLTuner-perl?style=for-the-badge&logo=github)](https://github.com/major/MySQLTuner-perl)

[![项目状态](https://opensource.box.com/badges/active.svg)](https://opensource.box.com/badges)
[![GitHub 最新发布](https://img.shields.io/github/v/release/jmrenouard/MySQLTuner-perl?style=flat-square&logo=github)](https://github.com/jmrenouard/MySQLTuner-perl/releases/latest)
[![Docker 镜像版本](https://img.shields.io/docker/v/jmrenouard/mysqltuner?sort=semver&style=flat-square&logo=docker&logoColor=white)](https://hub.docker.com/r/jmrenouard/mysqltuner)
[![MySQLTuner 版本](https://img.shields.io/badge/version-2.9.5-blue.svg)](https://github.com/major/MySQLTuner-perl/releases/tag/v2.9.5)
[![测试状态](https://github.com/major/MySQLTuner-perl/actions/workflows/pull_request.yml/badge.svg)](https://github.com/major/MySQLTuner-perl/actions)
[![解决 issue 的平均时间](https://isitmaintained.com/badge/resolution/major/MySQLTuner-perl.svg)](https://isitmaintained.com/project/major/MySQLTuner-perl "解决 issue 的平均时间")
[![未关闭 issue 的比例](https://isitmaintained.com/badge/open/major/MySQLTuner-perl.svg)](https://isitmaintained.com/project/major/MySQLTuner-perl "仍未关闭的 issue 比例")
[![GPL 许可证](https://badges.frapsoft.com/os/gpl/gpl.png?v=103)](https://opensource.org/licenses/GPL-3.0/)

**MySQLTuner** 是一个用 Perl 编写的脚本，可让你快速检查 MySQL 安装情况并进行调整，以提升性能和稳定性。脚本会获取当前配置变量和状态数据，以简洁的格式呈现，并给出一些基本的性能建议。

**MySQLTuner** 在此最新版本中支持约 1,100+ 项指标、KPI 和建议（包括加权健康评分、预测性容量规划和 SSL/TLS 审计），适用于 MySQL/MariaDB/Percona Server。

**MySQLTuner** 正在积极维护，支持多种配置，例如 [Galera Cluster](https://galeracluster.com/)、[TokuDB](https://www.percona.com/software/mysql-database/percona-tokudb)、[Performance schema](https://github.com/mysql/mysql-sys)、Linux 操作系统指标、[InnoDB](https://dev.mysql.com/doc/refman/5.7/en/innodb-storage-engine.html)、[MyISAM](https://dev.mysql.com/doc/refman/5.7/en/myisam-storage-engine.html)、[Aria](https://mariadb.com/docs/server/server-usage/storage-engines/aria/aria-storage-engine)……

你可以在这里找到这些指标的更多详情：
[指标说明](https://github.com/major/MySQLTuner-perl/blob/master/INTERNALS.md)。

![MysqlTuner](https://github.com/major/MySQLTuner-perl/blob/master/mysqltuner.png)

实用链接
==

* **积极开发：** [https://github.com/major/MySQLTuner-perl](https://github.com/major/MySQLTuner-perl)
* **发布版本/标签：** [https://github.com/major/MySQLTuner-perl/tags](https://github.com/major/MySQLTuner-perl/tags)
* **更新日志：** [https://github.com/major/MySQLTuner-perl/blob/master/Changelog](https://github.com/major/MySQLTuner-perl/blob/master/Changelog)
* **Docker 镜像：** [https://hub.docker.com/repository/docker/jmrenouard/mysqltuner/tags](https://hub.docker.com/repository/docker/jmrenouard/mysqltuner/tags)
* **实用参考资料：** [文档/参考资料](https://github.com/major/MySQLTuner-perl/blob/master/documentation/REFERENCES.md)
* **AI Agent 与 MCP 服务器集成指南：** [文档/AI MCP 服务器指南](https://github.com/major/MySQLTuner-perl/blob/master/documentation/mcp_ai_integration_guide.md) | [MCP 服务器指南（法文）](https://github.com/major/MySQLTuner-perl/blob/master/documentation/mcp_ai_integration_guide.fr.md) | [AGENT.md](https://github.com/major/MySQLTuner-perl/blob/master/AGENT.md)
* **交互式 HTML 报告（v2.9.0+）：**
  * [MariaDB 11.4 端到端 HTML 报告示例](https://lightpath.fr/MySQLtuner_reports/MySQLTuner-v290_mariadb114/Schemadir/mysqltuner_report.html)
  * [MySQL 8.4 端到端 HTML 报告示例](https://lightpath.fr/MySQLtuner_reports/MySQLTuner-v290_mysql84/Schemadir/mysqltuner_report.html)
  * [Percona 8.0 端到端 HTML 报告示例](https://lightpath.fr/MySQLtuner_reports/MySQLTuner-v290_percona80/Schemadir/mysqltuner_report.html)

MySQLTuner 需要你
===

**MySQLTuner** 需要文档、代码和反馈方面的贡献者：

* 请加入我们的 issue 跟踪器：[GitHub 跟踪器](https://github.com/major/MySQLTuner-perl/issues)。
* 贡献指南请参阅 [MySQLTuner 贡献指南](https://github.com/major/MySQLTuner-perl/blob/master/CONTRIBUTING.md)
* 在 [MySQLTuner GitHub 项目](https://github.com/major/MySQLTuner-perl/) 上为 **MySQLTuner 项目** 点星
* LightPath 付费支持：[jmrenouard@lightpath.fr](mailto:jmrenouard@lightpath.fr)
* Releem 付费支持：[Releem App](https://releem.com/)

### 赞助商

积极开发由以下赞助商支持：

<p align="center">
  <a href="https://www.lightpath.fr">
    <img src="https://lightpath.fr/img/logo.png" alt="LightPath" width="200"/>
  </a>
</p>

感谢 LightPath 提供资源（开发服务器、AI 订阅、预发布环境及功能开发）。

![jmrenouard 的 GitHub 统计](https://github-readme-stats.vercel.app/api?username=jmrenouard&show_icons=true&theme=radical)

[!["Buy Us A Coffee"](https://www.buymeacoffee.com/assets/img/custom_images/orange_img.png)](https://www.buymeacoffee.com/jmrenouard)

## 星标历史

[![星标历史图表](https://star-history.dera.page/svg?repos=major/MySQLTuner-perl&type=Date)](https://star-history.dera.page/#major/MySQLTuner-perl&Date)

兼容性
====

测试结果（仅 LTS）可在此处查看：

* MySQL（完全支持）
* Percona Server（完全支持）
* MariaDB（完全支持）
* Galera 复制（完全支持）
* Percona XtraDB 集群（完全支持）
* MySQL 复制（部分支持，无测试环境）

感谢 [endoflife.date](https://endoflife.date/)

* 请参阅 [MariaDB 支持的版本](https://github.com/major/MySQLTuner-perl/blob/master/mariadb_support.md)。
* 请参阅 [MySQL 支持的版本](https://github.com/major/MySQLTuner-perl/blob/master/mysql_support.md)。

***Windows 支持不完整***

* 目前支持 Windows
* 已在 WSL2（Windows Subsystem for Linux）中成功运行 MySQLTuner
* [https://docs.microsoft.com/en-us/windows/wsl/](https://docs.microsoft.com/en-us/windows/wsl/)

***不受支持的环境——需要帮助***

***高级智能与生态系统***

* **加权健康评分 KPI**：基于性能（40 分）、安全（30 分）和韧性（30 分）对数据库整体健康状况进行评估（0-100）。
* **智能迁移 LTS 顾问**：识别迁移到现代 LTS 版本（MySQL 8.4/9.0+、MariaDB 11.x）时的风险，包括已移除的变量和已弃用的认证方式。
* **预测性容量规划**：内存余量分析（峰值与可用 RAM+Swap 对比）、磁盘增长预测，以及检测接近最大值的 AUTO_INCREMENT 容量。
* **云自动发现**：原生支持 AWS RDS/Aurora、GCP Cloud SQL、Azure（Flexible/Managed）和 DigitalOcean。通过 `@@version_comment` 和云厂商特有变量自动检测。
* **基础设施感知调优**：检测 SSD/NVMe 与 HDD 存储类型，以及 ARM64/Graviton 与 x86_64 架构。针对 `innodb_flush_neighbors` 和 `innodb_io_capacity` 调整建议。
* **SSL/TLS 安全审计**：会话加密检查、TLS 版本审计（对 TLSv1.0/1.1 发出警告）、证书过期检查、`require_secure_transport` 强制检查，以及远程用户 SSL 检查。服务器 TLS 状态依次通过 `have_ssl`、`Ssl_cipher`、`performance_schema.tls_channel_status` 检测（MySQL 8.4+ 不再暴露 `have_ssl`）。
* **认证插件审计**：检测不安全的插件（`mysql_native_password`、`sha256_password`），提供 MySQL 9.x 就绪性诊断，并给出 MariaDB `ed25519`/`unix_socket` 建议。
* **模式建模与命名约定**：全面的表结构分析（缺少主键、代理键类型、UTF-8 合规性、非 InnoDB 表）、命名约定审计（snake_case/camelCase 一致性、复数检测、布尔/日期列前缀）以及外键分析（未约束的 `_id` 列、类型不匹配、CASCADE 审计）。
* **MySQL 8.0+ / MariaDB 建模**：JSON 列可索引性（虚拟生成列）、不可见索引、CHECK 约束。
* **引导式自动修复引擎**：根据变量调整建议生成可直接应用的 `SET GLOBAL` SQL 语句和 `[mysqld]` 配置块。
* **历史趋势分析**：通过 `--compare-file` 读取先前运行的 JSON 输出，以跟踪 QPS 和数据增长趋势。
* **Sysbench 集成**：通过 `--sysbench-file` 解析 sysbench 输出中的 QPS、TPS 和延迟指标（平均/95 分位/最大值）。
* **容器与 Systemd 日志集成**：自动检测 Docker、Podman、Kubectl/Kubernetes 和 Systemd journal 日志。
* **AI、MCP 协议与技能支持**：原生 JSON-RPC stdio 模型上下文协议（MCP）服务器守护进程、`.agent/skills/` 中的领域专用启发式规则，以及面向 AI 客户端工具（Claude Desktop、Cursor、VS Code / Cline、Antigravity）的 `--agent-json` 结构化输出。

---

## 🤖 AI Agent、模型上下文协议（MCP）与技能集成

MySQLTuner 原生支持现代人工智能（AI）工作流、自主 DBA Agent 和开发者助手（例如 Antigravity IDE、Claude Desktop、Cursor IDE、VS Code / Cline，以及 LangChain/LlamaIndex 框架）。

完整技术文档请参阅 [AI 与 MCP 集成指南](documentation/mcp_ai_integration_guide.md)、[AI MCP 服务器指南（法文）](documentation/mcp_ai_integration_guide.fr.md) 和 [AGENT.md](AGENT.md)。

### 运行模式与能力

1. **AI Agent 技能子系统 (`.agent/skills/`)**：
   预打包的诊断启发式规则，带有数学评估阈值和安全护栏：
   - `analyze-buffer-pool`: 深入分析 InnoDB 缓冲池大小、命中率和脏页刷盘。
   - `detect-fragmented-tables`: 检测碎片率、计算可回收磁盘空间，并给出在线整理命令。
   - `diagnose-replication-lag`: 诊断复制延迟、GTID 同步和工作线程饱和情况。
   - `db-version-rift`: 解决 MySQL 5.5-8.4 与 MariaDB 10.3-11.8 之间的版本差异。
   - `cli-execution-mastery`: 安全的连接参数、SSH 隧道和凭据脱敏。
   - `isolated-test-guard`: 在 chroot/sbuild 环境中执行封闭式测试并防止目录树被修改。
   - `legacy-perl-patterns`: Perl 5.8+ 向后兼容规则和仅使用核心模块的模式。
   - `testing-orchestration`: 三方测试（`--verbose`、`--container`、`--dumpdir`）、实验环境验证和单元测试拆分。
   - `windows-powershell-metrics`: 使用 PowerShell CIM 提取指标，支持 WMIC 回退并抑制错误。

2. **模型上下文协议（MCP）服务器**：
   一个轻量级微服务（[build/mcp_server.py](build/mcp_server.py) 和 [Dockerfile.mcp](Dockerfile.mcp)），通过标准输入输出（stdio）使用 JSON-RPC 2.0 通信。
   - **资源**：`mysqltuner://reports/latest.json`、`mysqltuner://reports/latest.html`
   - **工具**：`get_latest_audit`、`run_audit`、`analyze_buffer_pool`、`diagnose_replication_lag`、`detect_fragmented_tables`、`apply_recommendation`、`rollback_recommendation`
   ```bash
   docker run -d \
     --name mysqltuner-mcp \
     -e DB_HOST=127.0.0.1 -e DB_USER=root -e DB_PASSWORD=secret \
     mysqltuner-mcp
   ```

3. **直接 CLI 遥测（`--agent-json`）**：
   输出零依赖的结构化 JSON，包含发现项、影响评分（`1`-`10`）、风险等级（`Low`、`Medium`、`High`、`Critical`）、可执行的 `SET GLOBAL` SQL 语句，以及预先计算好的 `rollback_statement` 基线。
   ```bash
   perl mysqltuner.pl --agent-json --host 127.0.0.1 --user root --pass secret
   ```

---

***不支持的存储引擎：欢迎提交 PR***
--

* 不支持 NDB，欢迎提交 Pull Request
* Archive
* Spider
* ColummStore
* Connect

来自 MySQL 或 MariaDB 的已停止维护内容
--

* MyISAM 过于陈旧，已不再活跃
* RockDB 已不再维护
* TokuDB 已不再维护
* XtraDB 已不再维护

* 支持从 [https://cve.mitre.org](https://cve.mitre.org) 检测 CVE 漏洞

***最低要求***

* Perl 5.6 或更高版本（需要 [perl-doc](https://metacpan.org/release/DAPM/perl-5.14.4/view/pod/perldoc.pod) 包）
* 基于 Unix/Linux 的操作系统（已在 Linux、BSD 变体和 Solaris 变体上测试）
* 对 MySQL 服务器拥有不受限制的读取权限（见下方权限说明）

***权限***
--

要使用 MySQLTuner 的全部功能，需要以下权限：

**MySQL 8.0+**：

```sql
GRANT SELECT, PROCESS, SHOW DATABASES, EXECUTE, REPLICATION SLAVE, REPLICATION CLIENT, SHOW VIEW ON *.* TO 'mysqltuner'@'localhost';
```

**MariaDB 10.5+**：

```sql
GRANT SELECT, PROCESS, SHOW DATABASES, EXECUTE, BINLOG MONITOR, SHOW VIEW, REPLICATION MASTER ADMIN, REPLICA MONITOR ON *.* TO 'mysqltuner'@'localhost';
```

**旧版本**：

```sql
GRANT SELECT, PROCESS, EXECUTE, REPLICATION CLIENT, SHOW DATABASES, SHOW VIEW ON *.* TO 'mysqltuner'@'localhost';
```

MySQL < 5.1 建议使用操作系统 root 访问权限

***警告***
--

你**必须**充分理解你对 MySQL 数据库服务器所做的每一项更改。
如果你不理解脚本输出中的某些部分，
或者不理解其中的建议，
**你应当咨询**一位你信任的资深 DBA 或系统管理员。
**始终**在预发布环境中测试你的更改，
并始终牢记，某一方面的改进可能会
**对 MySQL 的其他方面产生不利影响**。

**同样重要的是**，至少等待服务器运行 24 小时后才能获得准确结果。事实上，
在刚刚重启的服务器上运行 **mysqltuner** 完全无用。

**另外，请阅读下方的 FAQ 部分。**

安全建议
--

DirectAdmin 用户你好！
我们检测到你使用从 `/usr/local/directadmin/conf/my.cnf` 获取的 da_admin 凭据运行 mysqltuner，这可能导致密码泄露！
详情请阅读 [Issue #289](https://github.com/major/MySQLTuner-perl/issues/289)。

MySQLTuner 究竟检查什么？
--

**MySQLTuner** 执行的所有检查均记录在 [MySQLTuner Internals](https://github.com/major/MySQLTuner-perl/blob/master/INTERNALS.md) 文档中。

**MySQLTuner** 会分析以下方面：

* **系统与操作系统**：内存、交换分区、开放端口、内核参数、平均负载、挂载点、网卡
* **服务器版本**：生命周期终止（EOL）检测、架构、64 位建议
* **错误日志**：本地文件、Docker/Podman 容器、Kubernetes Pod、Systemd journal
* **云与基础设施**：AWS RDS/Aurora、GCP、Azure、DigitalOcean；SSD/NVMe 与 HDD；ARM64/x86_64
* **存储引擎**：InnoDB（缓冲池、重做日志、块大小）、MyISAM、Aria、Galera、TokuDB、RocksDB
* **安全**：匿名用户、弱密码、SSL/TLS 审计、认证插件、CVE 漏洞
* **连接**：使用率百分比、异常中断的连接、线程缓存
* **性能**：排序/连接/临时表、全局缓冲区、查询缓存、慢查询、内存使用
* **复制**：源/副本状态、延迟、GTID、半同步、多源
* **Performance Schema**：Top 用户/主机/语句、IO 延迟、锁等待、未使用索引、冗余索引
* **模式建模**：主键分析、命名约定、外键、数据类型、UTF-8 合规性、JSON 可索引性
* **预测**：内存余量、磁盘增长预测、AUTO_INCREMENT 容量
* **健康评分**：聚合性能、安全和韧性发现的加权 KPI（0-100）

下载/安装
--

> **注意：** Linux 发行版软件包（例如在 Ubuntu/Debian 上使用 `apt install mysqltuner`，在 RHEL/CentOS/Fedora 上使用 `yum`/`dnf`）通常附带明显更旧版本的 MySQLTuner。目前没有由发行版官方维护、跟踪最新版本的仓库。要始终获取最新版本，请使用下面任意一种直接下载方式。

请选择以下任意一种方式：

1) 直接下载脚本（最简单、最快捷的方式）：

```bash
wget https://mysqltuner.pl/ -O mysqltuner.pl
wget https://raw.githubusercontent.com/major/MySQLTuner-perl/master/basic_passwords.txt -O basic_passwords.txt
wget https://raw.githubusercontent.com/major/MySQLTuner-perl/master/vulnerabilities.csv -O vulnerabilities.csv
```

2) 你可以使用 `git clone` 或 `git clone --depth 1 -b master` 加上述克隆 URL 下载整个仓库。

```bash
git clone --depth 1 -b master https://github.com/major/MySQLTuner-perl.git
```

3) 在 Apple macOS 上，通过 [Homebrew](https://brew.sh/) 安装：

```bash
brew install mysqltuner
```

4) 如果你处于**隔离环境（air-gapped）**中且无法直接访问互联网，请先在可联网的机器（或通过代理主机）上下载文件，然后将 `mysqltuner.pl`、`basic_passwords.txt` 和 `vulnerabilities.csv` 复制到目标服务器。

5) Docker：拉取并运行官方 Docker 容器（Docker Hub 标签见 [jmrenouard/mysqltuner tags](https://hub.docker.com/r/jmrenouard/mysqltuner/tags?name=latest)）：

```bash
docker pull jmrenouard/mysqltuner:latest
# 基本执行
docker run --rm -it jmrenouard/mysqltuner --host <database_host> --user <username> --pass <password>

# 将生成的报告（HTML/TXT）保存到宿主机文件系统：
docker run --rm -it -v $(pwd)/results:/results jmrenouard/mysqltuner --host <database_host> --user <username> --pass <password>

# 挂载自定义配置文件 / defaults 文件：
docker run --rm -it -v $(pwd)/my.cnf:/defaults.cnf -v $(pwd)/results:/results jmrenouard/mysqltuner --host <database_host> --user <username> --pass <password>
```

### 发布版本位置

* 官方发布说明和历史记录记录在本仓库的 [releases/](releases/) 目录中（例如 [releases/v2.9.5.md](releases/v2.9.5.md)）。
* Git 发布标签和可下载的源码压缩包可在 [GitHub Releases](https://github.com/major/MySQLTuner-perl/releases) 获取。

MySQL 5.6 的可选 Sysschema 安装
--

在 Oracle 提供的 MySQL 5.7 和 MySQL 8 中，Sysschema 默认已安装。
在 MySQL 5.6/5.7/8 上，performance schema 默认启用。
对于较早的 MySQL 5.6 版本，你可以执行以下命令创建新的 sys 数据库，其中包含非常有用的 Performance schema 视图：

旧版 MySQL 的 Sysschema
--

```bash
curl "https://codeload.github.com/mysql/mysql-sys/zip/master" > sysschema.zip
# 检查 zip 文件
unzip -l sysschema.zip
unzip sysschema.zip
cd mysql-sys-master
mysql -uroot -p < sys_56.sql
```

Performance schema 设置
--

默认情况下，最新版本中 performance_schema 已启用且 sysschema 已安装。

默认情况下，在 MariaDB 上 performance schema 处于禁用状态（MariaDB<10.6）。

考虑在你的 `my.cnf` 配置文件中启用 performance schema：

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

MariaDB < 10.6 的 Sysschema 安装
--

在 10.6 之前的 MariaDB 中，Sysschema 默认未安装 [MariaDB sys](https://mariadb.com/kb/en/sys-schema/)

你可以执行以下命令创建新的 sys 数据库，其中包含有用的 Performance schema 视图：

```bash
curl "https://codeload.github.com/FromDual/mariadb-sys/zip/master" > mariadb-sys.zip
# 检查 zip 文件
unzip -l mariadb-sys.zip
unzip mariadb-sys.zip
cd mariadb-sys-master/
mysql -u root -p < ./sys_10.sql
```

Performance schema 安装错误与解决方案
--

ERROR 1054 (42S22) at line 78 in file: './views/p_s/metrics_56.sql': Unknown column 'STATUS' in 'field list'
--

此错误可以安全忽略
考虑使用较新的 MySQL/MariaDB 版本，以避免 sysschema 安装过程中出现此类问题

在较新版本中，sysschema 默认已安装并集成为 sys schema（SHOW DATABASES）

ERROR at line 21: Failed to open file './tables/sys_config_data_10.sql -- ported', error: 2
请查看 @ericx 给出的 #452 解决方案
--

修复 sysctl 配置（/etc/sysctl.conf）

--
这是系统级设置，不是数据库设置：[Linux FS 内核设置](https://www.kernel.org/doc/html/latest/admin-guide/sysctl/fs.html#id1)

你可以通过以下方式检查其值：

```bash
$ cat /proc/sys/fs/aio-*
65536
2305
```

例如，要设置 aio-max-nr 的值，请将以下行添加到 `/etc/sysctl.conf` 文件中：

```bash
fs.aio-max-nr = 1048576
```

要激活新设置：

```bash
sysctl -p /etc/sysctl.conf
```

具体用法
--

**用法：** 本地最小用法

```bash
perl mysqltuner.pl --host 127.0.0.1
```

当然，你也可以添加可执行位（`chmod +x mysqltuner.pl`），这样无需直接调用 Perl 即可执行。

**用法：** 远程最小用法

在之前的版本中，必须手动设置 `--forcemem` 才能运行 MySQLTuner 分析

从 2.1.10 开始，内存和交换分区默认定义为 1Gb。

如果你希望根据远程服务器获得更准确的值，可以将 `--forcemem` 和 `--forceswap` 设置为实际 RAM 值

```bash
perl mysqltuner.pl --host targetDNS_IP --user admin_user --pass admin_password
```

**用法：** 在不启用调试的情况下最大化 MySQL/MariaDB 输出信息

```bash
perl mysqltuner.pl --verbose
perl mysqltuner.pl --buffers --dbstat --idxstat --sysstat --pfstat --tbstat
```

**用法：** 为你的 MariaDB 或 MySQL 版本启用 CVE 漏洞检查

```bash
perl mysqltuner.pl --cvefile=vulnerabilities.csv
```

**用法：** 将结果写入文件并显示信息

```bash
perl mysqltuner.pl --outputfile /tmp/result_mysqltuner.txt
```

**用法：** 将结果写入文件但**不输出信息**

```bash
perl mysqltuner.pl --silent --outputfile /tmp/result_mysqltuner.txt
```

**用法：** 生成独立的 HTML 报告文件（内置，无需 CPAN 或外部模块）

```bash
perl mysqltuner.pl --reportfile=mysqltuner.html
```

**用法：** 将所有 information_schema 和 sysschema 视图导出为 csv 文件到 results 子目录

```bash
perl mysqltuner.pl --verbose --dumpdir=./result
```

**用法：** 启用调试信息

```bash
perl mysqltuner.pl --debug
```

**用法：** 如有需要，更新 MySQLTuner 和数据文件（密码和 cve）

```bash
perl mysqltuner.pl --checkversion --updateversion
```

**用法：** 集成 Sysbench 性能结果

```bash
perl mysqltuner.pl --sysbench-file=/path/to/sysbench_output.txt
```

**用法：** 历史趋势分析（与上一次运行对比）

```bash
perl mysqltuner.pl --json --outputfile=run1.json
# ……一段时间之后……
perl mysqltuner.pl --compare-file=run1.json
```

**用法：** 为每个 schema 导出一个 Markdown 文件（schema 文档）

```bash
perl mysqltuner.pl --verbose --schemadir=./schemas
```

**用法：** 带行数限制和 gzip 压缩的数据导出

```bash
perl mysqltuner.pl --verbose --dumpdir=./result --dump-limit=10000 --compress-dump
```

**用法：** 容器模式（分析运行在 Docker 中的数据库）

```bash
perl mysqltuner.pl --verbose --container docker:mysql_container_name
```

**用法：** 表结构与命名约定分析

```bash
perl mysqltuner.pl --structstat
```

**用法：** 过滤输出（仅显示问题）

```bash
perl mysqltuner.pl --nogood --noinfo
```

**用法：** JSON 输出（用于自动化和报表流水线）

```bash
perl mysqltuner.pl --json --outputfile=report.json
perl mysqltuner.pl --prettyjson
```

**用法：** 非专用服务器模式（共享主机）

```bash
perl mysqltuner.pl --nondedicated
```

**用法：** 跳过表工作负载扫描的快速分析（Issue #986）

```bash
perl mysqltuner.pl --skipworkload
```

**用法：** AI Agent 修复模式（可操作的 JSON）

```bash
perl mysqltuner.pl --agent-json --outputfile=remediation.json
```

**用法：** 使用环境变量中的凭据

```bash
export MYSQL_USER=mysqltuner
export MYSQL_PASS=secret
perl mysqltuner.pl --userenv=MYSQL_USER --passenv=MYSQL_PASS
```

**用法：** 使用自定义 defaults 文件

```bash
perl mysqltuner.pl --defaults-file=/path/to/my.cnf
```

要查看所有可用选项的完整列表，请运行 `perl mysqltuner.pl --help` 或参阅 [USAGE.md](USAGE.md) 文档。

云支持
--

MySQLTuner 现在对基于云的 MySQL 服务提供实验性支持。

* `--cloud`：启用云模式。这是适用于任何云厂商的通用标志。
* `--azure`：启用 Azure 专用支持。
* `--ssh-host <hostname>`：云连接使用的 SSH 主机。
* `--ssh-user <username>`：云连接使用的 SSH 用户。
* `--ssh-password <password>`：云连接使用的 SSH 密码。
* `--ssh-identity-file <path>`：云连接使用的 SSH 身份文件路径。

HTML 报告与加权健康评分
--

MySQLTuner 会根据以下三个类别动态计算**加权健康评分 KPI**（数据库整体健康状况评估，范围 0 到 100）：

1. **性能（最高 40 分）**：评估缓冲池读取效率、磁盘临时表比例、线程缓存命中率和连接利用率。
2. **安全（最高 30 分）**：评估用户账户配置、弱密码（离线检查）、SSL/TLS 会话加密和认证插件使用情况。
3. **韧性（最高 30 分）**：评估复制状态与延迟、日志设置以及数据库建模发现。

**生成 HTML 报告**

你可以直接使用以下命令生成独立的 HTML 报告：

```bash
perl mysqltuner.pl --reportfile=mysqltuner.html
```

此功能使用纯 Perl 原生构建，**零外部依赖**（不需要 CPAN 模块或 Python 包）。生成的报告提供一个交互式深色主题仪表板，显示：
- 整体健康评分仪表
- 详细的 KPI 指标分解（性能、安全、韧性）
- 分类建议列表（常规、待调整变量、数据库建模、安全、系统）
- 可折叠的完整控制台输出日志



常见问题（FAQ）
--

**问题：运行 MySQL tuner 的前提条件是什么？**

在运行 MySQL tuner 之前，你需要具备以下条件：

* 已安装 MySQL 服务器
* 系统中已安装 Perl
* 对 MySQL 服务器拥有管理访问权限

**问题：MySQL tuner 可以自动修改我的配置吗？**

**不可以。** MySQL tuner 只提供建议。它不会自动修改你的任何配置文件。用户需要自行审阅建议，并按需实施。

**问题：我应该多久运行一次 MySQL tuner？**

建议定期运行 MySQL tuner，尤其是在对 MySQL 服务器或其工作负载进行重大更改之后。

为获得最佳结果，请在服务器运行至少 24 小时后再运行脚本，以收集足够的性能数据。

**问题：我该如何解读 MySQL tuner 的结果？**

MySQL tuner 以建议和警告的形式提供输出。

请审阅每条建议，并考虑在 MySQL 配置文件（通常是 `my.cnf` 或 `my.ini`）中实施更改。

进行更改时要谨慎，并在做任何修改之前始终备份配置文件。

**问题：MySQL tuner 会对我的数据库或服务器造成危害吗？**

虽然 MySQL tuner 本身不会对你的服务器做任何更改，但在不了解影响的情况下盲目实施其建议可能会引发问题。

在将每条建议应用到服务器之前，请务必确保你理解其含义。

**问题：MySQL tuner 支持 MariaDB 和 Percona Server 吗？**

支持，MySQL tuner 支持 MariaDB 和 Percona Server，因为它们是 MySQL 的衍生版本，架构相似。脚本也可以分析这些系统并提供建议。

**问题：如果我需要 MySQL tuner 的帮助，或对建议有疑问，该怎么办？**

如果你需要 MySQL tuner 的帮助，或对脚本提供的建议有疑问，可以查阅 MySQL tuner 文档、在在线论坛寻求建议，或咨询 MySQL 专家。

在实施更改时要谨慎，以确保服务器的稳定性和性能。

**问题：MySQLTuner 能修复我运行缓慢的 MySQL 服务器吗？**

**不能。** MySQLTuner 是一个只读脚本。它不会写入任何配置文件，也不会更改任何守护进程的状态。它会概览服务器性能，并在完成后给出一些基本的改进建议。

**问题：我现在可以解雇我的 DBA 了吗？**

**MySQLTuner 绝不会以任何形式或方式取代你的 DBA。**

如果你的 DBA 总是占你的停车位、偷吃你冰箱里的午餐，那你或许可以考虑一下——但那是你自己的决定。

**问题：如何配置 MySQLTuner 自动运行而不提示输入凭据？**

脚本会检查 `~/.my.cnf` 文件、Plesk 凭据以及空密码的 root 登录。如果你希望脚本无人值守运行而不出现交互式提示，请在主目录中创建 `~/.my.cnf` 配置文件：

```ini
[client]
user=someusername
password=thatuserspassword
```

创建后，请确保它归你的用户所有，并且文件权限模式为 `0600`。在正常情况下，这应能防止他人窥探你的数据库登录凭据。

**问题：即使设置了 unix_socket=OFF，我仍然收到 "ERROR 1524 (HY000): Plugin 'unix_socket' is not loaded"。如何解决？**

出现这种情况是因为未提供用户名/密码时，MariaDB 客户端默认尝试使用 `unix_socket` 插件。

* **解决方案 1（推荐）：** 使用上文所述的 `~/.my.cnf` 文件提供明确的凭据。
* **解决方案 2：** 直接传入凭据：`perl mysqltuner.pl --user root --pass your_password`。

**问题：如何安全地重新启用 `unix_socket` 认证？**

如果你决定使用 `unix_socket`（允许操作系统 `root` 用户无需密码即可登录 MariaDB `root`），请按以下步骤操作：

1. 确保在 `/etc/my.cnf` 中启用该插件：`unix_socket=ON`（或移除 `OFF`）。
2. 在 MariaDB 中为 root 用户设置认证插件：

   ```sql
   ALTER USER 'root'@'localhost' IDENTIFIED VIA unix_socket;
   ```

3. 在 `SHOW PLUGINS` 中确认 `auth_socket` 或 `unix_socket` 插件为 `ACTIVE`。

**问题：在最新的 MySQL 和 MariaDB 发行版中，还有其他保护凭据的方法吗？**

你可以使用 mysql_config_editor 工具。

~~~bash
 $ mysql_config_editor set --login-path=client --user=someusername --password --host=localhost
 Enter password: ********
~~~

之后会创建 `~/.mylogin.cnf`，并赋予适当的访问权限。

要查看已存储凭据的信息，请使用以下命令：

```bash
$mysql_config_editor print
[client]
user = someusername
password = *****
host = localhost
```

**问题：我的操作系统上不能用！怎么回事？！**

这类情况在所难免。以下是我调查问题所需的详细信息：

* 操作系统及版本
* 架构（x86、x86_64、IA64、Commodore 64）
* 确切的 MySQL 版本
* 你的 MySQL 版本来源（操作系统软件包、源码等）
* 完整的错误文本
* `SHOW VARIABLES` 和 `SHOW GLOBAL STATUS` 输出副本（如果可能）

**问题：如何执行 CVE 漏洞检查？**

* 从本仓库下载 vulnerabilities.csv。
* 使用 `--cvefile` 选项执行 CVE 检查

**问题：如何从远程主机使用 mysqltuner？**
感谢 [@rolandomysqldba](https://dba.stackexchange.com/users/877/rolandomysqldba)

* 你仍然需要像 mysql 客户端一样连接：

连接与认证

```
 --host <hostname> Connect to a remote host to perform tests (default: localhost)
 --socket <socket> Use a different socket for a local connection
 --port <port>     Port to use for connection (default: 3306)
 --user <username> Username to use for authentication
 --pass <password> Password to use for authentication
 --defaults-file <path> defaults file for credentials
```

* 登录失败时，会打印真实的客户端错误（例如 `Client error: ERROR 2026 ... self-signed certificate`），并给出 TLS 或网络提示；只有认证错误（1045/1698）才会报告为 "invalid credentials"。
* 使用显式 `--pass` 或 `--login-path` 凭据失败时会立即停止（退出码 1），不会回退到其他登录方式（`debian.cnf`、defaults 文件、提示输入）。

由于你使用的是远程主机，请使用参数提供操作系统中的值

```
 --forcemem <size>  Amount of RAM installed (in megabytes or with units, e.g. 15G, 1024M)
 --forceswap <size> Amount of swap memory configured (in megabytes or with units)
```

* 你可能需要联系远程系统管理员，询问你有多少 RAM 和交换分区

如果数据库表太多或表非常大，请使用：

```
 --skipsize           Don't enumerate tables and their types/sizes (default: on)
                      (Recommended for servers with many tables)
```

**问题：我可以在 Apple Macintosh 上使用 homebrew 安装这个项目吗？**

可以！在 Apple Macintosh 上，可以使用 `brew install mysqltuner` 通过 [homebrew](https://brew.sh/) 安装此应用。

**问题：我是通过 Linux 发行版的包管理器（apt/yum/dnf）安装的 MySQLTuner。如何获取最新版本？**

Ubuntu、Debian、RHEL 和 CentOS 等 Linux 发行版通常在其官方仓库中提供较旧的 MySQLTuner 版本。例如，Ubuntu 22.04 提供的是 1.7.17 版本，而最新版本可能新得多。

目前**没有官方 APT/YUM/DNF 仓库**跟踪最新版本。
要安装或升级到最新版本，请按照 [下载/安装](#下载安装) 中的官方说明操作。

MySQLTuner 和 Vagrant（旧版）
--

> **注意：** 基于 Vagrant 的测试环境已被视为旧版。对于现代测试，请通过 `make test` 或 `build/test_envs.sh` 使用基于 Docker 的测试套件。

**Vagrant File** 存放在 Vagrant 子目录中。

## 搭建 Docker 测试环境

MySQLTuner 包含基于 Docker 的测试基础设施，用于多版本验证：

```bash
# 运行指定的基线容器（例如 mysql84、mariadb114）
make test CONFIGS="mysql84 mariadb114"

# 运行所有受支持的数据库引擎
make test-all

# 针对指定的运行中容器运行测试
make test-container CONTAINER=my_db
```

**受支持的测试目标**（当前兼容性矩阵请参阅 [MariaDB 支持](mariadb_support.md) 和 [MySQL 支持](mysql_support.md)）：

* MySQL 8.4、9.7（LTS）、8.0（旧版支持）和 26.10（短期支持）
* MariaDB 10.11、11.4、11.8、12.3（LTS）和 13.0（短期支持）
* Percona Server 8.0

受支持的生命周期在 `build/ci_matrix.json` 中统一定义（`lts`、`legacy_supported`、`short_term`），并通过 `make sync_versions` 同步到 `mysqltuner.pl`（`make check_versions` 在 CI 中验证它们）。

欢迎贡献
--

如何通过 Pull Request 贡献？请遵循本指南：[创建 Pull Request](https://opensource.com/article/19/7/create-pull-request-github)

创建 pull request 的简单步骤
--

* Fork 这个 GitHub 项目
* 将其克隆到本地系统
* 创建一个新分支
* 进行修改
* 推送回你的仓库
* 点击 Compare & pull request 按钮
* 点击 Create pull request 打开新的 pull request
