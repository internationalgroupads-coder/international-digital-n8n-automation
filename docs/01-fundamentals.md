# المرحلة 1 — Fundamentals (الأساسيات) — الخطوات 1–10

**الهدف (GOAL): Set Up n8n & Understand the Basics**

## المفاهيم الأساسية (Key Concepts)

| المصطلح | المعنى |
|---|---|
| **Workflow** | سلسلة خطوات آلية (A series of automated steps) |
| **Node** | لبنة بناء (Trigger أو Action أو Logic) |
| **Trigger** | ما يبدأ الـ Workflow — مثل Webhook أو Schedule أو Email جديد |
| **Action** | ما يفعله الـ Workflow — مثل Send Email أو Save to Sheets |
| **Data** | المعلومات التي تنتقل بين العقد |
| **Credentials** | الاتصال الآمن بالتطبيقات (Gmail, Sheets, OpenAI…) |
| **Execution** | تشغيلة واحدة للـ Workflow |
| **Logs** | سجل ما حدث — لرؤية الأخطاء وتصحيحها |

## n8n vs Make/Zapier

n8n مفتوح المصدر، يمكن استضافته ذاتيًا (Self-Hosted) بدون تكلفة اشتراك شهرية على عدد الخطوات، ويمنحك تحكمًا كاملًا في بياناتك — مناسب لوكالة تتعامل مع بيانات عملاء.

## Cloud vs Self-Hosted

- **Cloud (n8n Cloud):** أسرع بداية، بدون سيرفر — مناسب للتجربة.
- **Self-Hosted (Docker + VPS):** تحكم كامل وتكلفة ثابتة — هذا ما يستخدمه هذا المشروع (`docker-compose.yml` + `docs/self-hosting.md`).

## أول Workflow لك

افتح n8n → **New Workflow** → أضف **Manual Trigger** → أضف **Set** → أضف **Gmail → Send** → اضغط **Execute Workflow**.
ثم استورد `workflows/01-lead-capture-auto-reply.json` — إنه أول Workflow حقيقي في المشروع.

## Quick Tips

- ابدأ بسيطًا (1–2 خطوات) ثم كبّر.
- استخدم Templates لتتعلم أسرع.
- سمِّ العقد بوضوح.
- اختبر كل خطوة أثناء البناء.
- راجع الـ Logs عند حدوث خطأ.
- أعد استخدام الـ Workflows مع Sub-Workflows.
- نظّم الـ Workflows في Folders.

---
**International Advertising Agency — International Digital** • Facebook: https://www.facebook.com/InternationalAdsagency • Phone: +201010528200 • Email: internationalgroupads@gmail.com
