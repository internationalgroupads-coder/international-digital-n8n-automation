# المرحلة 4 — Integrations (التكاملات) — الخطوات 31–40

**الهدف (GOAL): Connect Your Favourite Tools**

## التكاملات الشائعة (Popular Integrations — with n8n)

| الأداة | الاستخدام في الوكالة |
|---|---|
| **Google Workspace (Gmail, Sheets, Drive)** | الإيميلات + حفظ الليدز + التقارير |
| **Notion** | قواعد المعرفة وتوثيق الحملات |
| **Slack** | تنبيهات الفريق |
| **Airtable** | قواعد بيانات العملاء |
| **Telegram** | تنبيهات سريعة |
| **WhatsApp (via API)** | تنبيه الليدز للفريق |
| **Shopify (via API)** | متاجر العملاء (عند الحاجة) |
| **OpenAI / Claude / Gemini** | كتابة الردود والمحتوى |

## كيف تربط أي أداة؟

1. **Credential مدمج:** Gmail / Sheets / Slack — من n8n مباشرة (OAuth2).
2. **HTTP Request:** أي API آخر — ضع الـ Token في `{{$env.VAR}}` وليس في الـ Workflow.
3. **Webhook:** أي تطبيق يرسل بيانات — استقبلها بعقدة Webhook.

## جدول الـ Credentials في هذا المشروع

| الـ Workflow | الـ Credentials المطلوبة |
|---|---|
| 01 | Gmail OAuth2 + Google Sheets OAuth2 + OpenAI |
| 02 | Google Sheets OAuth2 + Gmail OAuth2 (+ Tokens في `.env`) |
| 03 | Google Sheets OAuth2 + Gmail OAuth2 |
| 04 | OpenAI + Google Sheets OAuth2 + Gmail OAuth2 |
| 05 | Gmail OAuth2 + OpenAI + Google Sheets OAuth2 |
| 06 | Gmail OAuth2 (+ Slack Webhook + Telegram Bot في `.env`) |
| 07 | Google Sheets OAuth2 (قراءة `Leads` + إضافة في `Marketing Digest`) + OpenAI + Gmail OAuth2 — ENV: `GOOGLE_SHEET_LEADS_ID` ،`GOOGLE_SHEET_REPORT_ID` ،`TEAM_ALERT_EMAIL` ،`OPENAI_MODEL` |
| 08 | OpenAI + Google Sheets OAuth2 — ENV: `OPENAI_MODEL` ،`GOOGLE_SHEET_LEADS_ID` ،`WHATSAPP_API_TOKEN` ،`WHATSAPP_PHONE_NUMBER_ID` ،`TEAM_ALERT_EMAIL` (غير مستخدَمة في ملف Workflow 08 الحالي — UNVERIFIED) |

## قاعدة أمان

الـ Credential يُنشأ مرة واحدة في n8n ويُعاد استخدامه — لا تنسخ مفاتيح API داخل ملفات JSON أبدًا.

## التحقق من Webhook بتاع Meta — Meta Webhook Verification (Workflow 02)

Meta قبل ما يبعت أي ليد لازم يتأكد إن الـ Webhook بتاعك حقيقي. بيعمل كده بخطوتين:

1. **Meta بيبعت GET** على نفس مسار الـ Webhook (`/webhook/meta-leads`) ومعاه 3 بارامترات:
   `hub.mode=subscribe` و `hub.verify_token=<التوكن اللي انت اخترته>` و `hub.challenge=<رقم عشوائي>`.
2. **n8n لازم يرد** بنفس قيمة `hub.challenge` كـ نص عادي (HTTP 200). لو الرد غلط أو التوكن مش مطابق، Meta بيرفض الاشتراك ومش هيبعت ليدز أبدًا.

**إزاي الـ Workflow ده بيحلّها (P0-2 fix):** في `workflows/02-meta-lead-to-sheets-whatsapp.json` فيه عقدتا Webhook على نفس المسار — واحدة **GET** للتحقق وواحدة **POST** لاستقبال الليدز (n8n بيفرّق بينهم بالـ HTTP Method). عقدة `IF — Meta Verification?` بتقارن `hub.mode` بـ `subscribe` و `hub.verify_token` بـ `META_WEBHOOK_VERIFY_TOKEN` من `.env`، ولو صح بترجع `hub.challenge`، ولو غلط بترجع 403. الليدز الحقيقية بتيجي POST وبتعدّي على المسار العادي (IF → Graph API → Sheets → WhatsApp → Gmail).

**خطوات الإعداد في Meta App:**
1. في `.env` حط `META_WEBHOOK_VERIFY_TOKEN` — أي ستر عشوائي انت تختاره (مثلًا `openssl rand -hex 16`) — وأعد تشغيل `docker compose up -d`.
2. في Meta App → **Webhooks** → اشترك في `leadgen` — الـ Callback URL: `https://<n8n-host>/webhook/meta-leads`، والـ Verify Token: نفس القيمة من `.env` حرفيًا.
3. اضغط **Verify and Save** — لازم ينجح من أول مرة؛ لو فشل راجع إن الـ Workflow فعّال (Active) وإن التوكن مطابق.

**الاختبار قبل أي ليد حقيقي (من TESTING.md):**
- صح: `GET …/webhook/meta-leads?hub.mode=subscribe&hub.verify_token=<TOKEN>&hub.challenge=TEST123` → لازم يرجع **200** والجسم `TEST123`.
- غلط: نفس الرابط بتوكن غلط → لازم يرجع **403**.
- بعدها جرّب Test Lead من Meta (Test Lead Ad / أداة اختبار الـ Webhook) وتأكد من الصف في `Meta Leads`.

**أخطاء شائعة:** التوكن في Meta مختلف عن `.env` (أشهر سبب)؛ الـ Workflow مش Active؛ الـ Webhook URL فيه `http://` بدل `https://` في الإنتاج؛ نسيان إعادة تشغيل Compose بعد تعديل `.env`.

---
**International Advertising Agency — International Digital** • Facebook: https://www.facebook.com/InternationalAdsagency • Phone: +201010528200 • Email: internationalgroupads@gmail.com
