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

يُعد **MySQLTuner** نصًا برمجيًا (script) مكتوبًا بلغة Perl يتيح لك مراجعة تثبيت MySQL بسرعة وإجراء تعديلات لزيادة الأداء والاستقرار. ويجري استرجاع متغيرات التهيئة الحالية وبيانات الحالة وعرضها بصيغة موجزة مع بعض اقتراحات الأداء الأساسية.

يدعم **MySQLTuner** نحو 1,100 مؤشر أو أكثر ومؤشرات الأداء الرئيسية (KPIs) والتوصيات (بما فيها درجة الصحة الموزونة (Weighted Health Score) والتخطيط التنبئي للسعة (Predictive Capacity Planning) وتدقيق SSL/TLS) لخوادم MySQL/MariaDB/Percona Server في هذا الإصدار الأحدث.

يخضع **MySQLTuner** لصيانة نشطة، ويدعم العديد من التهيئات مثل [Galera Cluster](https://galeracluster.com/)، [TokuDB](https://www.percona.com/software/mysql-database/percona-tokudb)، [Performance schema](https://github.com/mysql/mysql-sys)، مقاييس نظام التشغيل Linux، [InnoDB](https://dev.mysql.com/doc/refman/5.7/en/innodb-storage-engine.html)، [MyISAM](https://dev.mysql.com/doc/refman/5.7/en/myisam-storage-engine.html)، [Aria](https://mariadb.com/docs/server/server-usage/storage-engines/aria/aria-storage-engine)، ...

يمكنك العثور على مزيد من التفاصيل حول هذه المؤشرات هنا:
[وصف المؤشرات](https://github.com/major/MySQLTuner-perl/blob/master/INTERNALS.md).

![MysqlTuner](https://github.com/major/MySQLTuner-perl/blob/master/mysqltuner.png)

روابط مفيدة
==

* **التطوير النشط:** [https://github.com/major/MySQLTuner-perl](https://github.com/major/MySQLTuner-perl)
* **الإصدارات والوسوم:** [https://github.com/major/MySQLTuner-perl/tags](https://github.com/major/MySQLTuner-perl/tags)
* **سجل التغييرات:** [https://github.com/major/MySQLTuner-perl/blob/master/Changelog](https://github.com/major/MySQLTuner-perl/blob/master/Changelog)
* **صور Docker:** [https://hub.docker.com/repository/docker/jmrenouard/mysqltuner/tags](https://hub.docker.com/repository/docker/jmrenouard/mysqltuner/tags)
* **مراجع مفيدة:** [التوثيق/المراجع](https://github.com/major/MySQLTuner-perl/blob/master/documentation/REFERENCES.md)
* **دليل التكامل مع وكلاء الذكاء الاصطناعي وخادم MCP:** [التوثيق/دليل خادم MCP للذكاء الاصطناعي](https://github.com/major/MySQLTuner-perl/blob/master/documentation/mcp_ai_integration_guide.md) | [دليل خادم MCP (بالفرنسية)](https://github.com/major/MySQLTuner-perl/blob/master/documentation/mcp_ai_integration_guide.fr.md) | [AGENT.md](https://github.com/major/MySQLTuner-perl/blob/master/AGENT.md)
* **تقارير HTML التفاعلية (الإصدار 2.9.0 وما بعده):**
  * [مثال على تقرير HTML لاختبار E2E على MariaDB 11.4](https://lightpath.fr/MySQLtuner_reports/MySQLTuner-v290_mariadb114/Schemadir/mysqltuner_report.html)
  * [مثال على تقرير HTML لاختبار E2E على MySQL 8.4](https://lightpath.fr/MySQLtuner_reports/MySQLTuner-v290_mysql84/Schemadir/mysqltuner_report.html)
  * [مثال على تقرير HTML لاختبار E2E على Percona 8.0](https://lightpath.fr/MySQLtuner_reports/MySQLTuner-v290_percona80/Schemadir/mysqltuner_report.html)

يحتاج MySQLTuner إليك
===

يحتاج **MySQLTuner** إلى مساهمين في التوثيق والكود والملاحظات:

* يرجى الانضمام إلينا في متتبع المشكلات (issue tracker) لدينا على [GitHub tracker](https://github.com/major/MySQLTuner-perl/issues).
* دليل المساهمة متاح عبر [دليل المساهمة في MySQLTuner](https://github.com/major/MySQLTuner-perl/blob/master/CONTRIBUTING.md)
* امنح **مشروع MySQLTuner** نجمة على [MySQLTuner Git Hub Project](https://github.com/major/MySQLTuner-perl/)
* الدعم المدفوع من LightPath متاح هنا: [jmrenouard@lightpath.fr](mailto:jmrenouard@lightpath.fr)
* الدعم المدفوع من Releem متاح هنا: [Releem App](https://releem.com/)

### الرعاة

يرعى التطوير النشط:

<p align="center">
  <a href="https://www.lightpath.fr">
    <img src="https://lightpath.fr/img/logo.png" alt="LightPath" width="200"/>
  </a>
</p>

شكرًا لشركة LightPath على توفير الموارد (خوادم التطوير واشتراكات الذكاء الاصطناعي وبيئات الاختبار المرحلي (staging) والميزات).

![إحصاءات GitHub الخاصة بـ jmrenouard](https://github-readme-stats.vercel.app/api?username=jmrenouard&show_icons=true&theme=radical)

[!["اشترِ لنا قهوة"](https://www.buymeacoffee.com/assets/img/custom_images/orange_img.png)](https://www.buymeacoffee.com/jmrenouard)

## تاريخ النجوم

[![مخطط تاريخ النجوم](https://star-history.dera.page/svg?repos=major/MySQLTuner-perl&type=Date)](https://star-history.dera.page/#major/MySQLTuner-perl&Date)

التوافق
====

نتائج الاختبار متاحة هنا لإصدارات الدعم طويل الأمد (LTS) فقط:

* دعم كامل لـ MySQL
* دعم كامل لـ Percona Server
* دعم كامل لـ MariaDB
* دعم كامل للنسخ المتماثل (replication) في Galera
* دعم كامل لعنقود (cluster) Percona XtraDB
* دعم جزئي للنسخ المتماثل في MySQL، دون بيئة اختبار

شكرًا لـ [endoflife.date](https://endoflife.date/)

* راجع [الإصدارات المدعومة من MariaDB](https://github.com/major/MySQLTuner-perl/blob/master/mariadb_support.md).
* راجع [الإصدارات المدعومة من MySQL](https://github.com/major/MySQLTuner-perl/blob/master/mysql_support.md).

***دعم Windows جزئي***

* نظام Windows مدعوم حاليًا
* تم تشغيل MySQLtuner بنجاح عبر WSL2 (Windows Subsystem Linux)
* [https://docs.microsoft.com/en-us/windows/wsl/](https://docs.microsoft.com/en-us/windows/wsl/)

***بيئات غير مدعومة - نحتاج إلى مساعدة في ذلك***

***الذكاء المتقدم والمنظومة***

* **مؤشر الأداء الرئيسي لدرجة الصحة الموزونة (Weighted Health Score KPI)**: تقييم شامل لصحة قاعدة البيانات (0-100) استنادًا إلى الأداء (40 نقطة) والأمان (30 نقطة) والمرونة (30 نقطة).
* **مستشار الترحيل الذكي إلى إصدارات LTS (Smart Migration LTS Advisor)**: تحديد المخاطر عند الترحيل إلى إصدارات LTS الحديثة (MySQL 8.4/9.0+&lrm; و MariaDB 11.x)، بما في ذلك المتغيرات المحذوفة وطرق المصادقة المهجورة.
* **التخطيط التنبئي للسعة (Predictive Capacity Planning)**: تحليل هامش الذاكرة المتاح (الذروة مقابل الذاكرة RAM وذاكرة التبديل Swap المتاحتين)، والتنبؤ بنمو القرص، واكتشاف اقتراب سعة AUTO_INCREMENT من قيمتها القصوى.
* **الاكتشاف التلقائي للسحابة (Cloud Autodiscovery)**: دعم أصلي لـ AWS RDS/Aurora و GCP Cloud SQL و Azure (Flexible/Managed) و DigitalOcean. والاكتشاف تلقائي عبر &lrm;`@@version_comment` والمتغيرات الخاصة بكل مزود.
* **الضبط المراعي للبنية التحتية (Infrastructure-Aware Tuning)**: اكتشاف أنواع التخزين SSD/NVMe مقابل HDD والبنى المعمارية ARM64/Graviton مقابل x86_64. وتُعدَّل التوصيات الخاصة بـ `innodb_flush_neighbors` و `innodb_io_capacity`.
* **تدقيق أمان SSL/TLS (SSL/TLS Security Audit)**: فحص تشفير الجلسات، وتدقيق إصدارات TLS (تحذير عند TLSv1.0/1.1)، وانتهاء صلاحية الشهادات، وفرض `require_secure_transport`، وفحوص SSL للمستخدمين البعيدين. تُكتشف حالة TLS في الخادم عبر `have_ssl`، ثم `Ssl_cipher`، ثم `performance_schema.tls_channel_status` (لم يعد MySQL 8.4+&lrm; يعرض `have_ssl`).
* **تدقيق إضافات المصادقة (Authentication Plugin Auditing)**: اكتشاف الإضافات غير الآمنة (`mysql_native_password` و `sha256_password`)، وتشخيصات الجاهزية لـ MySQL 9.x، وتوصيات MariaDB الخاصة بـ `ed25519`/`unix_socket`.
* **نمذجة المخطط واصطلاحات التسمية (Schema Modeling & Naming Conventions)**: تحليل شامل لبنية الجداول (المفاتيح الأساسية المفقودة، وأنواع المفاتيح البديلة، والتوافق مع UTF-8، والجداول غير InnoDB)، وتدقيق اصطلاحات التسمية (اتساق snake_case/camelCase، واكتشاف الجمع، وبادئات أعمدة القيم المنطقية والتواريخ)، وتحليل المفاتيح الخارجية (أعمدة &lrm;`_id` غير المقيّدة، وعدم تطابق الأنواع، وتدقيق CASCADE).
* **نمذجة MySQL 8.0+ / MariaDB**: قابلية فهرسة أعمدة JSON (الأعمدة المولّدة الافتراضية (virtual generated columns))، والفهارس غير المرئية، وقيود CHECK.
* **محرك الإصلاح التلقائي الموجَّه (Guided Auto-Fix Engine)**: توليد عبارات SQL من نوع `SET GLOBAL` وكتل تهيئة &lrm;`[mysqld]`&lrm; الجاهزة للتطبيق انطلاقًا من توصيات تعديل المتغيرات.
* **تحليل الاتجاهات التاريخية (Historical Trend Analysis)**: استيعاب مخرجات JSON من عمليات التشغيل السابقة عبر &lrm;`--compare-file` لتتبع اتجاهات QPS ونمو البيانات.
* **التكامل مع Sysbench (Sysbench Integration)**: تحليل مخرجات sysbench لاستخراج مقاييس QPS و TPS وزمن الاستجابة (المتوسط/المئين 95/الأقصى) عبر &lrm;`--sysbench-file`.
* **التكامل مع سجلات الحاويات و Systemd (Container & Systemd Log Integration)**: اكتشاف تلقائي للسجلات من Docker و Podman و Kubectl/Kubernetes وسجل Systemd (journal).
* **دعم الذكاء الاصطناعي وبروتوكول MCP والمهارات (AI, MCP Protocol & Skills Support)**: خادم أصلي يعمل في الخلفية (daemon) لبروتوكول سياق النموذج (Model Context Protocol - MCP) عبر JSON-RPC stdio، وقواعد استدلال متخصصة في المجالات ضمن &lrm;`.agent/skills/`&lrm;، ومخرجات منظّمة عبر &lrm;`--agent-json` لأدوات عملاء الذكاء الاصطناعي (Claude Desktop و Cursor و VS Code / Cline و Antigravity).

---

## 🤖 التكامل مع وكلاء الذكاء الاصطناعي وبروتوكول سياق النموذج (MCP) والمهارات

يدعم MySQLTuner بشكل أصلي سير العمل الحديث للذكاء الاصطناعي (AI) والوكلاء المستقلين لإدارة قواعد البيانات ومساعدي المطورين (مثل Antigravity IDE و Claude Desktop و Cursor IDE و VS Code / Cline وأطر LangChain/LlamaIndex).

للاطلاع على التوثيق التقني الكامل، راجع [دليل التكامل مع الذكاء الاصطناعي و MCP](documentation/mcp_ai_integration_guide.md)، و[دليل خادم MCP للذكاء الاصطناعي (بالفرنسية)](documentation/mcp_ai_integration_guide.fr.md)، و [AGENT.md](AGENT.md).

### أوضاع التشغيل والإمكانات

1. **النظام الفرعي لمهارات وكيل الذكاء الاصطناعي &lrm;(`.agent/skills/`)&lrm;**:
   قواعد استدلال تشخيصية معبأة مسبقًا بعتبات تقييم رياضية وضوابط أمان:
   - `analyze-buffer-pool`: <span dir="rtl">تحليل معمّق لحجم تجمّع المخزن المؤقت (buffer pool) في InnoDB ونسبة الإصابة وتفريغ الصفحات المعدَّلة (dirty pages).</span>
   - `detect-fragmented-tables`: <span dir="rtl">اكتشاف نسبة التجزئة، وحساب المساحة القابلة للاستعادة على القرص، وأوامر إلغاء التجزئة أثناء التشغيل.</span>
   - `diagnose-replication-lag`: <span dir="rtl">تشخيص زمن تأخر النسخ المتماثل ومزامنة GTID واكتظاظ عمليات المعالجة (workers).</span>
   - `db-version-rift`: <span dir="rtl">حل الفجوة بين إصدارات MySQL 5.5-8.4 وإصدارات MariaDB 10.3-11.8.</span>
   - `cli-execution-mastery`: <span dir="rtl">خيارات اتصال آمنة وأنفاق SSH وإخفاء بيانات الاعتماد.</span>
   - `isolated-test-guard`: <span dir="rtl">تنفيذ اختبارات معزولة تمامًا (hermetic) والحماية من تعديل الشجرة في بيئات chroot/sbuild.</span>
   - `legacy-perl-patterns`: <span dir="rtl">قواعد التوافق مع إصدارات Perl القديمة (5.8 وما بعده) وأنماط تعتمد على وحدات Perl الأساسية فقط.</span>
   - `testing-orchestration`: <span dir="rtl">الاختبار الثلاثي (&lrm;`--verbose` و &lrm;`--container` و &lrm;`--dumpdir`)، والتحقق في المختبر، وتفكيك اختبارات الوحدة.</span>
   - `windows-powershell-metrics`: <span dir="rtl">استخراج مقاييس PowerShell CIM مع بديل WMIC وكتم الأخطاء.</span>

2. **خادم بروتوكول سياق النموذج (Model Context Protocol - MCP)**:
   خدمة مصغّرة خفيفة (microservice) ([build/mcp_server.py](build/mcp_server.py) و [Dockerfile.mcp](Dockerfile.mcp)) تتواصل عبر الإدخال والإخراج القياسيين (stdio) باستخدام JSON-RPC 2.0.
   - **الموارد (Resources)**: `mysqltuner://reports/latest.json`، `mysqltuner://reports/latest.html`
   - **الأدوات (Tools)**: `get_latest_audit`، `run_audit`، `analyze_buffer_pool`، `diagnose_replication_lag`، `detect_fragmented_tables`، `apply_recommendation`، `rollback_recommendation`
   ```bash
   docker run -d \
     --name mysqltuner-mcp \
     -e DB_HOST=127.0.0.1 -e DB_USER=root -e DB_PASSWORD=secret \
     mysqltuner-mcp
   ```

3. **القياس عن بُعد المباشر عبر سطر الأوامر (&lrm;`--agent-json`)**:
   ينتج JSON منظّمًا بلا أي اعتماديات (dependencies) يتضمن النتائج ودرجات التأثير (`1`-`10`) ومستويات المخاطر (`Low` و `Medium` و `High` و `Critical`) وعبارات SQL القابلة للتنفيذ من نوع `SET GLOBAL` وخطوط أساس `rollback_statement` المحسوبة مسبقًا.
   ```bash
   perl mysqltuner.pl --agent-json --host 127.0.0.1 --user root --pass secret
   ```

---

***محركات التخزين غير المدعومة: نرحب بطلبات السحب (PRs)***
--

* محرك NDB غير مدعوم، ولا مانع من إنشاء طلب سحب (Pull Request)
* Archive
* Spider
* ColummStore
* Connect

مكونات من MySQL أو MariaDB لم تعد قيد الصيانة
--

* محرك MyISAM قديم جدًا ولم يعد نشطًا
* محرك RockDB لم يعد قيد الصيانة
* محرك TokuDB لم يعد قيد الصيانة
* محرك XtraDB لم يعد قيد الصيانة

* دعم اكتشاف ثغرات CVE من [https://cve.mitre.org](https://cve.mitre.org)

***الحد الأدنى من المتطلبات***

* إصدار Perl 5.6 أو أحدث (مع حزمة [perl-doc](https://metacpan.org/release/DAPM/perl-5.14.4/view/pod/perldoc.pod))
* نظام تشغيل قائم على Unix/Linux (جرى اختباره على Linux ومتفرعات BSD ومتفرعات Solaris)
* صلاحية قراءة غير مقيدة على خادم MySQL (انظر الصلاحيات أدناه)

***الصلاحيات***
--

لتشغيل MySQLTuner بكل ميزاته، يلزم منح الصلاحيات التالية:

**إصدارات MySQL 8.0 وما بعدها**:

```sql
GRANT SELECT, PROCESS, SHOW DATABASES, EXECUTE, REPLICATION SLAVE, REPLICATION CLIENT, SHOW VIEW ON *.* TO 'mysqltuner'@'localhost';
```

**إصدارات MariaDB 10.5 وما بعدها**:

```sql
GRANT SELECT, PROCESS, SHOW DATABASES, EXECUTE, BINLOG MONITOR, SHOW VIEW, REPLICATION MASTER ADMIN, REPLICA MONITOR ON *.* TO 'mysqltuner'@'localhost';
```

**الإصدارات القديمة**:

```sql
GRANT SELECT, PROCESS, EXECUTE, REPLICATION CLIENT, SHOW DATABASES, SHOW VIEW ON *.* TO 'mysqltuner'@'localhost';
```

يوصى بوصول root إلى نظام التشغيل عند استخدام إصدارات MySQL الأقدم من 5.1

***تحذير***
--

من **المهم** أن تفهم تمامًا كل تغيير
تجريه على خادم قاعدة بيانات MySQL.  وإذا لم تفهم أجزاء
من مخرجات النص البرمجي، أو لم تفهم التوصيات،
**فعليك استشارة** مسؤول قواعد بيانات (DBA) أو مسؤول نظام
ذي خبرة تثق به.  **واختبر دائمًا** تغييراتك في بيئات الاختبار المرحلي،
وتذكّر دائمًا أن التحسينات في جانب واحد قد **تؤثر سلبًا**
على MySQL في جوانب أخرى.

ومن **المهم أيضًا** الانتظار 24 ساعة على الأقل من وقت التشغيل للحصول على نتائج دقيقة. في الواقع، تشغيل
**mysqltuner** على خادم أُعيد تشغيله حديثًا عديم الفائدة تمامًا.

**راجع أيضًا قسم الأسئلة الشائعة (FAQ) أدناه.**

توصيات الأمان
--

مرحبًا بمستخدم directadmin!
اكتشفنا أنك تشغّل mysqltuner ببيانات اعتماد da_admin المأخوذة من &lrm;`/usr/local/directadmin/conf/my.cnf`، مما قد يؤدي إلى اكتشاف كلمة المرور!
اطّلع على الرابط لمزيد من التفاصيل: [المشكلة &lrm;#289](https://github.com/major/MySQLTuner-perl/issues/289).

ما الذي يفحصه MySQLTuner بالضبط؟
--

جميع الفحوص التي يجريها **MySQLTuner** موثّقة في توثيق [MySQLTuner Internals](https://github.com/major/MySQLTuner-perl/blob/master/INTERNALS.md).

يحلل **MySQLTuner** المجالات التالية:

* **النظام ونظام التشغيل**: الذاكرة (RAM)، ذاكرة التبديل (swap)، المنافذ المفتوحة، معاملات النواة، متوسط الحمل، نقاط التركيب، بطاقات الشبكة
* **إصدار الخادم**: اكتشاف انتهاء الدعم (EOL)، البنية المعمارية، توصيات 64 بت
* **سجلات الأخطاء**: الملفات المحلية، حاويات Docker/Podman، وحدات Pod في Kubernetes، سجل Systemd (journal)
* **السحابة والبنية التحتية**: AWS RDS/Aurora، GCP، Azure، DigitalOcean؛ SSD/NVMe مقابل HDD؛ ARM64/x86_64
* **محركات التخزين**: InnoDB (تجمّع المخزن المؤقت، سجل إعادة التنفيذ (redo log)، حجم الجزء (chunk size))، MyISAM، Aria، Galera، TokuDB، RocksDB
* **الأمان**: المستخدمون المجهولون، كلمات المرور الضعيفة، تدقيق SSL/TLS، إضافات المصادقة، ثغرات CVE
* **الاتصالات**: نسب الاستخدام المئوية، الاتصالات المجهضة، ذاكرة التخزين المؤقت لخيوط المعالجة
* **الأداء**: عمليات الفرز والربط والجداول المؤقتة، المخازن المؤقتة العامة، ذاكرة التخزين المؤقت للاستعلامات (query cache)، الاستعلامات البطيئة، استخدام الذاكرة
* **النسخ المتماثل**: حالة المصدر/النسخة المتماثلة (Source/Replica)، التأخر، GTID، النسخ شبه المتزامن (semi-sync)، المصادر المتعددة
* **مخطط الأداء (Performance Schema)**: أهم المستخدمين/المضيفين/العبارات، زمن استجابة الإدخال والإخراج، انتظارات الأقفال، الفهارس غير المستخدمة، الفهارس المكررة
* **نمذجة المخطط**: تحليل المفتاح الأساسي، اصطلاحات التسمية، المفاتيح الخارجية، أنواع البيانات، التوافق مع UTF-8، قابلية فهرسة JSON
* **التحليل التنبئي**: هامش الذاكرة المتاح، التنبؤ بنمو القرص، سعة AUTO_INCREMENT
* **درجة الصحة**: مؤشر أداء رئيسي موزون (0-100) يجمع نتائج الأداء والأمان والمرونة

التنزيل/التثبيت
--

> **ملاحظة:** غالبًا ما تتضمن حزم توزيعات Linux (مثل `apt install mysqltuner` على Ubuntu/Debian، أو `yum`/`dnf` على RHEL/CentOS/Fedora) إصدارًا أقدم بكثير من MySQLTuner. لا يوجد مستودع (repository) رسمي تديره التوزيعات يتتبع أحدث إصدار. وللحصول دائمًا على أحدث إصدار، استخدم إحدى طرق التنزيل المباشر أدناه.

اختر إحدى هذه الطرق:

1) تنزيل النص البرمجي مباشرةً (الطريقة الأبسط والأقصر):

```bash
wget https://mysqltuner.pl/ -O mysqltuner.pl
wget https://raw.githubusercontent.com/major/MySQLTuner-perl/master/basic_passwords.txt -O basic_passwords.txt
wget https://raw.githubusercontent.com/major/MySQLTuner-perl/master/vulnerabilities.csv -O vulnerabilities.csv
```

2) يمكنك تنزيل المستودع بالكامل باستخدام `git clone` أو `git clone --depth 1 -b master` متبوعًا بعنوان URL الخاص بالاستنساخ أعلاه.

```bash
git clone --depth 1 -b master https://github.com/major/MySQLTuner-perl.git
```

3) على نظام Apple macOS، ثبّت عبر [Homebrew](https://brew.sh/):

```bash
brew install mysqltuner
```

4) إذا كنت في **بيئة معزولة (air-gapped)** دون وصول مباشر إلى الإنترنت، فنزّل الملفات على جهاز يتصل بالإنترنت (أو عبر مضيف بروكسي (proxy))، ثم انسخ `mysqltuner.pl` و `basic_passwords.txt` و `vulnerabilities.csv` إلى الخادم الهدف.

5) عبر Docker: اسحب وشغّل حاوية Docker الرسمية (وسوم Docker hub متاحة على [jmrenouard/mysqltuner tags](https://hub.docker.com/r/jmrenouard/mysqltuner/tags?name=latest)):

```bash
docker pull jmrenouard/mysqltuner:latest
# Basic execution
docker run --rm -it jmrenouard/mysqltuner --host <database_host> --user <username> --pass <password>

# Save generated reports (HTML/TXT) to host filesystem:
docker run --rm -it -v $(pwd)/results:/results jmrenouard/mysqltuner --host <database_host> --user <username> --pass <password>

# Mount custom configuration / defaults file:
docker run --rm -it -v $(pwd)/my.cnf:/defaults.cnf -v $(pwd)/results:/results jmrenouard/mysqltuner --host <database_host> --user <username> --pass <password>
```

### موقع الإصدارات

* ملاحظات الإصدار الرسمية وسجل الإصدارات موثّقة في المجلد [releases/](releases/)&lrm; من هذا المستودع (مثل [releases/v2.9.5.md](releases/v2.9.5.md)).
* وسوم إصدارات Git وأرشيفات الكود المصدري القابلة للتنزيل (tarballs) متاحة على [GitHub Releases](https://github.com/major/MySQLTuner-perl/releases).

تثبيت Sysschema الاختياري لـ MySQL 5.6
--

يتم تثبيت Sysschema افتراضيًا في MySQL 5.7 و MySQL 8 من Oracle.
افتراضيًا، في MySQL 5.6/5.7/8، يكون مخطط الأداء (performance schema) مفعّلًا.
بالنسبة إلى الإصدار السابق MySQL 5.6، يمكنك اتباع هذا الأمر لإنشاء قاعدة بيانات جديدة باسم sys تحتوي على عروض (views) مفيدة جدًا لمخطط الأداء (Performance schema):

&rlm;Sysschema لإصدارات MySQL القديمة
--

```bash
curl "https://codeload.github.com/mysql/mysql-sys/zip/master" > sysschema.zip
# check zip file
unzip -l sysschema.zip
unzip sysschema.zip
cd mysql-sys-master
mysql -uroot -p < sys_56.sql
```

إعداد مخطط الأداء (Performance schema)
--

افتراضيًا، يكون performance_schema مفعّلًا ويكون sysschema مثبّتًا في أحدث إصدار.

افتراضيًا، في MariaDB، يكون مخطط الأداء معطّلًا (MariaDB<10.6).

فكّر في تفعيل مخطط الأداء عبر ملف التهيئة `my.cnf` لديك:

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

تثبيت Sysschema لإصدارات MariaDB الأقدم من 10.6
--

لا يتم تثبيت Sysschema افتراضيًا في MariaDB قبل الإصدار 10.6 [MariaDB sys](https://mariadb.com/kb/en/sys-schema/)

يمكنك اتباع هذا الأمر لإنشاء قاعدة بيانات جديدة باسم sys تحتوي على عرض (view) مفيد لمخطط الأداء:

```bash
curl "https://codeload.github.com/FromDual/mariadb-sys/zip/master" > mariadb-sys.zip
# check zip file
unzip -l mariadb-sys.zip
unzip mariadb-sys.zip
cd mariadb-sys-master/
mysql -u root -p < ./sys_10.sql
```

الأخطاء وحلولها عند تثبيت مخطط الأداء
--

الخطأ ERROR 1054 (42S22) at line 78 in file: './views/p_s/metrics_56.sql': Unknown column 'STATUS' in 'field list'&lrm;
--

يمكن تجاهل هذا الخطأ بأمان
فكّر في استخدام إصدار حديث من MySQL/MariaDB لتجنب هذا النوع من المشكلات أثناء تثبيت sysschema

في الإصدارات الحديثة، يتم تثبيت sysschema ودمجه افتراضيًا بوصفه المخطط sys (SHOW DATABASES)

الخطأ ERROR at line 21: Failed to open file './tables/sys_config_data_10.sql -- ported', error: 2
اطّلع على حل المشكلة &lrm;#452 الذي قدّمه &lrm;@ericx
--

إصلاح تهيئة sysctl (/etc/sysctl.conf)

--
هذا إعداد على مستوى النظام بأكمله وليس إعدادًا لقاعدة البيانات: [إعدادات نواة Linux الخاصة بنظام الملفات](https://www.kernel.org/doc/html/latest/admin-guide/sysctl/fs.html#id1)

يمكنك التحقق من قيمه عبر:

```bash
$ cat /proc/sys/fs/aio-*
65536
2305
```

أضف السطر التالي إلى ملف &lrm;`/etc/sysctl.conf` لتعيين قيمة aio-max-nr، على سبيل المثال:

```bash
fs.aio-max-nr = 1048576
```

لتفعيل الإعداد الجديد:

```bash
sysctl -p /etc/sysctl.conf
```

استخدامات محددة
--

**الاستخدام:** الحد الأدنى من الاستخدام محليًا

```bash
perl mysqltuner.pl --host 127.0.0.1
```

بالطبع، يمكنك إضافة بت التنفيذ (execute bit) (`chmod +x mysqltuner.pl`) لتتمكن من تشغيله دون استدعاء Perl مباشرةً.

**الاستخدام:** الحد الأدنى من الاستخدام عن بُعد

في الإصدارات السابقة، كان يجب تعيين &lrm;`--forcemem` يدويًا حتى يمكن تشغيل تحليل MySQLTuner

منذ الإصدار 2.1.10، تُحدَّد الذاكرة وذاكرة التبديل بمقدار 1Gb افتراضيًا.

إذا أردت قيمة أدق وفق خادمك البعيد، فيمكنك تعيين &lrm;`--forcemem` و &lrm;`--forceswap` إلى قيمة الذاكرة (RAM) الفعلية

```bash
perl mysqltuner.pl --host targetDNS_IP --user admin_user --pass admin_password
```

**الاستخدام:** تفعيل أقصى قدر من معلومات المخرجات حول MySQL/MariaDb دون تصحيح الأخطاء (debugging)

```bash
perl mysqltuner.pl --verbose
perl mysqltuner.pl --buffers --dbstat --idxstat --sysstat --pfstat --tbstat
```

**الاستخدام:** تفعيل فحص ثغرات CVE لإصدار MariaDB أو MySQL لديك

```bash
perl mysqltuner.pl --cvefile=vulnerabilities.csv
```

**الاستخدام:** كتابة النتيجة في ملف مع عرض المعلومات

```bash
perl mysqltuner.pl --outputfile /tmp/result_mysqltuner.txt
```

**الاستخدام:** كتابة النتيجة في ملف **دون عرض المعلومات**

```bash
perl mysqltuner.pl --silent --outputfile /tmp/result_mysqltuner.txt
```

**الاستخدام:** إنشاء ملف تقرير HTML مستقل (مدمج، لا يتطلب CPAN ولا أي وحدات خارجية)

```bash
perl mysqltuner.pl --reportfile=mysqltuner.html
```

**الاستخدام:** تفريغ جميع عروض information_schema و sysschema بصيغة ملف csv في المجلد الفرعي results

```bash
perl mysqltuner.pl --verbose --dumpdir=./result
```

**الاستخدام:** تفعيل معلومات تصحيح الأخطاء

```bash
perl mysqltuner.pl --debug
```

**الاستخدام:** تحديث MySQLTuner وملفات البيانات (كلمات المرور و cve) عند الحاجة

```bash
perl mysqltuner.pl --checkversion --updateversion
```

**الاستخدام:** دمج نتائج أداء Sysbench

```bash
perl mysqltuner.pl --sysbench-file=/path/to/sysbench_output.txt
```

**الاستخدام:** تحليل الاتجاهات التاريخية (المقارنة مع التشغيل السابق)

```bash
perl mysqltuner.pl --json --outputfile=run1.json
# ... some time later ...
perl mysqltuner.pl --compare-file=run1.json
```

**الاستخدام:** تصدير ملف Markdown واحد لكل مخطط (توثيق المخطط)

```bash
perl mysqltuner.pl --verbose --schemadir=./schemas
```

**الاستخدام:** تفريغ البيانات مع حد أقصى للصفوف وضغط gzip

```bash
perl mysqltuner.pl --verbose --dumpdir=./result --dump-limit=10000 --compress-dump
```

**الاستخدام:** وضع الحاوية (تحليل قاعدة بيانات تعمل داخل Docker)

```bash
perl mysqltuner.pl --verbose --container docker:mysql_container_name
```

**الاستخدام:** تحليل بنية الجداول واصطلاحات التسمية

```bash
perl mysqltuner.pl --structstat
```

**الاستخدام:** تصفية المخرجات (عرض المشكلات فقط)

```bash
perl mysqltuner.pl --nogood --noinfo
```

**الاستخدام:** مخرجات JSON (لمسارات الأتمتة وإعداد التقارير)

```bash
perl mysqltuner.pl --json --outputfile=report.json
perl mysqltuner.pl --prettyjson
```

**الاستخدام:** وضع الخادم غير المخصص (الاستضافة المشتركة)

```bash
perl mysqltuner.pl --nondedicated
```

**الاستخدام:** التحليل السريع بتجاوز عمليات فحص حمل عمل الجداول (المشكلة &lrm;#986)

```bash
perl mysqltuner.pl --skipworkload
```

**الاستخدام:** مخطط المعالجة الموجَّه لوكلاء الذكاء الاصطناعي (JSON قابل للتنفيذ)

```bash
perl mysqltuner.pl --agent-json --outputfile=remediation.json
```

**الاستخدام:** استخدام بيانات الاعتماد من متغيرات البيئة

```bash
export MYSQL_USER=mysqltuner
export MYSQL_PASS=secret
perl mysqltuner.pl --userenv=MYSQL_USER --passenv=MYSQL_PASS
```

**الاستخدام:** استخدام ملف إعدادات افتراضية مخصص

```bash
perl mysqltuner.pl --defaults-file=/path/to/my.cnf
```

للاطلاع على القائمة الكاملة بجميع الخيارات المتاحة، شغّل `perl mysqltuner.pl --help` أو راجع توثيق [USAGE.md](USAGE.md).

دعم السحابة
--

يتضمن MySQLTuner الآن دعمًا تجريبيًا لخدمات MySQL السحابية.

* الخيار &lrm;`--cloud`: تفعيل وضع السحابة. وهو خيار عام يصلح لأي مزود سحابي.
* الخيار &lrm;`--azure`: تفعيل الدعم الخاص بـ Azure.
* الخيار &lrm;`--ssh-host <hostname>`&lrm;: مضيف SSH لاتصالات السحابة.
* الخيار &lrm;`--ssh-user <username>`&lrm;: مستخدم SSH لاتصالات السحابة.
* الخيار &lrm;`--ssh-password <password>`&lrm;: كلمة مرور SSH لاتصالات السحابة.
* الخيار &lrm;`--ssh-identity-file <path>`&lrm;: مسار ملف هوية SSH لاتصالات السحابة.

تقرير HTML ودرجة الصحة الموزونة
--

يحسب MySQLTuner **مؤشر الأداء الرئيسي لدرجة الصحة الموزونة (Weighted Health Score KPI)** (تقييم شامل لصحة قاعدة البيانات على مقياس من 0 إلى 100) بشكل ديناميكي استنادًا إلى ثلاث فئات:

1. **الأداء (40 نقطة كحد أقصى)**: تقييم كفاءة قراءة تجمّع المخزن المؤقت، ونسبة الجداول المؤقتة على القرص، ومعدل إصابة ذاكرة التخزين المؤقت لخيوط المعالجة، واستخدام الاتصالات.
2. **الأمان (30 نقطة كحد أقصى)**: تقييم إعدادات حسابات المستخدمين، وكلمات المرور الضعيفة (تُفحص دون اتصال)، وتشفير جلسات SSL/TLS، واستخدام إضافات المصادقة.
3. **المرونة (30 نقطة كحد أقصى)**: تقييم حالة النسخ المتماثل والتأخر فيه، وإعدادات السجلات، ونتائج نمذجة قاعدة البيانات.

**إنشاء تقرير HTML**

يمكنك إنشاء تقرير HTML مستقل مباشرةً باستخدام:

```bash
perl mysqltuner.pl --reportfile=mysqltuner.html
```

هذه الميزة مدمجة ومكتوبة بلغة Perl الخالصة و**بلا أي اعتماديات خارجية** (لا حاجة إلى وحدات CPAN ولا إلى حزم Python). ويوفر التقرير المُنشأ لوحة تحكم (dashboard) تفاعلية بمظهر داكن تعرض:
- مقياس درجة الصحة الإجمالية
- تفصيل مقاييس مؤشرات الأداء الرئيسية (الأداء والأمان والمرونة)
- قوائم التوصيات المصنّفة (عامة، المتغيرات المطلوب تعديلها، نمذجة قاعدة البيانات، الأمان، النظام)
- سجل مخرجات وحدة التحكم (console) الكامل القابل للطي



الأسئلة الشائعة (FAQ)
--

**سؤال: ما المتطلبات المسبقة لتشغيل MySQL tuner؟**

قبل تشغيل MySQL tuner، يجب أن يتوفر لديك ما يلي:

* تثبيت خادم MySQL
* تثبيت Perl على نظامك
* وصول إداري إلى خادم MySQL لديك

**سؤال: هل يمكن لـ MySQL tuner إجراء تغييرات على تهيئتي تلقائيًا؟**

**لا.** يقدّم MySQL tuner توصيات فقط. فهو لا يجري أي تغييرات على ملفات التهيئة لديك تلقائيًا. ويعود إلى المستخدم مراجعة الاقتراحات وتطبيقها حسب الحاجة.

**سؤال: كم مرة ينبغي أن أشغّل MySQL tuner؟**

يوصى بتشغيل MySQL tuner بصورة دورية، خصوصًا بعد إجراء تغييرات جوهرية على خادم MySQL أو على حمل العمل (workload) فيه.

للحصول على أفضل النتائج، شغّل النص البرمجي بعد مرور 24 ساعة على الأقل على تشغيل الخادم لجمع بيانات أداء كافية.

**سؤال: كيف أفسّر نتائج MySQL tuner؟**

يقدّم MySQL tuner مخرجاته في صورة اقتراحات وتحذيرات.

راجع كل توصية وفكّر في تطبيق التغييرات في ملف تهيئة MySQL لديك (عادةً `my.cnf` أو `my.ini`).

كن حذرًا عند إجراء التغييرات، واحرص دائمًا على أخذ نسخة احتياطية من ملف التهيئة قبل إجراء أي تعديلات.

**سؤال: هل يمكن أن يسبب MySQL tuner ضررًا لقاعدة بياناتي أو خادمي؟**

على الرغم من أن MySQL tuner نفسه لن يجري أي تغييرات على خادمك، فإن تطبيق توصياته تطبيقًا أعمى دون فهم أثرها قد يتسبب في مشكلات.

احرص دائمًا على فهم تبعات كل اقتراح قبل تطبيقه على خادمك.

**سؤال: هل يدعم MySQL tuner كلًّا من MariaDB و Percona Server؟**

نعم، يدعم MySQL tuner كلًّا من MariaDB و Percona Server لأنهما مشتقان من MySQL ويتشاركان بنية متشابهة. ويمكن للنص البرمجي تحليل هذه الأنظمة وتقديم توصيات لها أيضًا.

**سؤال: ماذا أفعل إذا احتجت إلى مساعدة بشأن MySQL tuner أو كانت لدي أسئلة عن التوصيات؟**

إذا احتجت إلى مساعدة بشأن MySQL tuner أو كانت لديك أسئلة عن التوصيات التي يقدمها النص البرمجي، فيمكنك الرجوع إلى توثيق MySQL tuner، أو طلب المشورة من المنتديات عبر الإنترنت، أو استشارة خبير في MySQL.

كن حذرًا عند تطبيق التغييرات لضمان استقرار خادمك وأدائه.

**سؤال: هل سيصلح MySQLTuner خادم MySQL البطيء لدي؟**

**لا.**  MySQLTuner نص برمجي للقراءة فقط.  فهو لا يكتب في أي ملفات تهيئة ولا يغيّر حالة أي عمليات خلفية (daemons).  وسيمنحك نظرة عامة على أداء خادمك ويقدّم بعض التوصيات الأساسية للتحسينات التي يمكنك إجراؤها بعد انتهائه.

**سؤال: هل يمكنني فصل مسؤول قاعدة البيانات (DBA) الآن؟**

**لن يحل MySQLTuner محل مسؤول قاعدة البيانات لديك بأي شكل من الأشكال.**

إذا كان مسؤول قاعدة البيانات لديك يأخذ موقف سيارتك باستمرار ويسرق غداءك من الثلاجة، فقد ترغب في التفكير في ذلك - لكن القرار قرارك.

**سؤال: كيف يمكنني تهيئة MySQLTuner ليعمل تلقائيًا دون أن يطلب بيانات الاعتماد؟**

يبحث النص البرمجي عن ملفات &lrm;`~/.my.cnf` وبيانات اعتماد Plesk وتسجيلات دخول root بكلمة مرور فارغة. وإذا أردت أن يعمل النص البرمجي دون مراقبة ودون مطالبات تفاعلية، فأنشئ ملف التهيئة &lrm;`~/.my.cnf` في مجلدك الشخصي:

```ini
[client]
user=someusername
password=thatuserspassword
```

بعد إنشائه، تأكد من أنه مملوك لمستخدمك وأن صلاحيات الملف (mode) هي &lrm;`0600`.  ومن المفترض أن يمنع هذا الأعين المتطفلة من الحصول على بيانات تسجيل دخولك إلى قاعدة البيانات في الظروف العادية.

**سؤال: تظهر لي رسالة "ERROR 1524 (HY000): Plugin 'unix_socket' is not loaded" حتى مع unix_socket=OFF. كيف أصلح ذلك؟**

يحدث هذا لأن عميل MariaDB يحاول استخدام إضافة `unix_socket` افتراضيًا عند عدم تقديم مستخدم/كلمة مرور.

* **الحل 1 (موصى به):** استخدم ملف &lrm;`~/.my.cnf` كما هو موضح أعلاه لتقديم بيانات اعتماد صريحة.
* **الحل 2:** مرّر بيانات الاعتماد مباشرةً: `perl mysqltuner.pl --user root --pass your_password`.

**سؤال: كيف أعيد تفعيل مصادقة `unix_socket` بأمان؟**

إذا قررت استخدام `unix_socket` (الذي يتيح لمستخدم `root` في نظام التشغيل تسجيل الدخول إلى مستخدم `root` في MariaDB دون كلمة مرور)، فاتبع هذه الخطوات:

1. تأكد من تفعيل الإضافة في &lrm;`/etc/my.cnf`: `unix_socket=ON` (أو أزل `OFF`).
2. في MariaDB، عيّن إضافة المصادقة لمستخدم root:

   ```sql
   ALTER USER 'root'@'localhost' IDENTIFIED VIA unix_socket;
   ```

3. تحقق من أن إضافة `auth_socket` أو `unix_socket` في حالة `ACTIVE` ضمن `SHOW PLUGINS`.

**سؤال: هل توجد طريقة أخرى لتأمين بيانات الاعتماد في أحدث توزيعات MySQL و MariaDB؟**

يمكنك استخدام أدوات mysql_config_editor.

~~~bash
 $ mysql_config_editor set --login-path=client --user=someusername --password --host=localhost
 Enter password: ********
~~~

وبعد ذلك سيُنشأ الملف &lrm;`~/.mylogin.cnf` بصلاحيات الوصول المناسبة.

للحصول على معلومات عن بيانات الاعتماد المخزّنة، استخدم الأمر التالي:

```bash
$mysql_config_editor print
[client]
user = someusername
password = *****
host = localhost
```

**سؤال: لا يعمل على نظام التشغيل لدي! ما الأمر؟!**

هذه الأمور لا بد أن تحدث. وهذه هي التفاصيل التي أحتاج إليها منك للتحقيق في المشكلة:

* نظام التشغيل وإصداره
* البنية المعمارية (x86، x86_64، IA64، Commodore 64)
* إصدار MySQL بالضبط
* مصدر حصولك على إصدار MySQL (حزمة نظام التشغيل، الكود المصدري، إلخ)
* النص الكامل للخطأ
* نسخة من مخرجات `SHOW VARIABLES` و `SHOW GLOBAL STATUS` (إن أمكن)

**سؤال: كيف أجري فحوص ثغرات CVE؟**

* نزّل ملف vulnerabilities.csv من هذا المستودع.
* استخدم الخيار &lrm;`--cvefile` لإجراء فحوص CVE

**سؤال: كيف أستخدم mysqltuner من مضيف بعيد؟**
شكرًا لـ  &lrm;[@rolandomysqldba](https://dba.stackexchange.com/users/877/rolandomysqldba)

* سيظل عليك الاتصال كما يفعل عميل mysql:

الاتصال والمصادقة

```
 --host <hostname> Connect to a remote host to perform tests (default: localhost)
 --socket <socket> Use a different socket for a local connection
 --port <port>     Port to use for connection (default: 3306)
 --user <username> Username to use for authentication
 --pass <password> Password to use for authentication
 --defaults-file <path> defaults file for credentials
```

* عند فشل تسجيل الدخول، يُطبع خطأ العميل الفعلي (مثل `Client error: ERROR 2026 ... self-signed certificate`) مع تلميح عن TLS أو الشبكة؛ ولا يُبلَّغ عن "invalid credentials" إلا لأخطاء المصادقة (1045/1698).
* يؤدي الفشل مع بيانات اعتماد صريحة عبر &lrm;`--pass` أو &lrm;`--login-path` إلى التوقف فورًا (الخروج برمز 1) دون الرجوع إلى طرق تسجيل الدخول الأخرى (`debian.cnf`، ملف الإعدادات الافتراضية، طلب الإدخال).

بما أنك تستخدم مضيفًا بعيدًا، فاستخدم معاملات (parameters) لتوفير القيم من نظام التشغيل

```
 --forcemem <size>  Amount of RAM installed (in megabytes or with units, e.g. 15G, 1024M)
 --forceswap <size> Amount of swap memory configured (in megabytes or with units)
```

* قد تحتاج إلى التواصل مع مسؤول النظام (SysAdmin) في الجهة البعيدة لتسأله عن مقدار الذاكرة (RAM) وذاكرة التبديل (swap) المتوفرة لديك

إذا كانت قاعدة البيانات تحتوي على عدد كبير جدًا من الجداول، أو على جدول كبير جدًا، فاستخدم ما يلي:

```
 --skipsize           Don't enumerate tables and their types/sizes (default: on)
                      (Recommended for servers with many tables)
```

**سؤال: هل يمكنني تثبيت هذا المشروع باستخدام homebrew على Apple Macintosh؟**

نعم! يمكن استخدام `brew install mysqltuner` لتثبيت هذا التطبيق باستخدام [homebrew](https://brew.sh/) على Apple Macintosh.

**سؤال: قمت بتثبيت MySQLTuner عبر مدير الحزم في توزيعة Linux لدي (apt/yum/dnf). كيف أحصل على أحدث إصدار؟**

غالبًا ما تتضمن توزيعات Linux مثل Ubuntu و Debian و RHEL و CentOS إصدارًا أقدم من MySQLTuner في مستودعاتها الرسمية. فعلى سبيل المثال، يتضمن Ubuntu 22.04 الإصدار 1.7.17 بينما قد يكون أحدث إصدار أحدث منه بكثير.

لا يوجد حاليًا **مستودع APT/YUM/DNF رسمي** يتتبع أحدث إصدار.
لتثبيت أحدث إصدار أو الترقية إليه، اتبع التعليمات الرسمية في [التنزيل/التثبيت](#التنزيلالتثبيت).

&rlm;MySQLTuner و Vagrant (قديم)
--

> **ملاحظة:** تُعد بيئة الاختبار القائمة على Vagrant قديمة (legacy). وللاختبار الحديث، استخدم مجموعة الاختبارات القائمة على Docker عبر `make test` أو `build/test_envs.sh`.

يوجد **ملف Vagrant** في المجلد الفرعي Vagrant.

## إعداد بيئات اختبار Docker

يتضمن MySQLTuner بنية اختبار تحتية قائمة على Docker للتحقق من إصدارات متعددة:

```bash
# Run targeted baseline containers (e.g., mysql84, mariadb114)
make test CONFIGS="mysql84 mariadb114"

# Run all supported database engines
make test-all

# Run against a specific running container
make test-container CONTAINER=my_db
```

**أهداف الاختبار المدعومة** (راجع [دعم MariaDB](mariadb_support.md) و [دعم MySQL](mysql_support.md) لمصفوفة التوافق الحالية):

* إصدارات MySQL 8.4 و 9.7 (LTS) و 8.0 (قديم مدعوم) و 26.10 (دعم قصير الأمد)
* إصدارات MariaDB 10.11 و 11.4 و 11.8 و 12.3 (LTS) و 13.0 (دعم قصير الأمد)
* إصدار Percona Server 8.0

يتم تعريف الدورات المدعومة مرة واحدة في `build/ci_matrix.json` (`lts` و `legacy_supported` و `short_term`) ويتم نشرها إلى `mysqltuner.pl` باستخدام `make sync_versions` (ويتحقق منها `make check_versions` في CI).

المساهمات مرحب بها
--

كيف تساهم باستخدام طلب السحب (Pull Request)؟ اتبع هذا الدليل: [إنشاء طلب سحب](https://opensource.com/article/19/7/create-pull-request-github)

خطوات بسيطة لإنشاء طلب سحب
--

* أنشئ نسخة متفرعة (fork) من مشروع Github هذا
* استنسخه إلى نظامك المحلي
* أنشئ فرعًا جديدًا
* نفّذ تغييراتك
* ادفعه إلى مستودعك
* انقر على زر «Compare & pull request»
* انقر على «Create pull request» لفتح طلب سحب جديد
