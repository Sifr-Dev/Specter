<div dir="rtl" align="right">

# التحقق

[English](../verification.md) | **العربية**

## البوابات

```console
$ make
g++ -DSPECTER_VERSION='"0.1.1"' -O2 -std=c++17 -Wall -Wextra -o specter main.cpp
$ make test
193 checks, 0 failures
$ make test-sanitize
193 checks, 0 failures
```

يبني `make test` منظومة الفحص الحتمية ويشغّلها أمام الملف التنفيذي المبني
حديثًا. ويعيد `make test-sanitize` بناء المنظومة والملف التنفيذي معًا بـ
`-fsanitize=address,undefined`، فيعمل التحليل والتأطير والإحصاء والتصنيف ومسار
الشبكة تحت AddressSanitizer وUBSan.

يشغّل CI (`.github/workflows/ci.yml`) الأوامر الثلاثة نفسها على كل دفع وطلب
سحب. والإصدار الموسوم يشير إلى التزام اجتازها.

## ما تغطيه الفحوص الـ193

- تحليل الهدف: `host:port`، و`[ipv6]:port`، ومضيف فارغ، ومنفذ غائب، ومنفذ غير
  رقمي، و`Target` معاد استخدامه يجب ألا يحتفظ بالمنفذ السابق.
- تحليل الوسائط: `-n` فوق سقف 1,000,000، و`-t` بقيمة سيئة، وأعلام مجهولة،
  ورمز خروج الاستخدام.
- تأطير طلب HTTP: الطلب الثابت HTTP/1.0 مع `Connection: close`.
- تهريب JSON لسلسلة الهدف، وشكل كائن JSON.
- ملخّص النسب المئوية أمام قيم محسوبة يدويًا، بما فيه قاعدة أقرب رتبة
  `round(q * (n - 1))` وحالة العينة الواحدة.
- تصنيف الأعطال: مرفوض، والشبكة غير قابلة للوصول، والمضيف غير قابل للوصول،
  وإعادة التعيين، وإغلاق الطرف الآخر، وانتهاء الموعد، بما فيه قاعدة أن errno
  الصفري ليس مهلة.
- عرض التشخيص لكل طور وسبب.
- فحوص CLI أمام الملف التنفيذي المبني: أخطاء الوسائط والهدف التي يجب أن تخرج
  قبل أي استعلام DNS أو استدعاء مقبس، إضافة إلى اتصال loopback مرفوض يجب
  تشخيصه لا عدّه صفرًا بصمت.

## التشخيصات أمام مقبس حقيقي

هذه الحالات تشغّل الملف التنفيذي المبني أمام loopback، فيأتي التشخيص من النواة
أو من الطرف الآخر لا من بديل اصطناعي. وكل الحالات عدا المرفوضة تفرّع خادمًا
تجريبيًا؛ أما حالة الرفض فتستخدم منفذ loopback مغلقًا. الأسطر المرصودة:

```console
[cli: a refused loopback connect is diagnosed, not silently zeroed]
  observed diagnostic: connection refused

[loopback: a peer FIN before the first byte is 'closed by peer', not a timeout]
  observed diagnostic: sample 1: connection closed by peer before first byte

[loopback: an abortive close (RST) is diagnosed as a reset, not a timeout]
  observed diagnostic: sample 1: connection reset by peer before first byte

[loopback: a holding peer hits the deadline and reports first-byte timeout]
  observed diagnostic: sample 1: first byte timed out after 250 ms
```

وتؤكد حالة الطرف الممسك أيضًا أن التشغيل كله انتهى في أقل من 1500 ms، فالموعد
يُفرض لا يُنتظر انقضاؤه. وتؤكد حالة منفصلة أن العينة الفاشلة وحدها تُلام، وأن
العينات الناجحة اللاحقة لا ترث تشخيصها.

## خط الأساس على loopback

loopback فقط: هذه الأرقام تقيس كلفة الأداة نفسها إضافة إلى مسار loopback في
النواة، لا شبكة حقيقية.

- **الجهاز:** AMD Ryzen 7 7435HS (8 cores, 16 threads)، و15 GiB RAM، وLinux
  7.3.6-zen1-1-zen، وGCC 16.2.1، و`-O2 -std=c++17`.
- **الحمل:** `python3 -m http.server 8899 --bind 127.0.0.1`، وHTTP/1.0 `GET /`.
- **حجم العينة:** 20 عينة متتابعة بالمهلة الافتراضية 2000 ms.
- **الطريقة:** تشغيل واحد لـ `./specter 127.0.0.1:8899 -n 20 --http`،
  بالمللي ثانية، بلا إسقاط تسخين.

```text
specter 127.0.0.1:8899  ok=20/20 connected=20 first_byte_ok=20
  connect      min 0.017 p50 0.021 p90 0.032 p99 0.058 max 0.058 mean 0.025 ms
  first_byte   min 0.053 p50 0.103 p90 0.129 p99 0.156 max 0.156 mean 0.098 ms
```

تشمل أرقام البايت الأول معالجة خادم Python للطلب وجدولة النواة لعمليتين، فهي
يغلب عليها الخادم التجريبي لا Specter. وهي خط أساس سلامة للتراجعات لا ادعاء
أداء.

للتكرار:

```sh
make
python3 -m http.server 8899 --bind 127.0.0.1 &
./specter 127.0.0.1:8899 -n 20 --http
```

</div>
