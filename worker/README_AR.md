# نشر الـ Cloudflare Worker (تحويل السؤال إلى كلمات بحث)

الـ Worker يستقبل السؤال العربي ويرجّع جذوراً وكلمات للبحث في القاعدة المحلية.
لا يمرّ عبره أي نص معجمي، ولا يخزّن شيئاً. الخطة المجانية تكفي تماماً
(10,000 نيورون/يوم، والطلب الواحد يستهلك بضع عشرات).

## المتطلبات

1. حساب Cloudflare مجاني: https://dash.cloudflare.com/sign-up
2. تثبيت Wrangler (يحتاج Node.js):

```bash
npm install -g wrangler
wrangler login
```

(يلزم Wrangler بإصدار 4.36 أو أحدث بسبب إعداد تحديد المعدل في wrangler.toml)

## النشر

من داخل مجلد `worker/`:

```bash
wrangler deploy
```

سيطبع لك رابطاً مثل:

```
https://syntactic-dictionary-keywords.<subdomain>.workers.dev
```

ضع هذا الرابط في `lib/presentation/screens/dictionary/data/dictionary_config.dart`
بدل القيمة الموجودة في `workerUrl`.

## الاختبار

```bash
curl -X POST https://<your-worker>.workers.dev/keywords \
  -H 'Content-Type: application/json' \
  -d '{"q": "ما معنى الكرم في اللغة؟"}'
```

النتيجة المتوقعة:

```json
{"roots":["كرم","جود"],"words":["الكرم","السخاء"],"intent":"meaning"}
```

## ملاحظات

- **لا يوجد أي مفتاح سري في التطبيق.** الحماية الوحيدة هي تحديد المعدل (20 طلباً/دقيقة لكل IP)
  المعرّف في `wrangler.toml`. هذا كافٍ لأن الـ Worker لا يكشف أي بيانات خاصة — أسوأ ما يمكن
  هو أن يستهلك شخص رصيدك المجاني، وعندها يتحول التطبيق تلقائياً للوضع دون اتصال.
- النموذج الافتراضي `@cf/google/gemma-4-26b-a4b-it`. لتجربة بديل، فعّل قسم `[vars]`
  في `wrangler.toml` وغيّر `MODEL` إلى `@cf/qwen/qwen3-30b-a3b-fp8` ثم `wrangler deploy` مجدداً.
  **جرّب النموذجين على ~30 سؤالاً عربياً حقيقياً واختر الأدق** — لم أستطع اختبار جودتهما بنفسي.
- عند أي خطأ في الـ Worker أو النموذج يرجع 503، والتطبيق يكمل بالبحث المحلي فقط
  (التحليل الصرفي المبسّط) بدون أن يلاحظ المستخدم شيئاً.
- Cloudflare لا تستخدم المدخلات للتدريب وتطبق سياسة عدم الاحتفاظ بالبيانات على Workers AI.
