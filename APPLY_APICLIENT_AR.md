# باتش إعادة استخدام ApiClient (بدون تكرار كود الشبكة)

## ما تغيّر ولماذا

- `data/services/dictionary_installer.dart` — كان ينزّل القاعدة بـ Dio خاص.
  صار يستخدم `DownloadExtension` الموجودة في تطبيقك (نفسها المستخدمة لتحميل الكتب
  والصوتيات): فحص الاتصال أولاً، تتبع النسبة، والرابط البديل `fallbackUrl`
  (GitLab) تلقائياً عند فشل GitHub.
- `data/services/keyword_service.dart` — كان ينشئ Dio خاصاً لنداء الـ Worker.
  صار يستخدم `ApiClient` الموجود (`core/utils/helpers/api_client.dart`) بنمطه
  (HttpMethod.post + Either)، مع فحص الاتصال عبر `InternetConnectionController`
  قبل النداء. مهلة النداء بقيت 8 ثوانٍ (النموذج قد يبطئ أول مرة).
- النسخ والمشاركة لم تتغير: دوال ShareController عندك مخصصة لنصوص الأبيات،
  فأبقيت السطرين المكافئين داخل كنترولر المعجم (نفس الحزم ونفس الـ snackbar).
- فك الضغط يبقى بـ archive مثل كود الصوتيات؛ لا توجد عندك دالة فك ضغط عامة لأعيد استخدامها.

## خطوات التطبيق

1) فك الضغط من جذر المشروع:

```bash
ditto -xk dictionary_apiclient_patch.zip .
```

2) أضف سطراً واحداً في `lib/presentation/screens/dictionary/data/dictionary_config.dart`
تحت `dbDownloadUrl` مباشرة:

```dart
  /// رابط بديل على GitLab يُستخدم تلقائياً عند فشل GitHub. اتركه فارغاً ما لم يوجد.
  static const String dbDownloadFallbackUrl = '';
```

3) بعد أن ترفع dictionary.db.zip على GitLab ضع رابطه المباشر بين علامتي التنصيص.

هذا كل شيء: لا حزم جديدة، ولا ملفات محذوفة. الرابطان الحاليان عندك
(dbDownloadUrl وworkerUrl) لا يمسّهما هذا الباتش.

## ملاحظات

- المحلل يمر بلا أخطاء على Flutter 3.50.1، لكن التدفق الجديد لم يُجرَّب على جهاز:
  جرّب حذف القاعدة وإعادة تحميلها (ولو مرة بفصل الإنترنت للتأكد من رسالة عدم الاتصال)،
  وجرّب سؤالاً يستخدم الـ Worker.
- للتجربة الفعلية للرابط البديل: أضف الرابط من GitLab ثم جرّب والإنترنت يمر عبر شبكة تحجب GitHub،
  أو أعدّل dbDownloadUrl مؤقتاً إلى رابط خاطئ وتأكد أن التحميل يكمل من GitLab.
