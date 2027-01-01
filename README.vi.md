[English](README.md) | [Français](README.fr.md) | [Italiano](README.it.md) | [Русский](README.ru.md) | [Tiếng Việt](README.vi.md) | [简体中文](README.zh-CN.md)

![MySQLTuner-perl](mtlogo2.png)

[![GitHub stars](https://img.shields.io/github/stars/major/MySQLTuner-perl?style=for-the-badge&logo=github)](https://github.com/major/MySQLTuner-perl)

[![Trạng thái dự án](https://opensource.box.com/badges/active.svg)](https://opensource.box.com/badges)
[![Phiên bản GitHub mới nhất](https://img.shields.io/github/v/release/jmrenouard/MySQLTuner-perl?style=flat-square&logo=github)](https://github.com/jmrenouard/MySQLTuner-perl/releases/latest)
[![Phiên bản Docker Image](https://img.shields.io/docker/v/jmrenouard/mysqltuner?sort=semver&style=flat-square&logo=docker&logoColor=white)](https://hub.docker.com/r/jmrenouard/mysqltuner)
[![Phiên bản MySQLTuner](https://img.shields.io/badge/version-2.9.5-blue.svg)](https://github.com/major/MySQLTuner-perl/releases/tag/v2.9.5)
[![Trạng thái kiểm thử](https://github.com/major/MySQLTuner-perl/actions/workflows/pull_request.yml/badge.svg)](https://github.com/major/MySQLTuner-perl/actions)
[![Thời gian trung bình giải quyết issue](https://isitmaintained.com/badge/resolution/major/MySQLTuner-perl.svg)](https://isitmaintained.com/project/major/MySQLTuner-perl "Thời gian trung bình giải quyết một issue")
[![Tỷ lệ issue còn mở](https://isitmaintained.com/badge/open/major/MySQLTuner-perl.svg)](https://isitmaintained.com/project/major/MySQLTuner-perl "Tỷ lệ issue vẫn đang mở")
[![Giấy phép GPL](https://badges.frapsoft.com/os/gpl/gpl.png?v=103)](https://opensource.org/licenses/GPL-3.0/)

**MySQLTuner** là một script viết bằng Perl cho phép bạn xem xét nhanh một bản cài đặt MySQL và điều chỉnh để tăng hiệu năng cũng như độ ổn định. Các biến cấu hình hiện tại và dữ liệu trạng thái được thu thập và trình bày ngắn gọn, kèm theo các gợi ý hiệu năng cơ bản.

**MySQLTuner** hỗ trợ ~1.100+ chỉ báo, KPI và khuyến nghị (bao gồm Điểm sức khỏe có trọng số, Lập kế hoạch dung lượng dự báo và Kiểm tra SSL/TLS) cho MySQL/MariaDB/Percona Server trong phiên bản mới nhất này.

**MySQLTuner** được bảo trì tích cực và hỗ trợ nhiều cấu hình như [Galera Cluster](https://galeracluster.com/), [TokuDB](https://www.percona.com/software/mysql-database/percona-tokudb), [Performance schema](https://github.com/mysql/mysql-sys), số liệu hệ điều hành Linux, [InnoDB](https://dev.mysql.com/doc/refman/5.7/en/innodb-storage-engine.html), [MyISAM](https://dev.mysql.com/doc/refman/5.7/en/myisam-storage-engine.html), [Aria](https://mariadb.com/docs/server/server-usage/storage-engines/aria/aria-storage-engine), ...

Bạn có thể tìm hiểu thêm chi tiết về các chỉ báo này tại đây:
[Mô tả các chỉ báo](https://github.com/major/MySQLTuner-perl/blob/master/INTERNALS.md).

![MysqlTuner](https://github.com/major/MySQLTuner-perl/blob/master/mysqltuner.png)

Liên kết hữu ích
==

* **Phát triển chủ động:** [https://github.com/major/MySQLTuner-perl](https://github.com/major/MySQLTuner-perl)
* **Bản phát hành/Tag:** [https://github.com/major/MySQLTuner-perl/tags](https://github.com/major/MySQLTuner-perl/tags)
* **Changelog:** [https://github.com/major/MySQLTuner-perl/blob/master/Changelog](https://github.com/major/MySQLTuner-perl/blob/master/Changelog)
* **Docker Images:** [https://hub.docker.com/repository/docker/jmrenouard/mysqltuner/tags](https://hub.docker.com/repository/docker/jmrenouard/mysqltuner/tags)
* **Tài liệu tham khảo hữu ích:** [Documentation/References](https://github.com/major/MySQLTuner-perl/blob/master/documentation/REFERENCES.md)
* **Hướng dẫn tích hợp AI Agent & MCP Server:** [Documentation/AI MCP Server Guide](https://github.com/major/MySQLTuner-perl/blob/master/documentation/mcp_ai_integration_guide.md) | [Guide Serveur MCP (FR)](https://github.com/major/MySQLTuner-perl/blob/master/documentation/mcp_ai_integration_guide.fr.md) | [AGENT.md](https://github.com/major/MySQLTuner-perl/blob/master/AGENT.md)
* **Báo cáo HTML tương tác (v2.9.0+):**
  * [Ví dụ báo cáo HTML E2E MariaDB 11.4](https://lightpath.fr/MySQLtuner_reports/MySQLTuner-v290_mariadb114/Schemadir/mysqltuner_report.html)
  * [Ví dụ báo cáo HTML E2E MySQL 8.4](https://lightpath.fr/MySQLtuner_reports/MySQLTuner-v290_mysql84/Schemadir/mysqltuner_report.html)
  * [Ví dụ báo cáo HTML E2E Percona 8.0](https://lightpath.fr/MySQLtuner_reports/MySQLTuner-v290_percona80/Schemadir/mysqltuner_report.html)

MySQLTuner cần bạn
===

**MySQLTuner** cần người đóng góp cho tài liệu, mã nguồn và phản hồi:

* Hãy tham gia cùng chúng tôi trên trình theo dõi issue tại [GitHub tracker](https://github.com/major/MySQLTuner-perl/issues).
* Hướng dẫn đóng góp có sẵn tại [Hướng dẫn đóng góp MySQLTuner](https://github.com/major/MySQLTuner-perl/blob/master/CONTRIBUTING.md)
* Hãy gắn sao cho **dự án MySQLTuner** tại [MySQLTuner Git Hub Project](https://github.com/major/MySQLTuner-perl/)
* Hỗ trợ có phí của LightPath tại đây: [jmrenouard@lightpath.fr](mailto:jmrenouard@lightpath.fr)
* Hỗ trợ có phí của Releem có tại đây: [Releem App](https://releem.com/)

### Nhà tài trợ

Quá trình phát triển chủ động được tài trợ bởi:

<p align="center">
  <a href="https://www.lightpath.fr">
    <img src="https://lightpath.fr/img/logo.png" alt="LightPath" width="200"/>
  </a>
</p>

Cảm ơn LightPath đã cung cấp tài nguyên (máy chủ phát triển, gói đăng ký AI, môi trường staging & các tính năng).

![Thống kê GitHub của jmrenouard](https://github-readme-stats.vercel.app/api?username=jmrenouard&show_icons=true&theme=radical)

[!["Buy Us A Coffee"](https://www.buymeacoffee.com/assets/img/custom_images/orange_img.png)](https://www.buymeacoffee.com/jmrenouard)

## Lịch sử sao (Star History)

[![Star History Chart](https://star-history.dera.page/svg?repos=major/MySQLTuner-perl&type=Date)](https://star-history.dera.page/#major/MySQLTuner-perl&Date)

Khả năng tương thích
====

Kết quả kiểm thử chỉ khả dụng cho các phiên bản LTS:

* MySQL (hỗ trợ đầy đủ)
* Percona Server (hỗ trợ đầy đủ)
* MariaDB (hỗ trợ đầy đủ)
* Galera replication (hỗ trợ đầy đủ)
* Percona XtraDB cluster (hỗ trợ đầy đủ)
* MySQL Replication (hỗ trợ một phần, không có môi trường kiểm thử)

Cảm ơn [endoflife.date](https://endoflife.date/)

* Tham khảo [Các phiên bản MariaDB được hỗ trợ](https://github.com/major/MySQLTuner-perl/blob/master/mariadb_support.md).
* Tham khảo [Các phiên bản MySQL được hỗ trợ](https://github.com/major/MySQLTuner-perl/blob/master/mysql_support.md).

***Hỗ trợ Windows ở mức một phần***

* Windows hiện đã được hỗ trợ
* Chạy thành công MySQLtuner trên WSL2 (Windows Subsystem for Linux)
* [https://docs.microsoft.com/en-us/windows/wsl/](https://docs.microsoft.com/en-us/windows/wsl/)

***CÁC MÔI TRƯỜNG CHƯA ĐƯỢC HỖ TRỢ - CẦN HỖ TRỢ THÊM***

***Trí tuệ nâng cao & Hệ sinh thái***

* **KPI Điểm sức khỏe có trọng số**: Đánh giá tổng thể sức khỏe cơ sở dữ liệu (0-100) dựa trên Hiệu năng (40 điểm), Bảo mật (30 điểm) và Khả năng phục hồi (30 điểm).
* **Cố vấn di chuyển LTS thông minh**: Nhận diện rủi ro khi nâng cấp lên các phiên bản LTS hiện đại (MySQL 8.4/9.0+, MariaDB 11.x), bao gồm các biến đã bị loại bỏ và các phương thức xác thực lỗi thời.
* **Lập kế hoạch dung lượng dự báo**: Phân tích khoảng trống bộ nhớ (đỉnh so với RAM+Swap khả dụng), dự báo tăng trưởng ổ đĩa và phát hiện AUTO_INCREMENT sắp chạm giá trị tối đa.
* **Tự động nhận diện đám mây**: Hỗ trợ gốc cho AWS RDS/Aurora, GCP Cloud SQL, Azure (Flexible/Managed) và DigitalOcean. Tự động phát hiện qua `@@version_comment` và các biến đặc thù của nhà cung cấp.
* **Tinh chỉnh theo hạ tầng**: Phát hiện loại lưu trữ SSD/NVMe so với HDD và kiến trúc ARM64/Graviton so với x86_64. Điều chỉnh khuyến nghị cho `innodb_flush_neighbors` và `innodb_io_capacity`.
* **Kiểm tra bảo mật SSL/TLS**: Kiểm tra mã hóa phiên, kiểm tra phiên bản TLS (cảnh báo với TLSv1.0/1.1), hết hạn chứng chỉ, bắt buộc `require_secure_transport` và kiểm tra SSL cho người dùng từ xa. Trạng thái TLS của máy chủ được phát hiện qua `have_ssl`, sau đó `Ssl_cipher`, rồi `performance_schema.tls_channel_status` (MySQL 8.4+ không còn cung cấp `have_ssl`).
* **Kiểm tra plugin xác thực**: Phát hiện các plugin không an toàn (`mysql_native_password`, `sha256_password`), chẩn đoán mức sẵn sàng cho MySQL 9.x và khuyến nghị `ed25519`/`unix_socket` cho MariaDB.
* **Mô hình hóa lược đồ & Quy ước đặt tên**: Phân tích toàn diện cấu trúc bảng (thiếu khóa chính, kiểu khóa thay thế, tuân thủ UTF-8, bảng không phải InnoDB), kiểm tra quy ước đặt tên (nhất quán snake_case/camelCase, phát hiện dạng số nhiều, tiền tố cột boolean/ngày) và phân tích khóa ngoại (cột `_id` không có ràng buộc, kiểu dữ liệu không khớp, kiểm tra CASCADE).
* **Mô hình hóa MySQL 8.0+ / MariaDB**: Khả năng đánh chỉ mục cột JSON (cột sinh ảo), chỉ mục ẩn, ràng buộc CHECK.
* **Công cụ tự sửa có hướng dẫn**: Tạo sẵn các câu lệnh SQL `SET GLOBAL` và khối cấu hình `[mysqld]` có thể áp dụng ngay từ các khuyến nghị điều chỉnh biến.
* **Phân tích xu hướng lịch sử**: Nạp đầu ra JSON từ các lần chạy trước qua `--compare-file` để theo dõi xu hướng QPS và tăng trưởng dữ liệu.
* **Tích hợp Sysbench**: Phân tích đầu ra sysbench cho các chỉ số QPS, TPS và độ trễ (Trung bình/95th/Tối đa) qua `--sysbench-file`.
* **Tích hợp log Container & Systemd**: Tự động phát hiện log từ Docker, Podman, Kubectl/Kubernetes và Systemd journal.
* **Hỗ trợ AI, Giao thức MCP & Skills**: Daemon máy chủ Model Context Protocol (MCP) JSON-RPC stdio gốc, các heuristic miền chuyên sâu trong `.agent/skills/` và đầu ra có cấu trúc `--agent-json` cho các công cụ AI client (Claude Desktop, Cursor, VS Code / Cline, Antigravity).

---

## 🤖 Tích hợp AI Agent, Model Context Protocol (MCP) & Kỹ năng (Skills)

MySQLTuner hỗ trợ gốc các quy trình Trí tuệ nhân tạo (AI) hiện đại, các DBA agent tự chủ và trợ lý lập trình (ví dụ: Antigravity IDE, Claude Desktop, Cursor IDE, VS Code / Cline và các framework LangChain/LlamaIndex).

Để xem tài liệu kỹ thuật đầy đủ, tham khảo [Hướng dẫn tích hợp AI & MCP](documentation/mcp_ai_integration_guide.md), [Guide Serveur MCP IA (FR)](documentation/mcp_ai_integration_guide.fr.md) và [AGENT.md](AGENT.md).

### Các chế độ hoạt động & khả năng

1. **Hệ thống con kỹ năng AI Agent (`.agent/skills/`)**:
   Các heuristic chẩn đoán được đóng gói sẵn với ngưỡng đánh giá toán học và hàng rào an toàn:
   - `analyze-buffer-pool`: Phân tích chuyên sâu kích thước InnoDB buffer pool, tỷ lệ trúng cache và ghi trang bẩn.
   - `detect-fragmented-tables`: Phát hiện tỷ lệ phân mảnh, tính dung lượng đĩa có thể thu hồi và lệnh chống phân mảnh trực tuyến.
   - `diagnose-replication-lag`: Chẩn đoán độ trễ replication, đồng bộ GTID và bão hòa worker song song.
   - `db-version-rift`: Xử lý khác biệt phiên bản giữa MySQL 5.5-8.4 và MariaDB 10.3-11.8.
   - `cli-execution-mastery`: Cờ kết nối an toàn, SSH tunnel và che giấu thông tin xác thực.
   - `isolated-test-guard`: Thực thi kiểm thử cô lập và chống thay đổi cây mã nguồn trong môi trường chroot/sbuild.
   - `legacy-perl-patterns`: Quy tắc tương thích ngược Perl 5.8+ và mẫu chuẩn chỉ dùng thư viện lõi.
   - `testing-orchestration`: Kiểm thử ba chế độ (`--verbose`, `--container`, `--dumpdir`), xác thực lab và tách nhỏ kiểm thử đơn vị.
   - `windows-powershell-metrics`: Trích xuất số liệu Windows qua PowerShell CIM với dự phòng WMIC và chặn lỗi nhiễu.

2. **Máy chủ Model Context Protocol (MCP)**:
   Một microservice nhẹ ([build/mcp_server.py](build/mcp_server.py) và [Dockerfile.mcp](Dockerfile.mcp)) giao tiếp qua I/O chuẩn (stdio) bằng JSON-RPC 2.0.
   - **Tài nguyên**: `mysqltuner://reports/latest.json`, `mysqltuner://reports/latest.html`
   - **Công cụ**: `get_latest_audit`, `run_audit`, `analyze_buffer_pool`, `diagnose_replication_lag`, `detect_fragmented_tables`, `apply_recommendation`, `rollback_recommendation`
   ```bash
   docker run -d \
     --name mysqltuner-mcp \
     -e DB_HOST=127.0.0.1 -e DB_USER=root -e DB_PASSWORD=secret \
     mysqltuner-mcp
   ```

3. **Telemetry CLI trực tiếp (`--agent-json`)**:
   Xuất JSON có cấu trúc không phụ thuộc thư viện ngoài, gồm các phát hiện, điểm tác động (`1`-`10`), mức rủi ro (`Low`, `Medium`, `High`, `Critical`), câu lệnh SQL `SET GLOBAL` thực thi được và baseline `rollback_statement` tính sẵn.
   ```bash
   perl mysqltuner.pl --agent-json --host 127.0.0.1 --user root --pass secret
   ```

---

***Các storage engine chưa được hỗ trợ: hoan nghênh PR***
--

* NDB chưa được hỗ trợ, hãy thoải mái tạo Pull Request
* Archive
* Spider
* ColummStore
* Connect

Những thành phần không còn được MySQL hoặc MariaDB bảo trì
--

* MyISAM đã quá cũ và không còn được phát triển
* RockDB không còn được bảo trì
* TokuDB không còn được bảo trì
* XtraDB không còn được bảo trì

* Hỗ trợ phát hiện lỗ hổng CVE từ [https://cve.mitre.org](https://cve.mitre.org)

***YÊU CẦU TỐI THIỂU***

* Perl 5.6 trở lên (cùng gói [perl-doc](https://metacpan.org/release/DAPM/perl-5.14.4/view/pod/perldoc.pod))
* Hệ điều hành dựa trên Unix/Linux (đã kiểm thử trên Linux, các biến thể BSD và Solaris)
* Quyền đọc không hạn chế đối với máy chủ MySQL (xem Quyền hạn bên dưới)

***QUYỀN HẠN***
--

Để chạy MySQLTuner với đầy đủ tính năng, cần các quyền sau:

**MySQL 8.0+**:

```sql
GRANT SELECT, PROCESS, SHOW DATABASES, EXECUTE, REPLICATION SLAVE, REPLICATION CLIENT, SHOW VIEW ON *.* TO 'mysqltuner'@'localhost';
```

**MariaDB 10.5+**:

```sql
GRANT SELECT, PROCESS, SHOW DATABASES, EXECUTE, BINLOG MONITOR, SHOW VIEW, REPLICATION MASTER ADMIN, REPLICA MONITOR ON *.* TO 'mysqltuner'@'localhost';
```

**Các phiên bản cũ**:

```sql
GRANT SELECT, PROCESS, EXECUTE, REPLICATION CLIENT, SHOW DATABASES, SHOW VIEW ON *.* TO 'mysqltuner'@'localhost';
```

Nên có quyền root hệ điều hành đối với MySQL < 5.1

***CẢNH BÁO***
--

Điều **quan trọng** là bạn phải hiểu đầy đủ từng thay đổi
mà bạn thực hiện trên máy chủ cơ sở dữ liệu MySQL. Nếu bạn không hiểu một số phần
trong đầu ra của script, hoặc không hiểu các khuyến nghị,
**bạn nên tham khảo** một DBA hoặc quản trị viên hệ thống có kiến thức
mà bạn tin tưởng. **Luôn** kiểm thử thay đổi trên môi trường staging, và
luôn nhớ rằng việc cải thiện ở một khía cạnh có thể **ảnh hưởng bất lợi**
đến MySQL ở những khía cạnh khác.

Điều **cũng rất quan trọng** là đợi ít nhất 24 giờ uptime để có kết quả chính xác. Thực tế, việc chạy
**mysqltuner** trên máy chủ mới khởi động lại là hoàn toàn vô ích.

**Hãy xem thêm phần FAQ bên dưới.**

Khuyến nghị bảo mật
--

Xin chào người dùng directadmin!
Chúng tôi phát hiện bạn chạy mysqltuner với thông tin đăng nhập của da_admin lấy từ `/usr/local/directadmin/conf/my.cnf`, điều này có thể dẫn tới lộ mật khẩu!
Đọc liên kết để biết thêm chi tiết [Issue #289](https://github.com/major/MySQLTuner-perl/issues/289).

MySQLTuner chính xác kiểm tra những gì ?
--

Tất cả các kiểm tra do **MySQLTuner** thực hiện được ghi lại trong tài liệu [MySQLTuner Internals](https://github.com/major/MySQLTuner-perl/blob/master/INTERNALS.md).

**MySQLTuner** phân tích các lĩnh vực sau:

* **Hệ thống & OS**: RAM, swap, cổng đang mở, tham số kernel, load average, điểm mount, card mạng
* **Phiên bản máy chủ**: phát hiện EOL, kiến trúc, khuyến nghị 64-bit
* **Log lỗi**: Tệp cục bộ, container Docker/Podman, Kubernetes pod, Systemd journal
* **Đám mây & Hạ tầng**: AWS RDS/Aurora, GCP, Azure, DigitalOcean; SSD/NVMe so với HDD; ARM64/x86_64
* **Storage Engines**: InnoDB (buffer pool, redo log, kích thước chunk), MyISAM, Aria, Galera, TokuDB, RocksDB
* **Bảo mật**: Người dùng ẩn danh, mật khẩu yếu, kiểm tra SSL/TLS, plugin xác thực, lỗ hổng CVE
* **Kết nối**: Tỷ lệ sử dụng, kết nối bị hủy, thread cache
* **Hiệu năng**: Sort/join/bảng tạm, bộ đệm toàn cục, query cache, truy vấn chậm, mức sử dụng bộ nhớ
* **Replication**: Trạng thái Source/Replica, độ trễ, GTID, semi-sync, multi-source
* **Performance Schema**: Top người dùng/host/câu lệnh, độ trễ IO, chờ khóa, chỉ mục không dùng, chỉ mục dư thừa
* **Mô hình hóa lược đồ**: Phân tích khóa chính, quy ước đặt tên, khóa ngoại, kiểu dữ liệu, tuân thủ UTF-8, khả năng đánh chỉ mục JSON
* **Dự báo**: Khoảng trống bộ nhớ, dự báo tăng trưởng ổ đĩa, dung lượng AUTO_INCREMENT
* **Điểm sức khỏe**: KPI có trọng số (0-100) tổng hợp các phát hiện về Hiệu năng, Bảo mật và Khả năng phục hồi

Tải về/Cài đặt
--

> **Lưu ý:** Gói của các bản phân phối Linux (ví dụ `apt install mysqltuner` trên Ubuntu/Debian, `yum`/`dnf` trên RHEL/CentOS/Fedora) thường cung cấp phiên bản MySQLTuner cũ hơn đáng kể. Không có kho lưu trữ chính thức do bản phân phối bảo trì nào theo kịp bản phát hành mới nhất. Để luôn có phiên bản mới nhất, hãy dùng một trong các phương pháp tải trực tiếp bên dưới.

Chọn một trong các phương pháp sau:

1) Tải script trực tiếp (cách đơn giản và ngắn nhất):

```bash
wget https://mysqltuner.pl/ -O mysqltuner.pl
wget https://raw.githubusercontent.com/major/MySQLTuner-perl/master/basic_passwords.txt -O basic_passwords.txt
wget https://raw.githubusercontent.com/major/MySQLTuner-perl/master/vulnerabilities.csv -O vulnerabilities.csv
```

2) Bạn có thể tải toàn bộ repository bằng `git clone` hoặc `git clone --depth 1 -b master` theo sau là URL clone ở trên.

```bash
git clone --depth 1 -b master https://github.com/major/MySQLTuner-perl.git
```

3) Trên Apple macOS, cài đặt qua [Homebrew](https://brew.sh/):

```bash
brew install mysqltuner
```

4) Nếu bạn đang ở trong **môi trường air-gapped** không có kết nối internet trực tiếp, hãy tải các tệp trên máy có truy cập internet (hoặc qua máy chủ proxy), rồi sao chép `mysqltuner.pl`, `basic_passwords.txt` và `vulnerabilities.csv` sang máy chủ đích.

5) Docker: Pull và chạy container Docker chính thức (các tag Docker Hub có tại [jmrenouard/mysqltuner tags](https://hub.docker.com/r/jmrenouard/mysqltuner/tags?name=latest)):

```bash
docker pull jmrenouard/mysqltuner:latest
# Thực thi cơ bản
docker run --rm -it jmrenouard/mysqltuner --host <database_host> --user <username> --pass <password>

# Lưu báo cáo được tạo (HTML/TXT) vào hệ thống tệp máy chủ host:
docker run --rm -it -v $(pwd)/results:/results jmrenouard/mysqltuner --host <database_host> --user <username> --pass <password>

# Mount tệp cấu hình / defaults tùy chỉnh:
docker run --rm -it -v $(pwd)/my.cnf:/defaults.cnf -v $(pwd)/results:/results jmrenouard/mysqltuner --host <database_host> --user <username> --pass <password>
```

### Vị trí các bản phát hành

* Ghi chú phát hành chính thức và lịch sử được lưu trong thư mục [releases/](releases/) của repository này (ví dụ: [releases/v2.9.5.md](releases/v2.9.5.md)).
* Các Git tag phát hành và tệp nén mã nguồn có thể tải xuống tại [GitHub Releases](https://github.com/major/MySQLTuner-perl/releases).

Cài đặt Sysschema tùy chọn cho MySQL 5.6
--

Sysschema được cài đặt mặc định trong MySQL 5.7 và MySQL 8 của Oracle.
Mặc định trên MySQL 5.6/5.7/8, performance schema được bật.
Với phiên bản MySQL 5.6 trước đây, bạn có thể làm theo lệnh sau để tạo database `sys` mới chứa các view rất hữu ích trên Performance schema:

Sysschema cho MySQL phiên bản cũ
--

```bash
curl "https://codeload.github.com/mysql/mysql-sys/zip/master" > sysschema.zip
# check zip file
unzip -l sysschema.zip
unzip sysschema.zip
cd mysql-sys-master
mysql -uroot -p < sys_56.sql
```

Thiết lập Performance schema
--

Mặc định, performance_schema được bật và sysschema được cài đặt trên phiên bản mới nhất.

Mặc định trên MariaDB, performance schema bị tắt (MariaDB<10.6).

Hãy cân nhắc kích hoạt performance schema trong tệp cấu hình `my.cnf` của bạn:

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

Cài đặt Sysschema cho MariaDB < 10.6
--

Sysschema không được cài sẵn trên MariaDB trước 10.6 [MariaDB sys](https://mariadb.com/kb/en/sys-schema/)

Bạn có thể làm theo lệnh sau để tạo database `sys` mới chứa một view hữu ích trên Performance schema:

```bash
curl "https://codeload.github.com/FromDual/mariadb-sys/zip/master" > mariadb-sys.zip
# check zip file
unzip -l mariadb-sys.zip
unzip mariadb-sys.zip
cd mariadb-sys-master/
mysql -u root -p < ./sys_10.sql
```

Lỗi & giải pháp khi cài đặt performance schema
--

ERROR 1054 (42S22) at line 78 in file: './views/p_s/metrics_56.sql': Unknown column 'STATUS' in 'field list'
--

Lỗi này có thể được bỏ qua an toàn
Hãy cân nhắc sử dụng phiên bản MySQL/MariaDB mới hơn để tránh lỗi này khi cài đặt sysschema

Ở các phiên bản gần đây, sysschema được cài đặt và tích hợp mặc định dưới dạng schema sys (SHOW DATABASES)

ERROR at line 21: Failed to open file './tables/sys_config_data_10.sql -- ported', error: 2
Hãy xem giải pháp #452 được cung cấp bởi @ericx
--

Sửa cấu hình sysctl (/etc/sysctl.conf)

--
Đây là thiết lập toàn hệ thống chứ không phải thiết lập của cơ sở dữ liệu: [Linux FS Kernel settings](https://www.kernel.org/doc/html/latest/admin-guide/sysctl/fs.html#id1)

Bạn có thể kiểm tra giá trị của nó bằng:

```bash
$ cat /proc/sys/fs/aio-*
65536
2305
```

Ví dụ, để đặt giá trị aio-max-nr, hãy thêm dòng sau vào tệp `/etc/sysctl.conf`:

```bash
fs.aio-max-nr = 1048576
```

Để kích hoạt thiết lập mới:

```bash
sysctl -p /etc/sysctl.conf
```

Cách dùng cụ thể
--

**Cách dùng:** Sử dụng tối thiểu trên máy cục bộ

```bash
perl mysqltuner.pl --host 127.0.0.1
```

Tất nhiên, bạn có thể thêm quyền thực thi (`chmod +x mysqltuner.pl`) để chạy trực tiếp mà không cần gọi Perl.

**Cách dùng:** Sử dụng tối thiểu từ xa

Ở các phiên bản trước, `--forcemem` phải được thiết lập thủ công để có thể chạy phân tích MySQLTuner

Từ bản 2.1.10, bộ nhớ và swap mặc định được đặt là 1Gb.

Nếu bạn muốn giá trị chính xác hơn theo máy chủ từ xa, hãy thoải mái đặt `--forcemem` và `--forceswap` bằng giá trị RAM thực tế

```bash
perl mysqltuner.pl --host targetDNS_IP --user admin_user --pass admin_password
```

**Cách dùng:** Bật tối đa thông tin đầu ra về MySQL/MariaDB mà không bật chế độ gỡ lỗi

```bash
perl mysqltuner.pl --verbose
perl mysqltuner.pl --buffers --dbstat --idxstat --sysstat --pfstat --tbstat
```

**Cách dùng:** Bật kiểm tra lỗ hổng CVE cho phiên bản MariaDB hoặc MySQL của bạn

```bash
perl mysqltuner.pl --cvefile=vulnerabilities.csv
```

**Cách dùng:** Ghi kết quả vào một tệp đồng thời vẫn hiển thị thông tin

```bash
perl mysqltuner.pl --outputfile /tmp/result_mysqltuner.txt
```

**Cách dùng:** Ghi kết quả vào một tệp **mà không xuất thông tin ra màn hình**

```bash
perl mysqltuner.pl --silent --outputfile /tmp/result_mysqltuner.txt
```

**Cách dùng:** Tạo tệp báo cáo HTML độc lập (tích hợp sẵn, không cần CPAN hay module ngoài)

```bash
perl mysqltuner.pl --reportfile=mysqltuner.html
```

**Cách dùng:** Kết xuất toàn bộ view của information_schema và sysschema thành tệp csv vào thư mục con results

```bash
perl mysqltuner.pl --verbose --dumpdir=./result
```

**Cách dùng:** Bật thông tin gỡ lỗi

```bash
perl mysqltuner.pl --debug
```

**Cách dùng:** Cập nhật MySQLTuner và các tệp dữ liệu (mật khẩu và cve) nếu cần

```bash
perl mysqltuner.pl --checkversion --updateversion
```

**Cách dùng:** Tích hợp kết quả hiệu năng Sysbench

```bash
perl mysqltuner.pl --sysbench-file=/path/to/sysbench_output.txt
```

**Cách dùng:** Phân tích xu hướng lịch sử (so sánh với lần chạy trước)

```bash
perl mysqltuner.pl --json --outputfile=run1.json
# ... một lúc sau ...
perl mysqltuner.pl --compare-file=run1.json
```

**Cách dùng:** Xuất một tệp Markdown cho mỗi schema (tài liệu hóa lược đồ)

```bash
perl mysqltuner.pl --verbose --schemadir=./schemas
```

**Cách dùng:** Kết xuất dữ liệu kèm giới hạn số dòng và nén gzip

```bash
perl mysqltuner.pl --verbose --dumpdir=./result --dump-limit=10000 --compress-dump
```

**Cách dùng:** Chế độ container (phân tích cơ sở dữ liệu chạy trong Docker)

```bash
perl mysqltuner.pl --verbose --container docker:mysql_container_name
```

**Cách dùng:** Phân tích cấu trúc bảng và quy ước đặt tên

```bash
perl mysqltuner.pl --structstat
```

**Cách dùng:** Lọc đầu ra (chỉ hiển thị vấn đề)

```bash
perl mysqltuner.pl --nogood --noinfo
```

**Cách dùng:** Đầu ra JSON (cho tự động hóa và pipeline báo cáo)

```bash
perl mysqltuner.pl --json --outputfile=report.json
perl mysqltuner.pl --prettyjson
```

**Cách dùng:** Chế độ máy chủ không chuyên dụng (shared hosting)

```bash
perl mysqltuner.pl --nondedicated
```

**Cách dùng:** Phân tích nhanh bằng cách bỏ qua quét khối lượng công việc của bảng (Issue #986)

```bash
perl mysqltuner.pl --skipworkload
```

**Cách dùng:** Schema khắc phục cho AI Agent (JSON có thể hành động)

```bash
perl mysqltuner.pl --agent-json --outputfile=remediation.json
```

**Cách dùng:** Sử dụng thông tin đăng nhập từ biến môi trường

```bash
export MYSQL_USER=mysqltuner
export MYSQL_PASS=secret
perl mysqltuner.pl --userenv=MYSQL_USER --passenv=MYSQL_PASS
```

**Cách dùng:** Sử dụng tệp defaults tùy chỉnh

```bash
perl mysqltuner.pl --defaults-file=/path/to/my.cnf
```

Để xem danh sách đầy đủ tất cả các tùy chọn khả dụng, chạy `perl mysqltuner.pl --help` hoặc tham khảo tài liệu [USAGE.md](USAGE.md).

Hỗ trợ đám mây
--

MySQLTuner hiện có hỗ trợ thử nghiệm cho các dịch vụ MySQL dựa trên đám mây.

* `--cloud`: Bật chế độ đám mây. Đây là cờ chung cho mọi nhà cung cấp đám mây.
* `--azure`: Bật hỗ trợ riêng cho Azure.
* `--ssh-host <hostname>`: SSH host cho các kết nối đám mây.
* `--ssh-user <username>`: Tên người dùng SSH cho các kết nối đám mây.
* `--ssh-password <password>`: Mật khẩu SSH cho các kết nối đám mây.
* `--ssh-identity-file <path>`: Đường dẫn tới tệp định danh SSH cho các kết nối đám mây.

Báo cáo HTML & Điểm sức khỏe có trọng số
--

MySQLTuner tính toán **KPI Điểm sức khỏe có trọng số** (đánh giá tổng thể sức khỏe cơ sở dữ liệu trên thang 0 đến 100) một cách động dựa trên ba hạng mục:

1. **Hiệu năng (tối đa 40 điểm)**: Đánh giá hiệu quả đọc của buffer pool, tỷ lệ bảng tạm trên đĩa, tỷ lệ trúng thread cache và mức sử dụng kết nối.
2. **Bảo mật (tối đa 30 điểm)**: Đánh giá cấu hình tài khoản người dùng, mật khẩu yếu (kiểm tra ngoại tuyến), mã hóa phiên SSL/TLS và việc sử dụng plugin xác thực.
3. **Khả năng phục hồi (tối đa 30 điểm)**: Đánh giá trạng thái và độ trễ replication, thiết lập log và các phát hiện mô hình hóa cơ sở dữ liệu.

**Tạo báo cáo HTML**

Bạn có thể tạo trực tiếp báo cáo HTML độc lập bằng:

```bash
perl mysqltuner.pl --reportfile=mysqltuner.html
```

Tính năng này được xây dựng gốc bằng Perl thuần và **không phụ thuộc thư viện ngoài** (không cần module CPAN hay gói Python). Báo cáo tạo ra cung cấp bảng điều khiển tương tác giao diện tối hiển thị:
- Đồng hồ đo Điểm sức khỏe tổng thể
- Phân tích chi tiết các chỉ số KPI (Hiệu năng, Bảo mật, Khả năng phục hồi)
- Danh sách khuyến nghị phân nhóm (Chung, Biến cần điều chỉnh, Mô hình hóa cơ sở dữ liệu, Bảo mật, Hệ thống)
- Log đầu ra console đầy đủ có thể thu gọn



FAQ
--

**Câu hỏi: Điều kiện tiên quyết để chạy MySQL tuner là gì ?**

Trước khi chạy MySQL tuner, bạn cần có những điều kiện sau:

* Bản cài đặt máy chủ MySQL
* Đã cài đặt Perl trên hệ thống của bạn
* Quyền truy cập quản trị vào máy chủ MySQL

**Câu hỏi: MySQL tuner có thể tự động thay đổi cấu hình của tôi không ?**

**Không.** MySQL tuner chỉ cung cấp các khuyến nghị. Nó không tự động thay đổi bất kỳ tệp cấu hình nào của bạn. Người dùng tự xem xét các gợi ý và triển khai khi cần.

**Câu hỏi: Tôi nên chạy MySQL tuner bao lâu một lần ?**

Bạn nên chạy MySQL tuner định kỳ, đặc biệt là sau những thay đổi đáng kể đối với máy chủ MySQL hoặc khối lượng công việc của nó.

Để có kết quả tối ưu, hãy chạy script sau khi máy chủ đã hoạt động ít nhất 24 giờ để thu thập đủ dữ liệu hiệu năng.

**Câu hỏi: Làm thế nào để diễn giải kết quả từ MySQL tuner ?**

MySQL tuner cung cấp đầu ra dưới dạng các gợi ý và cảnh báo.

Hãy xem xét từng khuyến nghị và cân nhắc áp dụng các thay đổi trong tệp cấu hình MySQL (thường là `my.cnf` hoặc `my.ini`).

Hãy thận trọng khi thay đổi và luôn sao lưu tệp cấu hình trước khi chỉnh sửa bất kỳ nội dung nào.

**Câu hỏi: MySQL tuner có thể gây hại cho cơ sở dữ liệu hoặc máy chủ của tôi không ?**

Mặc dù bản thân MySQL tuner không thực hiện thay đổi nào trên máy chủ, việc áp dụng mù quáng các khuyến nghị mà không hiểu tác động có thể gây ra sự cố.

Luôn bảo đảm bạn hiểu rõ hệ quả của từng gợi ý trước khi áp dụng lên máy chủ.

**Câu hỏi: MySQL tuner có hỗ trợ MariaDB và Percona Server không ?**

Có, MySQL tuner hỗ trợ MariaDB và Percona Server vì chúng là nhánh phái sinh của MySQL và chia sẻ kiến trúc tương đồng. Script cũng có thể phân tích và đưa ra khuyến nghị cho các hệ thống này.

**Câu hỏi: Tôi nên làm gì nếu cần trợ giúp về MySQL tuner hoặc có câu hỏi về các khuyến nghị ?**

Nếu bạn cần trợ giúp về MySQL tuner hoặc có thắc mắc về khuyến nghị của script, bạn có thể tham khảo tài liệu MySQL tuner, tìm lời khuyên trên các diễn đàn trực tuyến hoặc tham vấn chuyên gia MySQL.

Hãy thận trọng khi triển khai thay đổi để bảo đảm độ ổn định và hiệu năng máy chủ.

**Câu hỏi: MySQLTuner có sửa được máy chủ MySQL đang chậm của tôi không ?**

**Không.** MySQLTuner là một script chỉ đọc. Nó không ghi vào bất kỳ tệp cấu hình nào hay thay đổi trạng thái của daemon nào. Nó cung cấp cái nhìn tổng quan về hiệu năng máy chủ và đưa ra một số khuyến nghị cơ bản để bạn thực hiện sau khi chạy xong.

**Câu hỏi: Tôi có thể sa thải DBA của mình ngay bây giờ không?**

**MySQLTuner sẽ không thay thế DBA của bạn dưới bất kỳ hình thức nào.**

Nếu DBA của bạn liên tục chiếm chỗ đậu xe và lấy trộm bữa trưa của bạn trong tủ lạnh, thì bạn có thể cân nhắc - nhưng đó là quyết định của bạn.

**Câu hỏi: Làm thế nào để cấu hình MySQLTuner chạy tự động mà không hỏi thông tin đăng nhập?**

Script kiểm tra các tệp `~/.my.cnf`, thông tin đăng nhập Plesk và tài khoản root không mật khẩu. Nếu muốn script chạy tự động không có nhắc tương tác, hãy tạo tệp cấu hình `~/.my.cnf` trong thư mục home của bạn:

```ini
[client]
user=someusername
password=thatuserspassword
```

Sau khi tạo xong, hãy bảo đảm tệp thuộc sở hữu người dùng của bạn và quyền truy cập là `0600`. Điều này giúp ngăn những ánh mắt tò mò đọc được thông tin đăng nhập cơ sở dữ liệu trong điều kiện bình thường.

**Câu hỏi: Tôi gặp "ERROR 1524 (HY000): Plugin 'unix_socket' is not loaded" ngay cả khi đặt unix_socket=OFF. Cách khắc phục?**

Điều này xảy ra vì MariaDB client mặc định cố dùng plugin `unix_socket` khi không cung cấp user/mật khẩu.

* **Giải pháp 1 (Khuyến nghị):** Dùng tệp `~/.my.cnf` như mô tả ở trên để cung cấp thông tin đăng nhập tường minh.
* **Giải pháp 2:** Truyền trực tiếp thông tin đăng nhập: `perl mysqltuner.pl --user root --pass your_password`.

**Câu hỏi: Làm thế nào để bật lại xác thực `unix_socket` một cách an toàn?**

Nếu bạn quyết định dùng `unix_socket` (cho phép người dùng `root` hệ điều hành đăng nhập MariaDB `root` không mật khẩu), hãy làm theo các bước sau:

1. Bảo đảm plugin được bật trong `/etc/my.cnf`: `unix_socket=ON` (hoặc xóa `OFF`).
2. Trong MariaDB, đặt plugin xác thực cho người dùng root:

   ```sql
   ALTER USER 'root'@'localhost' IDENTIFIED VIA unix_socket;
   ```

3. Xác minh plugin `auth_socket` hoặc `unix_socket` đang ở trạng thái `ACTIVE` trong `SHOW PLUGINS`.

**Câu hỏi: Có cách nào khác để bảo mật thông tin đăng nhập trên các bản phân phối MySQL và MariaDB mới nhất không ?**

Bạn có thể sử dụng các tiện ích `mysql_config_editor`.

~~~bash
 $ mysql_config_editor set --login-path=client --user=someusername --password --host=localhost
 Enter password: ********
~~~

Sau đó, `~/.mylogin.cnf` sẽ được tạo với quyền truy cập phù hợp.

Để xem thông tin đăng nhập đã lưu, hãy dùng lệnh sau:

```bash
$mysql_config_editor print
[client]
user = someusername
password = *****
host = localhost
```

**Câu hỏi: Nó không hoạt động trên hệ điều hành của tôi! Nguyên nhân là gì?!**

Những trường hợp như vậy có thể xảy ra. Đây là các thông tin tôi cần từ bạn để điều tra sự cố:

* Hệ điều hành và phiên bản hệ điều hành
* Kiến trúc (x86, x86_64, IA64, Commodore 64)
* Phiên bản MySQL chính xác
* Nơi bạn lấy phiên bản MySQL (gói OS, mã nguồn, v.v.)
* Toàn văn thông báo lỗi
* Bản sao đầu ra của `SHOW VARIABLES` và `SHOW GLOBAL STATUS` (nếu có thể)

**Câu hỏi: Làm thế nào để thực hiện kiểm tra lỗ hổng CVE?**

* Tải vulnerabilities.csv từ repository này.
* dùng tùy chọn `--cvefile` để thực hiện kiểm tra CVE

**Câu hỏi: Làm thế nào để dùng mysqltuner từ một máy từ xa?**
Cảm ơn [@rolandomysqldba](https://dba.stackexchange.com/users/877/rolandomysqldba)

* Bạn vẫn cần kết nối tương tự như một mysql client:

Kết nối và xác thực

```
 --host <hostname> Kết nối tới máy từ xa để chạy kiểm tra (mặc định: localhost)
 --socket <socket> Dùng socket khác cho kết nối cục bộ
 --port <port>     Cổng dùng để kết nối (mặc định: 3306)
 --user <username> Tên người dùng để xác thực
 --pass <password> Mật khẩu để xác thực
 --defaults-file <path> tệp defaults chứa thông tin đăng nhập
```

* Khi đăng nhập thất bại, lỗi client thực tế sẽ được in ra (ví dụ `Client error: ERROR 2026 ... self-signed certificate`) kèm gợi ý TLS hoặc mạng; "invalid credentials" chỉ được báo cho lỗi xác thực (1045/1698).
* Lỗi với tùy chọn `--pass` hoặc `--login-path` tường minh sẽ dừng ngay lập tức (exit 1) mà không fallback sang phương thức đăng nhập khác (`debian.cnf`, defaults file, nhắc nhập).

Vì bạn đang dùng máy từ xa, hãy dùng các tham số để cung cấp giá trị từ hệ điều hành

```
 --forcemem <size>  Dung lượng RAM đã cài đặt (tính bằng megabyte hoặc kèm đơn vị, ví dụ 15G, 1024M)
 --forceswap <size> Dung lượng bộ nhớ swap đã cấu hình (tính bằng megabyte hoặc kèm đơn vị)
```

* Bạn có thể phải liên hệ SysAdmin từ xa để hỏi dung lượng RAM và swap hiện có

Nếu cơ sở dữ liệu có quá nhiều bảng, hoặc bảng rất lớn, hãy dùng tùy chọn này:

```
 --skipsize           Không liệt kê các bảng và kiểu/kích thước của chúng (mặc định: bật)
                      (Khuyến nghị cho máy chủ có nhiều bảng)
```

**Câu hỏi: Tôi có thể cài đặt dự án này bằng homebrew trên Apple Macintosh không?**

Có! `brew install mysqltuner` có thể được dùng để cài đặt ứng dụng này bằng [homebrew](https://brew.sh/) trên Apple Macintosh.

**Câu hỏi: Tôi đã cài MySQLTuner qua trình quản lý gói của bản phân phối Linux (apt/yum/dnf). Làm sao để có phiên bản mới nhất?**

Các bản phân phối Linux như Ubuntu, Debian, RHEL và CentOS thường cung cấp phiên bản MySQLTuner cũ hơn trong kho lưu trữ chính thức. Ví dụ, Ubuntu 22.04 đi kèm phiên bản 1.7.17 trong khi bản phát hành mới nhất có thể mới hơn đáng kể.

Hiện tại **không có kho APT/YUM/DNF chính thức nào** theo kịp bản phát hành mới nhất.
Để cài đặt hoặc nâng cấp lên phiên bản mới nhất, hãy làm theo hướng dẫn chính thức tại [Tải về/Cài đặt](#tải-vềcài-đặt).

MySQLTuner và Vagrant (Legacy)
--

> **Lưu ý:** Môi trường kiểm thử dựa trên Vagrant được xem là legacy. Để kiểm thử hiện đại, hãy sử dụng bộ kiểm thử dựa trên Docker qua `make test` hoặc `build/test_envs.sh`.

**Vagrant File** được lưu trong thư mục con Vagrant.

## Thiết lập môi trường kiểm thử Docker

MySQLTuner bao gồm hạ tầng kiểm thử dựa trên Docker để xác thực đa phiên bản:

```bash
# Chạy các container cơ sở cụ thể (ví dụ: mysql84, mariadb114)
make test CONFIGS="mysql84 mariadb114"

# Chạy tất cả các hệ quản trị cơ sở dữ liệu được hỗ trợ
make test-all

# Chạy trên một container đang chạy cụ thể
make test-container CONTAINER=my_db
```

**Các mục tiêu kiểm thử được hỗ trợ** (tham khảo [hỗ trợ MariaDB](mariadb_support.md) và [hỗ trợ MySQL](mysql_support.md) để xem ma trận tương thích hiện tại):

* MySQL 8.4, 9.7 (LTS), 8.0 (hỗ trợ kế thừa) và 26.10 (hỗ trợ ngắn hạn)
* MariaDB 10.11, 11.4, 11.8, 12.3 (LTS) và 13.0 (hỗ trợ ngắn hạn)
* Percona Server 8.0

Các chu kỳ được hỗ trợ được định nghĩa tại một nguồn duy nhất trong `build/ci_matrix.json` (`lts`, `legacy_supported`, `short_term`) và đồng bộ vào `mysqltuner.pl` bằng `make sync_versions` (`make check_versions` xác minh trong CI).

Hoan nghênh đóng góp
--

Làm thế nào để đóng góp bằng Pull Request ? Hãy làm theo hướng dẫn này : [Tạo pull request](https://opensource.com/article/19/7/create-pull-request-github)

Các bước đơn giản để tạo một pull request
--

* Fork dự án Github này
* Clone về hệ thống cục bộ của bạn
* Tạo một nhánh mới
* Thực hiện các thay đổi của bạn
* Push ngược lại về repo của bạn
* Nhấn nút Compare & pull request
* Nhấn Create pull request để mở một pull request mới
