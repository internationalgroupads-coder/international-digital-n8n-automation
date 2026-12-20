# المرحلة 2 — Core Nodes (العقد الأساسية) — الخطوات 11–20

**الهدف (GOAL): Get Comfortable with Key Nodes**

## عقد البداية (Trigger Nodes)

| Trigger | متى يُستخدم |
|---|---|
| **Webhook** | فورم موقع، Meta Lead Ads، أي تطبيق خارجي يرسل بيانات |
| **Schedule** | تقارير يومية/أسبوعية (مثل Workflow 03) |
| **Manual Trigger** | اختبار وتشغيل يدوي |
| **Gmail Trigger** | إيميل جديد (مثل Workflow 05) |
| **Form Trigger** | فورم داخل n8n (مثل Workflow 04 و06) |
| **Error Trigger** | التقاط أخطاء Workflows أخرى |

## عقد الإجراء (Action Nodes)

- **HTTP Request** — نداء أي API (Meta Graph API, WhatsApp, Slack…).
- **Edit Fields (Set)** — تنظيف وتوحيد البيانات قبل إرسالها.
- **IF** — شرط: إذا كان كذا، افعل كذا (مثل تجاهل إيميلاتنا في Workflow 05).
- **Switch** — توجيه حسب قيمة (مثل المنصة: Instagram / LinkedIn / Facebook).
- **Merge** — دمج فرعين في مسار واحد.
- **Loop Over Items (Split in Batches)** — معالجة العناصر واحدًا واحدًا.
- **Wait / Delay** — انتظار (مثل خطوة الموافقة البشرية في Workflow 04).
- **Error Trigger** — Workflow منفصل يلتقط الأخطاء ويرسل تنبيهًا.

## قاعدة عملية

كل Workflow في هذا المشروع يستخدم Trigger واحدًا واضحًا + Edit Fields لتنظيف البيانات + Action واحد أو أكثر.
إذا لم تعرف أي عقدة تستخدم، اسأل: "ما الذي يبدأ العمل؟" (Trigger) ثم "ما النتيجة المطلوبة؟" (Action).

---
**International Advertising Agency — International Digital** • Facebook: https://www.facebook.com/InternationalAdsagency • Phone: +201010528200 • Email: internationalgroupads@gmail.com
