# المرحلة 9 — Best Practices — الخطوات 81–90 📚 مسار تعلّم

**الهدف (GOAL): Build Reliable, Maintainable Automations**

## القواعد العشر

1. **Plan Before You Build:** اكتب Trigger والمدخلات والمخرجات قبل فتح n8n.
2. **Use Clear Naming:** اسم الـ Workflow والعقد يشرح وظيفته (مثل `01 — Lead Capture & Auto-Reply`).
3. **Keep Workflows Simple:** عقدة واحدة = مهمة واحدة؛ قسّم الكبير إلى Sub-Workflows.
4. **Handle Errors Properly:** أضف Error Trigger Workflow يرسل تنبيهًا للفريق عند أي فشل.
5. **Add Logs & Monitoring:** راجع Executions أسبوعيًا؛ سجّل الفشل في Sheets.
6. **Secure Your Credentials:** لا أسرار في الريبو أبدًا — `.env` + n8n Credentials + GitHub Secrets فقط.
7. **Optimize for Speed:** لا تحمل بيانات لا تحتاجها؛ استخدم Limit و Filter مبكرًا.
8. **Version & Change Management:** كل تغيير في Workflow يُحفظ كنسخة في Git (ملفات JSON هنا) قبل التفعيل.
9. **Team Collaboration:** وثّق كل Workflow في `workflows/README.md` — أي عضو فريق يفهمه بدون سؤالك.
10. **Common Mistakes to Avoid:** نشر تلقائي بدون موافقة، مفاتيح API في الكود، عدم اختبار الـ Webhook، نسيان النسخ الاحتياطي.

## ماذا تفعل إذا تسرّب Secret؟ (إجراء الاستجابة للتسريب — P2-4 / S-3)

لو شككت أن أي Secret تسرّب (ظهر في Git، في لقطة شاشة، في لوج، أو وصل لشخص لا يجب أن يصل إليه) — **اعتبره مخترقًا حتى يثبت العكس**، ونفّذ الخطوات التالية بالترتيب:

1. **ألغِ الـ Credential المسرَّب فورًا** من لوحة تحكم المزوّد (OpenAI / Meta / WhatsApp / Slack / Telegram / Google) — الإلغاء قبل أي شيء آخر، حتى قبل التحقيق.
2. **أصدر بديلًا جديدًا** وحدّثه في كل مكان يُستخدم فيه: `.env` على السيرفر + n8n Credentials في الواجهة + GitHub Secrets (إن وُجد). لا تعيد استخدام القيمة القديمة أبدًا.
3. **راجع سجلات تنفيذ n8n (Executions)** — ابحث عن تنفيذات غريبة أو غير متوقعة في الفترة منذ التسريب (رسائل/إيميلات لم ترسلها أنت، استهلاك OpenAI غير معتاد).
4. **راجع تاريخ Git** — إن وصل الـ Secret إلى أي Commit (حتى في فرع قديم)، أزله من التاريخ (مثل `git filter-repo` أو BFG) واعتبر أن كل نسخة منشورة من الريبو مكشوفة؛ إزالته من الملف الحالي وحده لا تكفي.
5. **أبلغ الفريق فورًا** — من يعرف؟ ما الذي تسرّب؟ وما الذي تم إلغاؤه واستبداله؟ لا تنتظر اكتمال التحقيق قبل الإبلاغ.
6. **سجّل الحادثة** — التاريخ، الـ Credential المتأثر، كيف تسرّب، ما الذي تم إلغاؤه، وما الذي تغيّر لمنع تكراره (مثال: إضافة فحص أسرار في CI، مراجعة `git status` قبل كل Commit).

> **ملاحظة عن التوكنات في الروابط (S-2):** توكن تيليجرام في مسار الـ URL (`api.telegram.org/bot<TOKEN>/sendMessage`) مفروض من API تيليجرام نفسه ولا يمكن نقله إلى Header — والتخفيف هنا هو **تقليل الاحتفاظ بالسجلات**: قلّل مدة الاحتفاظ ببيانات تنفيذ n8n (Execution data retention) واحذف/أخفِ التوكنات من سجلات الـ Reverse Proxy (proxy log redaction). وبالمثل، توكن Meta في `02` يُرسل كـ Query String في رابط Graph API؛ بدّله بـ `Authorization: Bearer` حيثما يدعم الـ API ذلك (كما تفعل عقدة WhatsApp في `02` بالفعل).

## قائمة مراجعة قبل تفعيل أي Workflow

- [ ] اختُبر بـ Execute Workflow وبيانات حقيقية
- [ ] الـ Credentials مربوطة (لا عقد حمراء)
- [ ] لا أسرار مكتوبة داخل الـ JSON
- [ ] موثّق في `workflows/README.md`
- [ ] محفوظ في Git
- [ ] الفريق يعرف ماذا يفعل عند فشله

---
**International Advertising Agency — International Digital** • Facebook: https://www.facebook.com/InternationalAdsagency • Phone: +201010528200 • Email: internationalgroupads@gmail.com
