# المرحلة 7 — AI Workflows — الخطوات 61–70 📚 مسار تعلّم

**الهدف (GOAL): Build AI-Powered Automations**

## ما ستتعلمه

- **Connect OpenAI / Claude / Gemini:** ربط نموذج ذكاء اصطناعي كـ Credential في n8n.
- **AI Content Creation:** كتابة كابشن وبوستات (مطبَّق في Workflow 04).
- **Summarize & Extract Data:** تلخيص إيميلات طويلة واستخراج (الاسم، الخدمة، الميزانية).
- **AI for Lead Qualification:** تصنيف الليد (ساخن/بارد) قبل أن يصل للفريق.
- **Auto-Reply to Messages (AI):** الرد على الليدز والإيميلات (مطبَّق في Workflow 01 و05).
- **AI Agent (Tools):** وكيل يستخدم أدوات (بحث، Sheets، إيميل) ليُنجز مهمة كاملة.
- **Use AI as Chatbot:** بوت يجيب عن الأسئلة الشائعة عن خدمات الوكالة.
- **Build a Content Machine:** فورم → AI → Queue → موافقة → نشر.

## قواعد AI في الوكالة

1. **لا وعود ولا أسعار مخترعة** — الـ Prompt يمنع ذلك صراحةً (انظر System Prompt في Workflow 01).
2. **موافقة بشرية قبل النشر** — المحتوى لا يُنشر تلقائيًا أبدًا.
3. **راجع الردود أول أسبوعين** — ثم وسّع الثقة تدريجيًا.
4. **مفتاح OpenAI ليس متغير بيئة** — الـ API Key يُنشأ كـ **OpenAI Credential في واجهة n8n** (Credentials → OpenAI)، وليس في `{{$env.OPENAI_API_KEY}}` ولا في `.env` — لا يُكتب في أي ملف. الوحيد الذي يأتي من البيئة هو **اسم الموديل** عبر `{{$env.OPENAI_MODEL}}` (من `.env` → `docker-compose.yml`).

## الخطوة التالية

بعد إتقان 01 و04 و05: أضف **Lead Qualification** — عقدة OpenAI تصنّف الليد وتوجّه الساخن منه إلى WhatsApp فورًا.

---
**International Advertising Agency — International Digital** • Facebook: https://www.facebook.com/InternationalAdsagency • Phone: +201010528200 • Email: internationalgroupads@gmail.com
