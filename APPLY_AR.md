# خطوات تطبيق الباتش (تبويب المعجم)

هذه الخطوات تُنفَّذ من مجلد المشروع الجذري (حيث يوجد `pubspec.yaml`).

## 1) فك الضغط

على macOS (يتعامل `ditto` مع ترميز أسماء الملفات العربية بشكل صحيح):

```bash
ditto -xk dictionary_tab_patch.zip .
```

على لينكس/ويندوز: أي أداة unzip عادية.

الباتش يحتوي:

- `lib/presentation/screens/dictionary/` — كل كود الميزة (جديد 100%، لا يمس ملفاتك).
- `lib/presentation/screens/main/main_screen.dart` — **نسخة كاملة معدّلة** (إضافة التبويب الثالث).
- `lib/core/utils/constants/lists.dart` — **نسخة كاملة معدّلة** (عنصر المعجم في النافبار).
- `lib/core/services/services_locator.dart` — **نسخة كاملة معدّلة** (تسجيل الكنترولر).
- `assets/locales/ar.json` و`en.json` و`bn.json` — **نسخ كاملة معدّلة** (مفتاح `"dictionary"` فقط).
- `assets/svg/dictionary_tab.svg` — أيقونة التبويب (جديدة).
- `tools/dictionary_db/` — سكربت بناء قاعدة البيانات + دليلها.
- `worker/` — كود الـ Cloudflare Worker + دليل نشره.

## 2) ⚠️ قبل فك الضغط: قارن الملفات المعدّلة

الملفات الأربعة المعدّلة مبنية على آخر commit في مستودعك عندي (مايو 2026).
إذا عدّلتَ أيّاً منها منذ ذلك الحين، فك الضغط سيكتب فوق تعديلاتك.
الأسلم:

```bash
git diff --stat   # تأكد أن الملفات الأربعة نظيفة أو خذ نسخة منها
# أو قارن يدوياً بعد الفك:
git diff lib/presentation/screens/main/main_screen.dart
```

التعديلات صغيرة جداً (سطر import + سطر/سطرين في كل ملف)، فإذا وجدت فرقاً انقله يدوياً.

## 3) إضافة حزمة sqlite3 وتثبيت الحزم

```bash
flutter pub add sqlite3
flutter pub get
```

`sqlite3` موجودة أصلاً كاعتمادية غير مباشرة (عبر drift) لكن يلزم إعلانها مباشرةً حتى يُسمح باستيرادها.

## 4) تعبئة الإعدادات

افتح `lib/presentation/screens/dictionary/data/dictionary_config.dart`:

1. `dbDownloadUrl` — رابط ملف `dictionary.db.zip` الذي ستبنيه وترفعه (انظر `tools/dictionary_db/README_AR.md`).
2. `workerUrl` — رابط الـ Worker بعد نشره (انظر `worker/README_AR.md`).
   - طالما بقي فيه `YOUR-SUBDOMAIN` يعمل التطبيق بالوضع دون اتصال فقط، بدون أي خطأ.

## 5) التشغيل

```bash
flutter run
```

أول تشغيل لتبويب المعجم يعرض شاشة تحميل القاعدة (تحميل مرة واحدة ~31MB مضغوطة، ~98MB بعد الفك)،
ثم تظهر شاشة الترحيب ويبدأ البحث.

## ملاحظات

- الكود محلّل بنجاح على Flutter 3.50.1 (صفر أخطاء)، لكنه **لم يُجرَّب على جهاز حقيقي** —
  جرّبه وأرسل لي أي مشكلة تظهر.
- إصدار Dart في المشروع 3.14 — كل الميزات المستخدمة متوافقة معه.
- لا يوجد أي تعديل على قاعدة بيانات drift الموجودة؛ قاعدة المعجم ملف مستقل تماماً.
