# نشر خدمة الذكاء الاصطناعي

## المتطلبات
- حساب Cloudflare مع Workers.
- مفتاح Groq API. لا تضع المفتاح في التطبيق أو في ملفات Git.

## النشر
من هذا المجلد `cloudflare/worker` نفّذ:

```bash
npm install -g wrangler
wrangler login
wrangler secret put GROQ_API_KEY
wrangler deploy
```

أدخل مفتاح Groq عند طلبه. بعد النشر انسخ رابط Worker الذي يعرضه Wrangler، ثم ابنِ التطبيق بتمرير الرابط:

```bash
flutter build apk --release --dart-define=AI_WORKER_URL=https://YOUR-WORKER.YOUR-SUBDOMAIN.workers.dev
```

## ملاحظات الأمان
- مفتاح Groq محفوظ كـ Worker Secret ولا يدخل APK.
- لا تنشر الرابط قبل إضافة ضوابط استخدام مناسبة (Cloudflare rate limiting أو مصادقة خادمية)؛ نقطة النهاية الحالية لا تحتوي نظام حسابات أو تحديد حصص مستخدمين.
- لا تُرسل بيانات حساسة غير لازمة. النص المرسل إلى Groq يعالج خارج الجهاز.
- نتيجة الذكاء الاصطناعي اقتراح أولي؛ راجع الحقول قبل الضغط على حفظ العملية.
