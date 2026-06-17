<div align="center">

<img src="assets/negative-mark.svg" alt="Negative" width="64">

<img src="assets/banner.svg" alt="Specter: قياس زمن TCP والبايت الأول في HTTP" width="100%">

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
  <img alt="193 checks" src="https://img.shields.io/badge/CHECKS-193_PASSING-39c5cf?style=for-the-badge&labelColor=05070a">
  <img alt="License MIT" src="https://img.shields.io/badge/LICENSE-MIT-2ea043?style=for-the-badge&labelColor=05070a">
  <img alt="CI" src="https://github.com/Sifr-Dev/Specter/actions/workflows/ci.yml/badge.svg">
</p>

<p align="center"><a href="README.md">English</a> · <strong>العربية</strong></p>

</div>

<div dir="rtl" align="right">

قِس سرعة استجابة الخادم. يفتح Specter اتصال TCP، ويرسل طلب HTTP اختياريًا، ثم
يعرض الحد الأدنى والوسيط وp90 وp99 والأقصى والمتوسط. ويخبرك كذلك لماذا فشلت عيّنة
ما: رُفض الاتصال، أو تعذّر الوصول، أو أُعيد ضبطه، أو أغلقه الطرف الآخر، أو انتهت
مهلته.

## التثبيت

لا توجد حزمة جاهزة بعد. ابنِه من المصدر بمترجم C++17 وأداة `make`:

```sh
git clone https://github.com/Sifr-Dev/Specter.git
cd Specter
make
```

الأمر هو `./specter`، ولا يحتاج إلا إلى libc ومقابس POSIX.

## شغّله

```console
$ python3 -m http.server 8899 --bind 127.0.0.1 &
$ ./specter 127.0.0.1:8899 -n 20 --http
specter 127.0.0.1:8899  ok=20/20 connected=20 first_byte_ok=20
  connect    min 0.020  p50 0.036  p90 0.048  p99 0.073  max 0.073  mean 0.037 ms
  first_byte min 0.374  p50 1.238  p90 2.075  p99 3.901  max 3.901  mean 1.431 ms
```

المنفذ إلزامي: `host:port` أو `[ipv6-address]:port`. ويُرفض اسم المضيف وحده برمز
الخروج 2:

```console
$ ./specter 127.0.0.1
invalid target: 127.0.0.1
$ echo $?
2
```

اطلب JSON حين يحتاج السكربت إلى الرقم بدل الجدول:

```console
$ ./specter 127.0.0.1:8899 -n 20 --http --json | jq .first_byte.p99
2.203
```

## الخيارات

```console
$ ./specter
usage: specter host:port [-n COUNT] [-t TIMEOUT_MS] [--http] [--json]
       specter [IPv6-address]:port ...
```

| الخيار | المعنى |
|---|---|
| `-n <عدد>` | عدد العيّنات، ومليون عيّنة كحد أقصى |
| `-t <مللي ثانية>` | مهلة كل عيّنة بالمللي ثانية، والافتراضي 2000 |
| `--http` | قياس زمن أول بايت من استجابة HTTP أيضًا |
| `--json` | طباعة JSON بدل الجدول |

ماذا يقيس: زمن اتصال TCP لكل عيّنة، ومع `--http` زمن أول بايت من استجابة طلب
`GET /` ثابت بصيغة HTTP/1.0 مع `Connection: close`. وتُحَلّ أسماء المضيفين مرة
واحدة في كل تشغيل، ويعمل IPv4 وIPv6.

رموز الخروج: غير صفري إذا فشلت أي عيّنة، حتى لا يخلط السكربت بين اتصال ناجح وطلب
مكتمل. والوسائط الخاطئة تنتهي بالرمز 2 قبل أي اتصال بالشبكة.

```console
$ ./specter 127.0.0.1:9999 -n 3 --http
sample 1: connection refused
sample 2: connection refused
sample 3: connection refused
specter 127.0.0.1:9999  ok=0/3 connected=0 first_byte_ok=0
  connect    min 0.000  p50 0.000  p90 0.000  p99 0.000  max 0.000  mean 0.000 ms
  first_byte min 0.000  p50 0.000  p90 0.000  p99 0.000  max 0.000  mean 0.000 ms
$ echo $?
1
```

## الحدود

- هدف واحد في كل تشغيل، ولا عيّنات متزامنة.
- HTTP هو `GET /` عبر HTTP/1.0 فقط. لا TLS ولا طرق أخرى ولا ترويسات مخصصة.
- الأزمنة تُقاس بساعة الجدار حول استدعاءات المقابس وليست طوابع زمنية عتادية.
- يُحَلّ DNS مرة واحدة، ويُجرَّب العنوان التالي فقط إذا فشل الاتصال بالسابق.
- لا مخطط تكراري ولا CSV ولا استيفاء للنسب المئوية، بل أقرب ترتيب.
- تحتاج اختبارات التشخيص إلى `fork` في POSIX، لذا تستهدف الأداة Linux وmacOS.

## ما لا يفعله

- لا قياس لمصافحة TLS.
- لا خيار للتزامن.
- لا تشغيلات متعددة الأهداف من ملف.
- لا إخراج CSV ولا مخطط تكراري.
- لا مجموعة نسب مئوية قابلة للضبط.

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

193 فحصًا تغطي تحليل الوسائط والأهداف، وتهريب JSON، وتأطير الطلب، وإحصاءات النسب
المئوية، وتصنيف الأعطال. وتشغّل حالات التشخيص الملف التنفيذي نفسه عبر مقبس
loopback أمام خادم تجريبي مبني على `fork`: إغلاق الطرف الآخر، وإغلاق فوري برمز
RST، واستجابة من بايت واحد، وطرف صامت يتجاوز المهلة. ويشغّل CI البناء والفحوص، ثم الفحوص نفسها تحت AddressSanitizer وUBSan. السجل في
[docs/verification.md](docs/verification.md)، والملفات في
[docs/architecture.md](docs/architecture.md)، والأزمنة في
[docs/benchmarks.md](docs/benchmarks.md).

## الترخيص

MIT، انظر [LICENSE](LICENSE).

</div>
