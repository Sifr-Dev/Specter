<div align="center">

<p align="center"><img src="assets/brand/product.svg" alt="Specter" width="64" height="64"></p>

# Specter

```text
 ████ ████  █████  ████ █████ █████ ████
█     █   █ █     █       █   █     █   █
 ███  ████  ████  █       █   ████  ████
    █ █     █     █       █   █     █  █
████  █     █████  ████   █   █████ █   █
```

**أداة قياس زمن وصول TCP وزمن البايت الأول في HTTP، مكتوبة بـ C++17 وبلا أي اعتماديات خارجية.**

<p>
  <img alt="C++17" src="https://img.shields.io/badge/C%2B%2B-17-00599C?style=for-the-badge&logo=cplusplus&logoColor=white&labelColor=05070a">
  <img alt="BUILD: MAKE" src="https://img.shields.io/badge/BUILD-MAKE-c8cdd7?style=for-the-badge&labelColor=05070a">
  <img alt="الإصدار 0.1.1" src="https://img.shields.io/badge/VERSION-0.1.1-c8cdd7?style=for-the-badge&labelColor=05070a">
  <img alt="193 checks" src="https://img.shields.io/badge/CHECKS-193_PASSING-39c5cf?style=for-the-badge&labelColor=05070a">
  <img alt="License MIT" src="https://img.shields.io/badge/LICENSE-MIT-2ea043?style=for-the-badge&labelColor=05070a">
  <img alt="CI" src="https://github.com/Sifr-Dev/Specter/actions/workflows/ci.yml/badge.svg">
</p>

<p align="center"><a href="README.md">English</a> · <strong>العربية</strong></p>

</div>

<div dir="rtl" align="right">

يفتح Specter اتصال TCP واحدًا في كل مرة، ويقيس الزمن حتى يصبح الاتصال قائمًا، ومع `--http` يقيس الزمن حتى يصل أول بايت من استجابة الخادم لطلب `GET /`. وعلى مدى العيّنات يعرض الحد الأدنى والوسيط وp90 وp99 والأقصى والمتوسط، ويسمّي سبب فشل أي عيّنة: رفض الاتصال، أو تعذّر الوصول إلى الشبكة أو إلى المضيف، أو إعادة ضبط من الطرف الآخر، أو إغلاق منه، أو انتهاء المهلة.

الأداة تقيس إنشاء الاتصال لا تحميل صفحة. لا تُجري مصافحة TLS، ولا تُنزّل جسم الاستجابة، ولا تولّد حملًا، وأرقامها زمن جدار حول استدعاءات المقابس وليست طوابع زمنية للحزم.

## التثبيت

ابنِ من المصدر بأمرين. يكفي مترجم C++17 وأداة `make`، ولا تحتاج الأداة إلا إلى libc وواجهة مقابس POSIX:

```sh
git clone https://github.com/Sifr-Dev/Specter.git
cd Specter && make
```

ينتج البناء الملف `./specter`، ويطبع `./specter --version` السطر `specter 0.1.1`، وهو الإصدار الحالي. ويحمل كل إصدار موسوم أرشيفات جاهزة على صفحة [Releases](https://github.com/Sifr-Dev/Specter/releases):

| الأرشيف | المنصة | الربط |
|---|---|---|
| `specter-linux-x86_64.tar.gz` | لينكس x86_64 | ساكن |
| `specter-linux-aarch64.tar.gz` | لينكس aarch64 | ساكن |
| `specter-macos-arm64.tar.gz` | macOS بمعالج Apple | مكتبات النظام |
| `specter-macos-x86_64.tar.gz` | macOS بمعالج Intel | مكتبات النظام |

أرشيفات لينكس ملفات تنفيذية واحدة مربوطة ربطًا ساكنًا. ولا يدعم macOS ربطًا ساكنًا كاملًا، لذا ترتبط أرشيفاته بمكتبات النظام المرفقة مع النظام وحده. ويُرفق `SHA256SUMS` مع الإصدار نفسه.

## التشغيل

شغّل خادمًا محليًا ثم قِسه. هذا إخراج حقيقي للأمرين المعروضين:

```console
$ python3 -m http.server 8899 --bind 127.0.0.1 &
$ ./specter 127.0.0.1:8899 -n 20 --http
specter 127.0.0.1:8899  ok=20/20 connected=20 first_byte_ok=20
  connect      min 0.017 p50 0.021 p90 0.032 p99 0.058 max 0.058 mean 0.025 ms
  first_byte   min 0.053 p50 0.103 p90 0.129 p99 0.156 max 0.156 mean 0.098 ms
```

صف `connect` هو الزمن من استدعاء `connect()` حتى اتصال قائم. وصف `first_byte` هو الزمن من الاتصال القائم حتى أول بايت من الاستجابة بعد إرسال الطلب. الوحدة مللي ثانية، وعرض الجدول 78 عمودًا ليتسع في طرفية بعرض 80 عمودًا.

المنفذ إلزامي: `host:port` أو `[ipv6-address]:port`. ويُرفض اسم المضيف وحده برمز الخروج 2:

```console
$ ./specter 127.0.0.1
invalid target: 127.0.0.1
$ echo $?
2
```

تُطبع العيّنة الفاشلة على stderr مع المرحلة والسبب الذي أبلغ به النواة أو الطرف الآخر، ويبقى الملخص مطبوعًا في نهاية التشغيل:

```console
$ ./specter 127.0.0.1:9999 -n 3 --http
sample 1: connection refused
sample 2: connection refused
sample 3: connection refused
specter 127.0.0.1:9999  ok=0/3 connected=0 first_byte_ok=0
  connect      min 0.000 p50 0.000 p90 0.000 p99 0.000 max 0.000 mean 0.000 ms
  first_byte   min 0.000 p50 0.000 p90 0.000 p99 0.000 max 0.000 mean 0.000 ms
$ echo $?
1
```

اطلب JSON حين يحتاج السكربت إلى الأرقام بدل الجدول:

```console
$ ./specter 127.0.0.1:8899 -n 5 --http --json | jq -c .
{"target":"127.0.0.1:8899","count":5,"ok":5,"connected":5,"first_byte_ok":5,"connect":{"min":0.019,"p50":0.023,"p90":0.059,"p99":0.059,"max":0.059,"mean":0.030},"first_byte":{"min":0.078,"p50":0.097,"p90":0.119,"p99":0.119,"max":0.119,"mean":0.096}}
```

## الخيارات

```console
$ ./specter
usage: specter host:port [-n COUNT] [-t TIMEOUT_MS] [--http] [--json]
       specter [IPv6-address]:port ...
       specter --version
```

| الخيار | المعنى |
|---|---|
| `-n <عدد>` | عدد العيّنات، ومليون عيّنة كحد أقصى |
| `-t <مللي ثانية>` | مهلة كل عيّنة بالمللي ثانية، والافتراضي 2000 |
| `--http` | قياس زمن أول بايت من استجابة HTTP أيضًا |
| `--json` | طباعة JSON بدل الجدول |
| `--version` | طباعة `specter 0.1.1` والخروج |

## ما تقيسه

- زمن اتصال TCP لكل عيّنة، من استدعاء `connect()` حتى مقبس قابل للكتابة بلا خطأ معلّق.
- مع `--http`، الزمن من الاتصال القائم حتى أول بايت من الاستجابة، بما فيه زمن إرسال الطلب.
- إحصاءات كل مرحلة: الحد الأدنى وp50 وp90 وp99 والأقصى والمتوسط، بقاعدة أقرب ترتيب `round(q * (n - 1))` وبلا استيفاء.
- مرحلة الفشل وسببه لكل عيّنة لم تكتمل: رفض، أو تعذّر وصول، أو إعادة ضبط، أو إغلاق من الطرف الآخر، أو انتهاء المهلة.
- أهداف IPv4 وIPv6، باسم مضيف أو بعنوان حرفي.

## ما لا تقيسه

- **لا تقيس زمن مصافحة TLS.** لا تُجري الأداة مصافحة TLS إطلاقًا. على المنفذ 443 تستطيع قياس زمن اتصال TCP، لكن صف `first_byte` يقيس طلبًا نصيًا صريحًا أمام نقطة TLS، ولا يقول شيئًا عن المصافحة.
- **ليست مولّد حمل.** العيّنات متتابعة تمامًا. لا خيار للتزامن، ولا معدّل طلبات، ولا قياس إنتاجية، ولا طريقة لفتح اتصالات كثيرة في وقت واحد.
- **ليست عميل HTTP كاملًا.** الطلب ثابت: `GET /` بصيغة HTTP/1.0 مع `Connection: close`. لا طريقة أخرى ولا مسار آخر ولا ترويسات ولا تحويلات ولا جسم، ولا يُقرأ جسم الاستجابة إطلاقًا.
- **ليست قياسًا على مستوى الحزم.** الأزمنة تأتي من ساعة العملية حول استدعاءات المقابس، فتدخل في كل رقم: انتظار النواة، والجدولة، ودقة الساعة.
- **ليست مراقبًا مستمرًا.** التشغيل الواحد يقيس هدفًا واحدًا لعدد `-n` من العيّنات ثم ينتهي.

## الحدود

- هدف واحد في كل تشغيل، ولا تشغيلات متعددة الأهداف من ملف.
- يُحلّ DNS مرة واحدة عند البدء. ويُجرَّب العنوان التالي فقط إذا فشل الاتصال بالسابق، فلا يرى التشغيل تغيّرًا في DNS أثناء عمله.
- تشترك مراحل الاتصال والإرسال والاستقبال في عيّنة واحدة في مهلة مطلقة واحدة يحددها `-t`. المهلة تحكم العيّنة كلها لا كل مرحلة على حدة.
- `recv()` الذي يعيد صفرًا قبل أول بايت يعني إغلاق الطرف الآخر، لا انتهاء مهلة. ولا يُبلَّغ عن انتهاء المهلة إلا حين تنتهي المهلة فعليًا.
- النسب المئوية بأقرب ترتيب. لا مخطط تكراري، ولا إخراج CSV، ولا مجموعة نسب قابلة للضبط.
- تحتاج أداة التحقق إلى خوادم loopback مبنية على `fork`، لذا تستهدف Linux وmacOS. ولا تدعم Windows.
- ملف لينكس التنفيذي في الإصدار مربوط ربطًا ساكنًا. ويحل glibc أسماء المضيفين عبر وحدات NSS تُحمَّل وقت التشغيل، فإن لم تكن تلك الوحدات مطابقة لـ glibc المستخدم في البناء فمرّر عنوانًا رقميًا بدل اسم مضيف.
- أرقام loopback في هذا المستودع تقيس الأداة ومسار loopback في النواة، ولا تقول شيئًا عن زمن الشبكة الواسعة.

## رموز الخروج

| الرمز | المعنى |
|---|---|
| `0` | نجحت كل العيّنات. ومع `--http` وصل بايت في كل عيّنة. |
| `1` | فشلت عيّنة واحدة على الأقل، أو تعذّر حل اسم المضيف. |
| `2` | وسائط أو هدف غير صالح، قبل أي اتصال بالشبكة. |

## الاختبار

```sh
make
make test
make test-sanitize
```

```console
$ make test
193 checks, 0 failures

$ make test-sanitize
193 checks, 0 failures
```

تغطي الفحوص تحليل الأهداف والوسائط، وتهريب JSON، وتأطير طلب HTTP، وإحصاءات النسب المئوية، وتصنيف الأعطال. وتشغّل حالات التشخيص الملف التنفيذي نفسه عبر مقبس loopback أمام خادم تجريبي مبني على `fork`: إغلاق من الطرف الآخر، وإغلاق فوري برمز RST، واستجابة من بايت واحد، وطرف صامت يتجاوز المهلة. ويشغّل CI البناء والفحوص، ثم الفحوص نفسها تحت AddressSanitizer وUBSan. السجل في [docs/verification.md](docs/verification.md)، والتصميم في [docs/architecture.md](docs/architecture.md)، والحدود في [docs/limits.md](docs/limits.md). والنسخة العربية من هذه الصفحات في [docs/ar/](docs/ar/).

<p align="center"><picture><source media="(prefers-color-scheme: light)" srcset="assets/brand/lockup-horizontal-light.svg"><img src="assets/brand/lockup-horizontal-dark.svg" alt="Sifr" width="240"></picture><br><sub><a href="https://sifr.is-a.dev/p/specter/">Specter</a> · part of <a href="https://sifr.is-a.dev">Sifr</a> · <a href="assets/brand/README.md">Brand assets</a></sub></p>

## الترخيص

MIT، انظر [LICENSE](LICENSE). الحقوق (c) 2026 Mohamed Salahy.

</div>
