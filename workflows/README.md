# Workflows — International Digital

كل ملف JSON هنا Workflow جاهز للاستيراد في n8n (**Workflows → … → Import from File**).
لا توجد أسرار حقيقية في أي ملف — الـ Credentials تُربط من واجهة n8n، والقيم من `{{$env.VAR}}`.

> قبل الاستيراد: أنشئ Google Sheet فيه التبويبات: `Leads` ،`Meta Leads` ،`Email Replies` ،`Clients` ،`Daily Reports` ،`Content Queue` ،`Marketing Digest` ،`Conversations`
> (أعمدة بأسماء الحقول نفسها)، وضع الـ Spreadsheet ID في `.env`.
>
> ملاحظة: Workflow 08 يسجّل محادثات واتساب/Messenger في تبويب `Conversations` (مش `Email Replies`)، و Workflow 07 يسجّل في `Marketing Digest`.

## 00 — Error Watchdog (Error Trigger)

**الملف:** `00-error-watchdog.json`
**الـ Trigger:** Error Trigger — يشتغل تلقائيًا لما أي Workflow تاني يفشل.
**العقد:** Error Trigger → Edit Fields (اسم الـ Workflow + رسالة الخطأ + رقم التنفيذ + العقدة الفاشلة) → تنبيه Slack + إيميل للفريق (متوازيين).
**ماذا يفعل:** يبلّغ الفريق فورًا بأي فشل تنفيذ (اسم الـ Workflow والخطأ) على Slack وإيميل `TEAM_ALERT_EMAIL`. **بينبّه بس — مش بيعيد المحاولة أبدًا.**
**الإعداد:** فعّله من n8n (Workflows → Error Trigger → Active) بعد ما تربط Slack webhook والـ Gmail Credential. ENV: `SLACK_WEBHOOK_URL` ،`TEAM_ALERT_EMAIL`.

## 01 — Lead Capture & Auto-Reply

**الملف:** `01-lead-capture-auto-reply.json`
**الـ Trigger:** Webhook — `POST /webhook/new-lead` (من فورم الموقع).
**العقد (Nodes):** Webhook → Edit Fields (Set) → OpenAI → Gmail → Google Sheets.
**ماذا يفعل:** يستقبل ليد جديد، يوحّد بياناته، يكتب ردًا بالذكاء الاصطناعي بلغة الليد، **يحفظه كمسودة Gmail (Draft)** — لا يُرسل تلقائيًا أبدًا — ويراجع إنسان المسودة ويرسلها بنفسه، ويحفظ الليد في Sheets.
**⚠️ مراجعة بشرية إلزامية:** عقدة Gmail في هذا الـ Workflow تنشئ **مسودة** فقط (P1-5)؛ لا يوجد إرسال تلقائي لردود الذكاء الاصطناعي. إنسان يراجع كل مسودة ويرسلها من Gmail.
**هذا هو الـ Example Workflow من خريطة n8n:** Webhook → Edit Fields → OpenAI → Gmail → Google Sheets.
**الإعداد:** Credentials: Gmail + Google Sheets + OpenAI. ENV: `GOOGLE_SHEET_LEADS_ID`.
**الاختبار:** أرسل POST تجريبيًا إلى الـ Webhook URL وتأكد من ظهور **المسودة** في Gmail (لا يُرسل إيميل تلقائيًا) وظهور الصف في Sheets.

## 02 — Meta Lead Ads → Sheets + WhatsApp

**الملف:** `02-meta-lead-to-sheets-whatsapp.json`
**الـ Trigger:** Webhook — Meta Lead Ads (Facebook). عقدتا Webhook على نفس المسار `/webhook/meta-leads`: واحدة GET للتحقق، وواحدة POST لاستقبال الليدز (n8n يفرّق بينهما بالـ HTTP Method).
**العقد:** Webhook (POST) → IF → HTTP (Meta Graph API) → Edit Fields → Google Sheets + HTTP (WhatsApp) → Gmail. وفرع التحقق: Webhook (GET) → IF (التحقق؟) → Respond to Webhook (يرجع `hub.challenge`) أو 403.
**ماذا يفعل:** عند ليد جديد من إعلان Meta، يجلب بياناته من Graph API، يحفظه في Sheets، يرسل تنبيه WhatsApp للفريق، ثم إيميل تنبيه.
**الإعداد:** في Meta App → Webhooks: Callback URL = `https://<n8n-host>/webhook/meta-leads`، و Verify Token = قيمة `META_WEBHOOK_VERIFY_TOKEN` من `.env` (نفس القيمة حرفيًا). أنشئ قالب WhatsApp باسم `new_lead_alert` في Business Manager أولًا. **ملاحظة:** القالب في ملف الـ JSON الحالي بلا `components` — لو القالب المعتمد في Business Manager فيه متغيّرات (`{{1}}`…) لازم تضيف `components` بقيمها في عقدة WhatsApp، وإلا سيفشل الإرسال. ENV: `META_PAGE_ACCESS_TOKEN` ،`WHATSAPP_API_TOKEN` ،`WHATSAPP_PHONE_NUMBER_ID` ،`WHATSAPP_TEAM_NUMBER` ،`GOOGLE_SHEET_LEADS_ID` ،`TEAM_ALERT_EMAIL`.
**الاختبار:** جرّب GET للتحقق أولًا: `…/webhook/meta-leads?hub.mode=subscribe&hub.verify_token=<TOKEN>&hub.challenge=TEST123` لازم يرجع 200 والجسم `TEST123`. وبتوكن غلط لازم يرجع 403. بعدها جرّب ليد تجريبي من Meta (Test Lead Ad) وتأكد من الصف في `Meta Leads` والتنبيه والإيميل. التفاصيل الكاملة في `docs/04-integrations.md` (قسم التحقق من Webhook).

## 03 — Daily Business Report

**الملف:** `03-daily-report-to-email.json`
**الـ Trigger:** Schedule — يوميًا 09:00 (Africa/Cairo).
**العقد:** Schedule → Google Sheets (قراءة الليدز) → Code (تجميع ليدز أمس) → Edit Fields → Google Sheets → Gmail. وعقدة اختيارية معطّلة: HTTP — Meta Ads Insights.
**ماذا يفعل:** كل صباح يقرأ الليدز من شيت `Leads` (بيانات حقيقية من Workflow 01 و 02)، ويجمّع ليدز أمس (العدد، كام واحد معاه تليفون/إيميل، التقسيم حسب الخدمة)، ويسجّله في `Daily Reports`، ويرسله بالإيميل للفريق. مفيش Placeholder في الـ Workflow ده — مصدر البيانات الحقيقي هو Sheets. ده التقرير **التشغيلي** (الليدز بس) — ملخص التسويق بيتبعت من Workflow 07 الساعة 09:30 بعنوان مختلف، فالإيميلين مش بيتعارضوا.
**الفرع الاختياري (معطّل افتراضيًا):** عقدة `HTTP — Meta Ads Insights (Optional — Disabled)` تقرأ صرف/مشاهدات/نقرات/وصول أمس من Meta Marketing API (`GET /act_<META_AD_ACCOUNT_ID>/insights?fields=spend,impressions,clicks,reach&date_preset=yesterday`). فعّلها (disabled=false) ووصّلها في السلسلة **فقط بعد** ما تضيف بيانات Meta Ads في `.env`. ENV: `GOOGLE_SHEET_LEADS_ID` ،`GOOGLE_SHEET_REPORT_ID` ،`TEAM_ALERT_EMAIL` ،`META_AD_ACCOUNT_ID` ،`META_PAGE_ACCESS_TOKEN` (للفرع الاختياري بس). غيّر وقت الـ Schedule من عقدة Schedule إن أردت.

## 04 — Content Create & Publish (with Human Approval)

**الملف:** `04-content-create-publish.json`
**الـ Trigger:** Form — فورم طلب محتوى (الموضوع / المنصة / اللغة / ملاحظات).
**العقد:** Form → OpenAI → Google Sheets → Gmail → Wait → Google Sheets (قراءة Content Queue) → IF (موافقة؟) → Set (تشيك ليست النشر اليدوي) / IF (لسه معلّق أو مرفوض؟) → Google Sheets (تسجيل النتيجة في Content Log).
**ماذا يفعل:** يكتب مسودة بوست (كابشن + هاشتاجات) بالذكاء الاصطناعي، يحفظها في Content Queue بحالة `PENDING APPROVAL`، ويرسل إيميل طلب موافقة للفريق.
**⚠️ لا يوجد نشر تلقائي:** الـ Workflow يتوقف عند عقدة Wait — إنسان يراجع المسودة وينشرها يدويًا (Instagram / LinkedIn). هذا قرار متعمَّد من الفريق. بعد الـ Wait بـ 24 ساعة الـ Workflow بيقرأ الـ Queue تاني: لو الصف `APPROVED` بيجهّز تشيك ليست للنشر اليدوي ويسجّل النتيجة، ولو لسه `PENDING` أو `REJECTED` بيسجّل كده وبس — النشر نفسه يفضل يدوي دايمًا. لازم تبويب `Content Log` يكون موجود في شيت المحتوى (أعمدة: topic, platform, outcome, checked_at)، وغيّر حالة الصف لـ `PUBLISHED` بعد النشر اليدوي عشان ميتعالجش تاني.
**الإعداد:** Credentials: OpenAI + Google Sheets + Gmail. ENV: `GOOGLE_SHEET_CONTENT_ID` ،`TEAM_ALERT_EMAIL`.

## 05 — AI Auto-Reply to Lead Emails

**الملف:** `05-auto-reply-leads-ai.json`
**الـ Trigger:** Gmail Trigger — إيميل جديد يطابق كلمات الاستفسار.
**العقد:** Gmail Trigger → IF → OpenAI → Gmail → Google Sheets.
**ماذا يفعل:** يرد على إيميلات الاستفسار بمسودة ذكاء اصطناعي بلغة المرسل، **يحفظها كمسودة Gmail (Draft)** — لا يُرسل تلقائيًا أبدًا — ويراجع إنسان المسودة ويرسلها بنفسه، ويسجّل الرد.
**⚠️ مراجعة بشرية إلزامية:** عقدة Gmail في هذا الـ Workflow تنشئ **مسودة** فقط (P1-5)؛ لا يوجد إرسال تلقائي لردود الذكاء الاصطناعي.
**ملاحظة:** الـ Gmail Trigger يفحص صندوق الوارد **كل دقيقة** — راقب عدد التنفيذات واستهلاك الـ API؛ إن كبر حجم الإيميلات، قلّل التكرار أو ضيّق كلمات الفلتر.
**الإعداد:** Credentials: Gmail + OpenAI + Google Sheets. ENV: `GOOGLE_SHEET_LEADS_ID`.

## 06 — New Client Onboarding Alert

**الملف:** `06-new-order-slack-alert.json`
**الـ Trigger:** Form — فورم Onboarding لعميل جديد.
**العقد:** Form → Edit Fields → Google Sheets → HTTP (Slack) + HTTP (Telegram) + Gmail (تلات فروع متوازية من حفظ العميل — فشل التنبيهات لا يمنع إيميل الترحيب).
**ماذا يفعل:** (تكييف لعمل الوكالة من "new order" في الخريطة) — عند عميل جديد: يحفظ بياناته في Sheets، ويرسل تنبيه Slack وتنبيه Telegram للفريق **و** إيميل ترحيب للعميل — التلاتة فروع متوازية، مش ورا بعض.
**الإعداد:** ENV: `GOOGLE_SHEET_LEADS_ID` ،`SLACK_WEBHOOK_URL` ،`TELEGRAM_BOT_TOKEN` ،`TELEGRAM_CHAT_ID`. عقدة Telegram اختيارية — احذفها إن لم تُستخدم.

## 07 — Marketing Automation Hub

**الملف:** `07-marketing-automation-hub.json`
**الـ Trigger:** Schedule — يوميًا 09:30 (Africa/Cairo) — متأخر 30 دقيقة عن التقرير التشغيلي في Workflow 03 (09:00) عشان الإيميلين ميجوش مع بعض.
**العقد:** Schedule → Google Sheets (قراءة الليدز) → Code (تجميع ليدز أمس في عنصر واحد) → OpenAI → Google Sheets (تسجيل الملخص) → Gmail.
**ماذا يفعل:** كل صباح يقرأ الليدز الجديدة من شيت Leads، ويكتب ملخص تسويقي يومي بالذكاء الاصطناعي (عدد الليدز، أهم الخدمات، مين محتاج متابعة)، ويسجّله في تبويب Marketing Digest، ويبعته بالإيميل للفريق. ده ملخص **التسويق** (عنوان الإيميل "Daily Marketing Digest") — مختلف عن التقرير التشغيلي بتاع Workflow 03 (عنوانه "Daily Operational Report" الساعة 09:00).
**الإعداد:** Credentials: Google Sheets + OpenAI + Gmail. ENV: `GOOGLE_SHEET_LEADS_ID` ،`GOOGLE_SHEET_REPORT_ID` ،`TEAM_ALERT_EMAIL` ،`OPENAI_MODEL` (الموديل من `.env` — مش مثبّت في الملف).

## 08 — Auto-Reply Hub

**الملف:** `08-auto-reply-hub.json`
**الـ Trigger:** Webhook — رسالة واردة (واتساب / Messenger / فورم موقع) على `POST /webhook/incoming-message`.
**العقد:** Webhook → IF (ساعات العمل؟ — فحص حقيقي: الساعة 09:00–16:59 بتوقيت القاهرة، والنتيجة بتتسجّل في حقل `business_hours`؛ الرد بيتبعت في كل الأحوال، برّه ساعات العمل أو جوّاها) → Edit Fields → OpenAI → HTTP (إرسال الرد) → Google Sheets (تسجيل المحادثة).
**ماذا يفعل:** يرد إلكترونيًا على رسائل العملاء بمسودة ذكاء اصطناعي بلغتهم، ويسجّل المحادثة.
**⚠️ قواعد:** قوالب الرد لازم موافقة مسبقة (واتساب بيطلب قوالب موافَق عليها). مفيش نصيحة طبية في الردود التلقائية — أي سؤال طبي يتحوّل لإنسان فورًا. عقدة الإرسال الحالية **WhatsApp Business Cloud API حقيقية**: `POST https://graph.facebook.com/v21.0/<WHATSAPP_PHONE_NUMBER_ID>/messages` بهيدر `Authorization: Bearer <WHATSAPP_API_TOKEN>`، والجسم `{messaging_product: "whatsapp", recipient_type: "individual", to: "<sender>", type: "text", text: {preview_url: false, body: "<AI draft>"}}`. ملاحظة: المرسل لازم يكون بعت للبيزنس أولًا (نافذة خدمة العملاء 24 ساعة) إلا لو بتستخدم قالب موافَق عليه. وسجل المحادثة بيحفظ **نص مسودة الذكاء الاصطناعي** (من عقدة OpenAI)، مش رد الـ API.
**بديل Messenger (لو الفريق بيستخدم Messenger بدل واتساب):** بدّل عقدة الإرسال بـ `POST https://graph.facebook.com/v21.0/me/messages` مع رأس `Authorization: Bearer {{ $env.META_PAGE_ACCESS_TOKEN }}` — لا تضع التوكن في الـ URL أبدًا (التوكن في الـ URL بيتسجّل في اللوجز) والجسم `{"recipient": {"id": "<PSID>"}, "message": {"text": "<AI draft>"}}` — والـ `sender` في الحالة دي هو الـ PSID بتاع المرسل.
**الإعداد:** Credentials: OpenAI + Google Sheets. ENV: `OPENAI_MODEL` ،`GOOGLE_SHEET_LEADS_ID` ،`WHATSAPP_API_TOKEN` ،`WHATSAPP_PHONE_NUMBER_ID`.

## 09 — Dr Mona Page Auto-Reply (Messenger)

**الملف:** `09-dr-mona-page-auto-reply.json`
**الـ Trigger:** Webhook — رسالة Messenger واردة على صفحة د. منى مبارك على `POST /webhook/dr-mona-messenger`.
**العقد:** Webhook → Edit Fields (استخراج المرسل + نص الرسالة) → IF (سؤال طبي؟) → فرعين:
- **نعم (سؤال طبي):** Edit Fields (قالب تسليم ثابت) → HTTP (إرسال عبر Messenger Send API) → Google Sheets (تسجيل بعلامة `NEEDS_HUMAN`).
- **لا (سؤال عام):** OpenAI (مسودة بمعلومات العيادة العامة فقط) → HTTP (إرسال عبر Messenger Send API + روابط واتساب/إيميل الحجز) → Google Sheets (تسجيل بعلامة `AUTO_REPLY`).
**ماذا يفعل:** يتكلم مع عملاء صفحة د. منى مبارك (https://www.facebook.com/100081085486547) ويوجّههم مباشرة لواتساب العيادة https://wa.me/353851796263 وإيميل drmubarak@paintreatment.ie — الحجز عن طريق العيادة فقط، مفيش حجز أونلاين. ساعات العمل 9 صباحًا – 5 مساءً، دبلن (Affidea Tallaght) وجالواي.
**⚠️ قواعد صارمة:** مفيش نصيحة طبية في أي رد تلقائي أبدًا — أي سؤال عن الألم/التشخيص/العلاج/الجرعة/الأعراض (إنجليزي أو عربي، الكلمات في عقدة IF) يتحوّل لإنسان فورًا بقالب ثابت، ويتسجّل `NEEDS_HUMAN` في Sheets عشان فريق العيادة يرد بنفسه. مفيش اختراع أسعار أو وعود أو نتائج.
**الإعداد:** في Meta App: اشترك في Webhooks لصفحة د. منى (Callback URL = `https://<n8n-host>/webhook/dr-mona-messenger`، و Page Access Token للصفحة). ENV: `DRMONA_META_PAGE_ACCESS_TOKEN` ،`DRMONA_META_WEBHOOK_VERIFY_TOKEN` ،`DRMONA_GOOGLE_SHEET_ID` ،`OPENAI_MODEL`. **فصل تام (Tenant Separation):** الـ Workflow ده بيستخدم بيانات د. منى بس — توكن ميتا منفصل، Verify Token منفصل، Google Sheet منفصل مملوك للعيادة، و Google Sheets Credential منفصل باسم "Google Sheets — Dr Mona" — ومبيشاركش أبدًا Sheet الليدز بتاع الوكالة (`GOOGLE_SHEET_LEADS_ID`) ولا توكن الوكالة (`META_PAGE_ACCESS_TOKEN`) ولا Credential الوكالة. فرع التحقق GET (`hub.challenge`) موجود زي Workflow 02 بالظبط، بس بتوكن التحقق الخاص بد. منى.
**التفعيل يحتاج من المستخدم:** Page Access Token لصفحة د. منى + اشتراك Webhook في Meta App + إنسان من فريق العيادة يرد على صفوف `NEEDS_HUMAN` في Sheets. من غيرهم الـ Workflow ميتفعّلش — ومفيش أي قيمة من دي مخترعة هنا.

## 15 — Video Cutter Brief (Agency OS — MARKETING, role #3)

**الملف:** `15-video-cutter-brief.json`
**الـ Trigger:** Webhook داخلي `POST /webhook/video-cutter-brief` (Header Auth).
**العقد (10):** Webhook → Code (تحقق وتطبيع + فحص كلمات محظورة) → IF (بريف صالح؟ — غير الصالح = تنبيه داخلي فقط) → IF (يحتاج مراجعة بشرية؟ — سعر/وعد علاج/علاج طبيعي = تنبيه `NEEDS_HUMAN` بلا مسودة AI) → OpenAI (مسودة مقترحات قص: هوك أول ثانيتين + كابشن + هاشتاجات) → Edit Fields → Google Sheets (تبويب `Video Cutter Log`، حالة PENDING APPROVAL) → Gmail **مسودة** للمراجعة البشرية.
**⚠️ بوابة بشرية:** الـ Workflow يقترح فقط — لا يقصّ ولا يرندر ولا ينشر أي فيديو. المحرر البشري يختار المقاطع ويقصّها (ffmpeg / OpenShorts بعد قرار الاستضافة) وينشر بنفسه. لا ترانسكريبت = لا مقترحات (لا طوابع زمنية مخترعة)، وإقرار المُرسل بعدم وجود أسماء مرضى (`no_patient_names_confirmed`) شرط أساسي.
**الإعداد:** Credentials: OpenAI + Google Sheets + Gmail + Header Auth للـ Webhook. ENV: `OPENAI_MODEL` ،`GOOGLE_SHEET_VIDEO_CUTTER_ID` ،`TEAM_ALERT_EMAIL`. أنشئ تبويب `Video Cutter Log` (tenant, title, source_url, language, platforms, proposals, status, created_at).
**الاختبار:** POST تجريبي `{"tenant":"agency","source_url":"https://…","title":"…","transcript":"…","no_patient_names_confirmed":true}` وتأكد من صف PENDING APPROVAL ومسودة Gmail (لا نشر). الحالة: مُتحقق ثابتًا وتجريبيًا ببيانات عينة 2026-12-23؛ لم يُستورد على n8n حي بعد.

## 16 — Ad Angle Research (Agency OS — MARKETING, role #4)

**الملف:** `16-ad-angle-research.json`
**الـ Trigger:** Webhook داخلي `POST /webhook/ad-angle-research` (Header Auth).
**العقد (10):** Webhook → Code (تحقق وتطبيع + فحص كلمات محظورة) → IF (بريف صالح؟ — غير الصالح = تنبيه داخلي فقط) → IF (يحتاج مراجعة بشرية؟ — سعر/خصم/وعد علاج/علاج طبيعي = تنبيه `NEEDS_HUMAN` بلا مسودة AI) → OpenAI (مسودة زوايا مرتبة بقوة دليل الجمهور: هوك أول ثانيتين + نص أساسي + فورمات + CTA + فحص مخاطر) → Edit Fields → Google Sheets (تبويب `Ad Angle Log`، حالة PENDING APPROVAL) → Gmail **مسودة** للمراجعة البشرية.
**⚠️ بوابة بشرية:** الـ Workflow يقترح زوايا فقط — لا يطلق ولا يعدّل ولا يصرف على أي إعلان. الإنسان يراجع ويعتمد ويطلق بنفسه. لا إشارات جمهور (أسئلة/اعتراضات مُعاد صياغتها، 100 حرف على الأقل) = لا زوايا، وإقرارا المُرسل بعدم وجود أسماء مرضى (`no_patient_names_confirmed`) وبإعادة صياغة الإشارات بلا نص حرفي من عميل (`signals_paraphrased_confirmed`) شرطان أساسيان. الأسعار من المالك فقط ولا تُخترع هنا.
**الإعداد:** Credentials: OpenAI + Google Sheets + Gmail + Header Auth للـ Webhook. ENV: `OPENAI_MODEL` ،`GOOGLE_SHEET_AD_ANGLES_ID` ،`TEAM_ALERT_EMAIL`. أنشئ تبويب `Ad Angle Log` (tenant, service, audience, market, language, angles, status, created_at).
**الاختبار:** POST تجريبي `{"tenant":"agency","service":"…","audience":"…","audience_signals":"…","no_patient_names_confirmed":true,"signals_paraphrased_confirmed":true}` وتأكد من صف PENDING APPROVAL ومسودة Gmail (لا إطلاق). الحالة: مُتحقق ثابتًا وتجريبيًا ببيانات عينة 2026-12-24 (صالح/غير صالح/`NEEDS_HUMAN`)؛ لم يُستورد على n8n حي بعد.

## 17 — Call Booker (Agency OS — SALES, role #6)

**الملف:** `17-call-booker.json`
**الـ Trigger:** Webhook داخلي `POST /webhook/call-booker` (Header Auth).
**العقد (10):** Webhook → Code (تحقق وتطبيع + فحص كلمات محظورة) → IF (بريف صالح؟ — غير الصالح = تنبيه داخلي فقط) → IF (يحتاج مراجعة بشرية؟ — طبي/عيادة/سعر/خصم/وعد علاج/علاج طبيعي = تنبيه `NEEDS_HUMAN` بلا مسودة AI) → OpenAI (مسودة رسالة اقتراح مواعيد) → Edit Fields → Google Sheets (تبويب `Call Booker Log`، حالة PENDING APPROVAL) → Gmail **مسودة** للمراجعة البشرية.
**⚠️ بوابة بشرية:** الـ Workflow يصيغ مسودة فقط — لا يرسل لليد، لا يؤكد حجزًا، ولا يقرأ أو يعدّل أي تقويم. المواعيد المقترحة يزوّدها الإنسان بعد فحص تقويم الفريق (نافذتان على الأقل، مع المنطقة الزمنية) ولا تُخترع هنا؛ الإنسان يعيد فحص التقويم ويعتمد ويرسل بنفسه، والتأكيد النهائي بعد رد الليد وبيد إنسان. وكالة فقط — حجز العيادة/المحتوى الطبي لا يعمل هنا أبدًا ويروح `NEEDS_HUMAN`. إقرارات المُرسل شرط أساسي: عدم وجود أسماء مرضى (`no_patient_names_confirmed`)، موافقة الليد على التواصل (`consent_to_contact_confirmed`)، وفحص الإنسان للتقويم (`windows_checked_by_human_confirmed`).
**الإعداد:** Credentials: OpenAI + Google Sheets + Gmail + Header Auth للـ Webhook. ENV: `OPENAI_MODEL` ،`GOOGLE_SHEET_CALL_BOOKER_ID` ،`TEAM_ALERT_EMAIL`. أنشئ تبويب `Call Booker Log` (tenant, lead_name, lead_contact, service_interest, preferred_channel, language, timezone, duration_minutes, proposed_windows, draft, status, created_at).
**الاختبار:** POST تجريبي `{"tenant":"agency","lead_name":"…","lead_email":"…","service_interest":"Meta Ads","preferred_channel":"phone","language":"ar","timezone":"Africa/Cairo","proposed_windows":["…","…"],"no_patient_names_confirmed":true,"consent_to_contact_confirmed":true,"windows_checked_by_human_confirmed":true}` وتأكد من صف PENDING APPROVAL ومسودة Gmail (لا إرسال لليد). الحالة: مُتحقق ثابتًا وتجريبيًا ببيانات عينة 2026-12-25 (صالح/غير صالح/`NEEDS_HUMAN`)؛ لم يُستورد على n8n حي بعد.

## 18 — Proposal Writer (Agency OS — SALES, role #7)

**الملف:** `18-proposal-writer.json`
**الـ Trigger:** Webhook داخلي `POST /webhook/proposal-writer` (Header Auth).
**العقد (10):** Webhook → Code (تحقق وتطبيع + فحص كلمات محظورة) → IF (بريف صالح؟ — غير الصالح = تنبيه داخلي فقط) → IF (يحتاج مراجعة بشرية؟ — سعر خارج `price_lines`/خصم/طبي/عيادة/وعد علاج/علاج طبيعي = تنبيه `NEEDS_HUMAN` بلا مسودة AI) → OpenAI (مسودة عرض: نطاق بشري كما هو + أسعار مالك حرفيًا أو placeholder) → Edit Fields → Google Sheets (تبويب `Proposal Log`، حالة PENDING APPROVAL) → Gmail **مسودة** للمراجعة البشرية.
**⚠️ بوابة بشرية:** الـ Workflow يصيغ مسودة فقط — لا يرسل لليد أبدًا. الأسعار من المالك فقط ولا تُخترع: إما `price_mode: "owner_supplied"` مع سطور أسعار `price_lines` يزوّدها المالك وتُنسخ حرفيًا بلا إجماليات ولا حسابات، أو `price_mode: "to_be_confirmed_by_owner"` بلا سطور أسعار فتخرج المسودة بـ placeholder `[PRICE TO BE CONFIRMED BY OWNER]` وبلا أي رقم. النطاق والموعد يزوّدهما الإنسان ولا يُخترعان (موعد غائب = placeholder). وكالة فقط — المحتوى الطبي/العيادة يروح `NEEDS_HUMAN`. إقرارات المُرسل شرط أساسي: عدم وجود أسماء مرضى (`no_patient_names_confirmed`)، نطاق بشري (`scope_supplied_by_human_confirmed`)، وأسعار من المالك (`prices_from_owner_confirmed` عند وجود أسعار).
**الإعداد:** Credentials: OpenAI + Google Sheets + Gmail + Header Auth للـ Webhook. ENV: `OPENAI_MODEL` ،`GOOGLE_SHEET_PROPOSALS_ID` ،`TEAM_ALERT_EMAIL`. أنشئ تبويب `Proposal Log` (tenant, lead_name, lead_contact, company, service, language, scope_items, price_mode, price_lines, draft, status, created_at).
**الاختبار:** POST تجريبي `{"tenant":"agency","lead_name":"…","lead_email":"…","service":"Meta Ads management","scope_items":["…"],"price_mode":"to_be_confirmed_by_owner","language":"ar","no_patient_names_confirmed":true,"scope_supplied_by_human_confirmed":true}` وتأكد من صف PENDING APPROVAL ومسودة Gmail (لا إرسال لليد، ولا رقم سعر في المسودة). الحالة: مُتحقق ثابتًا وتجريبيًا ببيانات عينة 2026-12-26 (صالح بأسعار مالك/صالح بـ placeholder/غير صالح/`NEEDS_HUMAN`)؛ لم يُستورد على n8n حي بعد.

## 19 — Invoice Reminder (Agency OS — OPS + FINANCE, role #9)

**الملف:** `19-invoice-reminder.json`
**الـ Trigger:** Webhook داخلي `POST /webhook/invoice-reminder` (Header Auth).
**العقد (10):** Webhook → Code (تحقق وتطبيع + فحص كلمات محظورة) → IF (بريف صالح؟ — غير الصالح = تنبيه داخلي فقط) → IF (يحتاج مراجعة بشرية؟ — سعر خارج `amount_line`/رابط دفع/خصم/تهديد قانوني/طبي/عيادة/وعد علاج/علاج طبيعي = تنبيه `NEEDS_HUMAN` بلا مسودة AI) → OpenAI (مسودة تذكير: تفاصيل فاتورة بشرية كما هي + مبلغ مالك حرفيًا أو placeholder) → Edit Fields → Google Sheets (تبويب `Invoice Reminder Log`، حالة PENDING APPROVAL) → Gmail **مسودة** للمراجعة البشرية.
**⚠️ بوابة بشرية:** الـ Workflow يصيغ مسودة فقط — لا يرسل للعميل أبدًا ولا يحصّل دفعًا. المبالغ من المالك فقط ولا تُخترع: إما `amount_mode: "owner_supplied"` مع سطر مبلغ `amount_line` يزوّده المالك ويُنسخ حرفيًا بلا إجماليات ولا حسابات ولا غرامة تأخير، أو `amount_mode: "to_be_confirmed_by_owner"` بلا سطر مبلغ فتخرج المسودة بـ placeholder `[AMOUNT TO BE CONFIRMED BY OWNER]` وبلا أي رقم. رقم الفاتورة وموعد الاستحقاق يزوّدهما الإنسان ولا يُخترعان (موعد غائب = placeholder)، وأي رابط دفع يضعه الإنسان يدويًا بعد المراجعة — وجود رابط في البريف يروح `NEEDS_HUMAN`. وكالة فقط — المحتوى الطبي/العيادة يروح `NEEDS_HUMAN`. إقرارات المُرسل شرط أساسي: عدم وجود أسماء مرضى (`no_patient_names_confirmed`)، تفاصيل فاتورة بشرية (`invoice_details_supplied_by_human_confirmed`)، ومبالغ من المالك (`amounts_from_owner_confirmed` عند وجود مبلغ).
**الإعداد:** Credentials: OpenAI + Google Sheets + Gmail + Header Auth للـ Webhook. ENV: `OPENAI_MODEL` ،`GOOGLE_SHEET_INVOICES_ID` ،`TEAM_ALERT_EMAIL`. أنشئ تبويب `Invoice Reminder Log` (tenant, client_name, client_contact, company, invoice_ref, service_description, due_date, reminder_stage, language, amount_mode, amount_line, draft, status, created_at).
**الاختبار:** POST تجريبي `{"tenant":"agency","client_name":"…","client_email":"…","invoice_ref":"INV-…","service_description":"…","amount_mode":"to_be_confirmed_by_owner","language":"ar","no_patient_names_confirmed":true,"invoice_details_supplied_by_human_confirmed":true}` وتأكد من صف PENDING APPROVAL ومسودة Gmail (لا إرسال للعميل، ولا رقم مبلغ في المسودة). الحالة: مُتحقق ثابتًا وتجريبيًا ببيانات عينة 2026-12-27 (صالح بمبلغ مالك/صالح بـ placeholder/غير صالح/`NEEDS_HUMAN`)؛ لم يُستورد على n8n حي بعد.

## 20 — Contract Drafter (Agency OS — ADMIN, role #12)

**الملف:** `20-contract-drafter.json`
**الـ Trigger:** Webhook داخلي `POST /webhook/contract-drafter` (Header Auth).
**العقد (10):** Webhook → Code (تحقق وتطبيع + فحص كلمات محظورة) → IF (بريف صالح؟ — غير الصالح = تنبيه داخلي فقط) → IF (يحتاج مراجعة بشرية؟ — سعر خارج `fee_line`/رابط توقيع/بند قانوني خارج القالب/خصم/طبي/عيادة/وعد علاج/علاج طبيعي = تنبيه `NEEDS_HUMAN` بلا مسودة AI) → OpenAI (مسودة عقد: قالب بشري يُنسخ حرفيًا + رسوم مالك حرفيًا أو placeholder) → Edit Fields → Google Sheets (تبويب `Contract Log`، حالة PENDING APPROVAL) → Gmail **مسودة** لمراجعة المحامي/المالك.
**⚠️ بوابة بشرية:** الـ Workflow يصيغ مسودة فقط — لا يرسل للعميل أبدًا ولا يوقّع ولا يرسل للتوقيع الإلكتروني. القالب يزوّده الإنسان إلزاميًا ويُنسخ بندًا بندًا كما هو — لا بند يُكتب من الصفر ولا يُعاد صياغته. الرسوم من المالك فقط ولا تُخترع: إما `fee_mode: "owner_supplied"` مع سطر رسوم `fee_line` يزوّده المالك ويُنسخ حرفيًا بلا إجماليات ولا حسابات، أو `fee_mode: "to_be_confirmed_by_owner"` بلا سطر رسوم فتخرج المسودة بـ placeholder `[FEE TO BE CONFIRMED BY OWNER]` وبلا أي رقم. المدة يزوّدها الإنسان ولا تُخترع (مدة غائبة = placeholder)، وأي بند جزائي/مسؤولية/قانون حاكم يأتي فقط من قالب الإنسان — ذكره خارج القالب يروح `NEEDS_HUMAN`. محامٍ/مالك يراجع المسودة مقابل القالب الأصلي قبل أي إرسال أو توقيع. وكالة فقط — المحتوى الطبي/العيادة يروح `NEEDS_HUMAN`. إقرارات المُرسل شرط أساسي: عدم وجود أسماء مرضى (`no_patient_names_confirmed`)، قالب بشري (`template_supplied_by_human_confirmed`)، ورسوم من المالك (`fees_from_owner_confirmed` عند وجود رسوم).
**الإعداد:** Credentials: OpenAI + Google Sheets + Gmail + Header Auth للـ Webhook. ENV: `OPENAI_MODEL` ،`GOOGLE_SHEET_CONTRACTS_ID` ،`TEAM_ALERT_EMAIL`. أنشئ تبويب `Contract Log` (tenant, client_name, client_contact, company, contract_type, service_description, term, language, fee_mode, fee_line, draft, status, created_at).
**الاختبار:** POST تجريبي `{"tenant":"agency","client_name":"…","client_email":"…","contract_type":"service_agreement","template_text":"…","service_description":"…","fee_mode":"to_be_confirmed_by_owner","language":"ar","no_patient_names_confirmed":true,"template_supplied_by_human_confirmed":true}` وتأكد من صف PENDING APPROVAL ومسودة Gmail (لا إرسال للعميل، ولا رقم رسوم في المسودة). الحالة: مُتحقق ثابتًا وتجريبيًا ببيانات عينة 2026-12-28 (صالح برسوم مالك/صالح بـ placeholder/غير صالح/`NEEDS_HUMAN`)؛ لم يُستورد على n8n حي بعد.

## 21 — Spend Watcher (Agency OS — OPS + FINANCE, role #10)

**الملف:** `21-spend-watcher.json`
**الـ Trigger:** Webhook داخلي `POST /webhook/spend-watcher` (Header Auth).
**العقد (10):** Webhook → Code (تحقق وتطبيع + فحص كلمات محظورة) → IF (بريف صالح؟ — غير الصالح = تنبيه داخلي فقط) → IF (يحتاج مراجعة بشرية؟ — سعر خارج `spend_line`/بيانات بطاقة أو بنك/رابط فوترة/طلب إلغاء أو ترقية اشتراك/خصم/طبي/عيادة/وعد علاج/علاج طبيعي = تنبيه `NEEDS_HUMAN` بلا مسودة AI) → OpenAI (مسودة تنبيه للمالك: أرقام مالك حرفيًا أو placeholder + قائمة فحص يدوي عامة) → Edit Fields → Google Sheets (تبويب `Spend Watcher Log`، حالة PENDING APPROVAL) → Gmail **مسودة** لمراجعة المالك.
**⚠️ بوابة بشرية:** الـ Workflow يصيغ مسودة تنبيه فقط — لا يصرف ولا يشتري ولا يلغي/يرقّي/يخفّض أي اشتراك ولا يدخل حسابات الأدوات. المبالغ والحدود من المالك فقط ولا تُخترع: إما `spend_mode: "owner_supplied"` مع سطر أرقام `spend_line` يزوّده المالك ويُنسخ حرفيًا بلا إجماليات ولا حسابات ولا نسب، أو `spend_mode: "to_be_confirmed_by_owner"` بلا سطر أرقام فتخرج المسودة بـ placeholder `[SPEND TO BE CONFIRMED BY OWNER]` وبلا أي رقم. الأداة والفترة يزوّدهما الإنسان ولا يُخترعان، ولا موعد تجديد يُخترع — المالك يراجع صفحة فوترة الأداة بنفسه ويقرر ويتصرف يدويًا. وكالة فقط — المحتوى الطبي/العيادة وبيانات الدفع تروح `NEEDS_HUMAN`. إقرارات المُرسل شرط أساسي: عدم وجود أسماء مرضى (`no_patient_names_confirmed`)، عدم وجود بيانات دفع (`no_payment_data_confirmed`)، أرقام بشرية (`figures_supplied_by_human_confirmed`)، ومبالغ من المالك (`amounts_from_owner_confirmed` عند وجود أرقام).
**الإعداد:** Credentials: OpenAI + Google Sheets + Gmail + Header Auth للـ Webhook. ENV: `OPENAI_MODEL` ،`GOOGLE_SHEET_SPEND_ID` ،`TEAM_ALERT_EMAIL`. أنشئ تبويب `Spend Watcher Log` (tenant, tool_name, category, period, language, spend_mode, spend_line, draft, status, created_at).
**الاختبار:** POST تجريبي `{"tenant":"agency","tool_name":"…","category":"subscription","period":"…","spend_mode":"to_be_confirmed_by_owner","language":"ar","no_patient_names_confirmed":true,"no_payment_data_confirmed":true,"figures_supplied_by_human_confirmed":true}` وتأكد من صف PENDING APPROVAL ومسودة Gmail (لا صرف ولا تعديل اشتراك، ولا رقم مبلغ في المسودة). الحالة: مُتحقق ثابتًا وتجريبيًا ببيانات عينة 2026-12-29 (صالح بأرقام مالك/صالح بـ placeholder/غير صالح/`NEEDS_HUMAN`)؛ لم يُستورد على n8n حي بعد.

## 22 — Calendar Guard (Agency OS — CALENDAR, role #13)

**الملف:** `22-calendar-guard.json`
**الـ Trigger:** Webhook داخلي `POST /webhook/calendar-guard` (Header Auth).
**العقد (10):** Webhook → Code (تحقق وتطبيع + حساب تعارضات وفجوات حرة من نطاقات بشرية فقط + فحص كلمات محظورة) → IF (بريف صالح؟ — غير الصالح = تنبيه داخلي فقط) → IF (يحتاج مراجعة بشرية؟ — طلب تأكيد/حجز/إلغاء/نقل اجتماع أو رابط أو سعر/خصم/طبي/عيادة/وعد علاج/علاج طبيعي = تنبيه `NEEDS_HUMAN` بلا مسودة AI) → OpenAI (مسودة تنبيه تعارض + مقترح وقت تركيز داخل فجوة حرة محسوبة فقط) → Edit Fields → Google Sheets (تبويب `Calendar Guard Log`، حالة PENDING APPROVAL) → Gmail **مسودة** لمراجعة الإنسان.
**⚠️ بوابة بشرية:** الـ Workflow يصيغ مسودة تنبيه فقط — لا يقرأ ولا يعدّل أي تقويم حقيقي، ولا يؤكد ولا يحجز ولا ينقل ولا يلغي أي اجتماع، ولا يرسل لعملاء؛ الإنسان يراجع المسودة ويعدّل تقويمه بنفسه. كل وقت من مدخلات بشرية حرفيًا (`busy_blocks` و`proposed_blocks` نطاقات `HH:MM-HH:MM` سطرًا سطرًا، و`day_window` و`timezone` و`day_label` يزوّدها الإنسان) ولا وقت ولا تاريخ ولا منطقة زمنية تُخترع، والتعارضات والفجوات الحرة محسوبة من النطاقات المزوّدة فقط. وكالة فقط — جدولة العيادة/الطبية تروح `NEEDS_HUMAN`. إقرارا المُرسل شرط أساسي: عدم وجود أسماء مرضى (`no_patient_names_confirmed`) وجدول بشري (`schedule_supplied_by_human_confirmed`).
**الإعداد:** Credentials: OpenAI + Google Sheets + Gmail + Header Auth للـ Webhook. ENV: `OPENAI_MODEL` ،`GOOGLE_SHEET_CALENDAR_ID` ،`TEAM_ALERT_EMAIL`. أنشئ تبويب `Calendar Guard Log` (tenant, owner_name, timezone, day_label, day_window, busy_blocks, proposed_blocks, focus_request, conflicts, free_gaps, language, draft, status, created_at).
**الاختبار:** POST تجريبي `{"tenant":"agency","owner_name":"…","timezone":"Africa/Cairo","day_label":"…","day_window":"09:00-17:00","busy_blocks":"09:00-10:00 standup","proposed_blocks":"09:30-10:30 client call","focus_request":"2 hours deep work","language":"ar","no_patient_names_confirmed":true,"schedule_supplied_by_human_confirmed":true}` وتأكد من صف PENDING APPROVAL ومسودة Gmail (لا تقويم قُرئ أو عُدّل، ولا موعد تأكد). الحالة: مُتحقق ثابتًا وتجريبيًا ببيانات عينة 2026-12-29 (تعارض/بلا تعارض/غير صالح/`NEEDS_HUMAN`)؛ لم يُستورد على n8n حي بعد.

## 26 — Security Alert Monitor (Agency OS — OPS, role #31)

**الملف:** `26-security-alert-monitor.json`
**الـ Trigger:** Webhook داخلي `POST /webhook/security-alert-monitor` (Header Auth).
**العقد (10):** Webhook → Code (تحقق وتطبيع + فحص كلمات محظورة) → IF (بريف صالح؟ — غير الصالح = تنبيه داخلي فقط) → IF (يحتاج مراجعة بشرية؟ — خطورة `critical` أو قيمة اعتماد/بيانات دفع/رابط/طلب إغلاق تنبيه أو إلغاء أو تدوير أو تغيير صلاحيات/سعر/خصم/طبي/عيادة/وعد علاج/علاج طبيعي = تنبيه `NEEDS_HUMAN` فوري بلا مسودة AI) → OpenAI (مسودة تقرير تنبيه أمني: نص التنبيه البشري كما هو + قائمة فحص يدوي عامة) → Edit Fields → Google Sheets (تبويب `Security Alert Log`، حالة PENDING APPROVAL) → Gmail **مسودة** لمراجعة الإنسان.
**⚠️ بوابة بشرية:** الـ Workflow يصيغ مسودة تقرير فقط — لا يدخل أي حساب، ولا يقرأ GitHub/Dependabot/تنبيهات تسجيل الدخول بنفسه، ولا يغلق ولا يرفض أي تنبيه، ولا يغيّر صلاحيات، ولا يلغي ولا يدوّر أي اعتماد، ولا يستنتج أن حسابًا آمن أو مخترق؛ الإنسان يفتح الكونسول الرسمي بنفسه (بلا روابط ملصقة)، يتحقق من التنبيه هناك، ويقرر ويتصرف يدويًا. كل حقيقة من مدخلات بشرية حرفيًا (`source` و`asset_name` و`alert_title` و`alert_summary` و`severity_supplied` و`observed_at_label`) ولا خطورة ولا تاريخ ولا إصدار ولا معرّف يُخترع، والخطورة `critical` تروح `NEEDS_HUMAN` مباشرة حتى لا تنتظر مسودة. وكالة فقط — تنبيهات العيادة/الطبية تروح `NEEDS_HUMAN`. إقرارات المُرسل شرط أساسي: عدم وجود أسماء مرضى (`no_patient_names_confirmed`)، عدم وجود أسرار (`no_secrets_confirmed`)، وتنبيهات بشرية (`alerts_supplied_by_human_confirmed`).
**الإعداد:** Credentials: OpenAI + Google Sheets + Gmail + Header Auth للـ Webhook. ENV: `OPENAI_MODEL` ،`GOOGLE_SHEET_SECURITY_ALERTS_ID` ،`TEAM_ALERT_EMAIL`. أنشئ تبويب `Security Alert Log` (tenant, source, asset_name, alert_title, alert_summary, severity_supplied, observed_at_label, language, draft, status, created_at).
**الاختبار:** POST تجريبي `{"tenant":"agency","source":"dependabot","asset_name":"agency repo","alert_title":"…","alert_summary":"…","severity_supplied":"medium","observed_at_label":"…","language":"ar","no_patient_names_confirmed":true,"no_secrets_confirmed":true,"alerts_supplied_by_human_confirmed":true}` وتأكد من صف PENDING APPROVAL ومسودة Gmail (لا حساب فُتح ولا تنبيه أُغلق). الحالة: مُتحقق ثابتًا وتجريبيًا ببيانات عينة 2026-12-30 (صالح/حرج `NEEDS_HUMAN`/قيمة اعتماد/غير صالح)؛ لم يُستورد على n8n حي بعد.

## 25 — Secretary Assistant (Agency OS — ADMIN, role #33)

**الملف:** `25-secretary-assistant.json` (الترقيم 25 لأن 15–24 محجوزة لطابور المرحلة 2؛ 15 = قاطع الفيديو)
**الـ Trigger:** Webhook داخلي `POST /webhook/secretary-request` (Header Auth) + جدولة يومية 08:00 بتوقيت القاهرة.
**العقد (15):** Webhook → Code (تحقق وتطبيع) → IF (طلب صالح؟ — غير الصالح = تنبيه داخلي فقط) → IF (محضر؟) → OpenAI (مسودة محضر + إجراءات، أو اقتراح اجتماع/تذكير) → Edit Fields → Google Sheets (تبويب `Secretary Log`، حالة PENDING APPROVAL) → Gmail **مسودة** للمراجعة البشرية. والفرع اليومي: Schedule → Sheets (قراءة `Secretary Actions`) → Code (فلترة المتأخر) → IF → تنبيه إيميل داخلي عند وجود متأخرات فقط.
**⚠️ بوابة بشرية:** لا إرسال خارجي ولا تأكيد موعد ولا تعديل تقويم داخل الـ Workflow — الإنسان يراجع كل مسودة ويرسلها بنفسه. لا بيانات مرضى: أي محتوى طبي في المدخلات يجعل المخرجات `NEEDS_HUMAN` فقط.
**الإعداد:** Credentials: OpenAI + Google Sheets + Gmail + Header Auth للـ Webhook. ENV: `OPENAI_MODEL` ،`GOOGLE_SHEET_SECRETARY_ID` ،`TEAM_ALERT_EMAIL`. أنشئ تبويبين: `Secretary Log` (type, title, requester_name, requester_email, draft, status, created_at) و`Secretary Actions` (action, owner, due_date, status).
**الاختبار:** POST تجريبي `{"type":"minutes","title":"اجتماع تجريبي","notes":"..."}` وتأكد من صف PENDING APPROVAL ومسودة Gmail (لا إيميل مُرسل). الحالة: مُتحقق ثابتًا وتجريبيًا ببيانات عينة 2026-12-20؛ لم يُستورد على n8n حي بعد.

---

## خطوات عامة بعد الاستيراد (لكل Workflow)

1. افتح الـ Workflow في n8n → اربط كل عقدة ملونة بالأحمر بـ Credential موجود.
2. عدّل الـ ENV في `.env` وأعد تشغيل `docker compose up -d` إن كنت Self-Hosted.
3. اضغط **Execute Workflow** للاختبار → راجع **Executions**.
4. فعّل الـ Workflow (التبديل **Active** أعلى اليمين).
5. راقب أول تنفيذ حقيقي، ثم راجع **Executions** أسبوعيًا.
