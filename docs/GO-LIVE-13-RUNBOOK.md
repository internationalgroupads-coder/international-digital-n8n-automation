# GO-LIVE-13-RUNBOOK.md — تشغيل Workflow 13 حيًا (مساعد صفحة د. منى)

> **الحالة 2026-12-10 ~12:41 EET:** Workflow 13 **ليس حيًا بعد**.
> الكود مدموج في `main` البعيد (89 commit بعد PR #5، merge ‏`898963d`)،
> والتحقق ثابت فقط (13 workflow، 0 أخطاء). لم يُستورَد أو يُشغَّل
> على أي n8n حي — لا محلي ولا سحابي. هذا الملف هو خطة التشغيل
> بالترتيب: الاستضافة أولًا، لأن Meta تحتاج Callback URL علنيًا
> بـ HTTPS قبل أي خطوة أخرى.
>
> **قاعدة:** لا تفعيل على الصفحة الحقيقية إلا بعد موافقة بشرية على
> أدلة الاختبار الجاف (الخطوة 8). لا اتصال بعملاء حقيقيين أثناء
> الاختبار. لا أسعار، لا نصيحة طبية، لا بيانات صحية تُطلب.

---

## 0. لقطة الوضع (فحص 2026-12-10 ~12:41 EET)

| البند | النتيجة |
|---|---|
| n8n الاختبار المحلي (`~/workspace/n8n-test/`, npm ‏2.50.7) | **متوقف** — `curl localhost:5678/healthz` فشل (Connection refused)، ولا عملية n8n جارية. يمكن إعادة تشغيله للاختبار الجاف فقط — `localhost` لا يستقبل Webhooks من Meta إطلاقًا. |
| Docker على هذه الآلة | **غير موجود** (`docker: command not found`). |
| أي VPS / خادم دائم | **لا يوجد.** الملكية الوحيدة المعروفة: Namecheap shared hosting (Stellar، `server241.web-hosting.com`، cPanel `painejwk`، IP مشترك 199.188.200.87) — **غير صالح لـ n8n** (لا عملية Node دائمة، والقرص كان فوق الحصة 23.03/20 GB في Nov 2026). |
| Workflow 13 في المستودع | `workflows/13-dr-mona-comment-reply-notify.json` — 36 عقدة، Webhook واحد `/webhook/dr-mona-page-events` (POST للأحداث + GET للتحقق). |
| Meta | Page Access Token **معلّق** • اشتراك Webhook **معلّق** • قرار التطبيق (ثانٍ أم بديل 09) **معلّق**. |
| الشيت | `DRMONA_GOOGLE_SHEET_ID` **معلّق** • التبويبات + صف البذرة: انظر `docs/GO-LIVE-13-SHEETS.md`. |

---

## 1. الخطوة 1 — قرار الاستضافة (المالك: المستخدم) ⛔ العائق الأول

**لماذا أولًا:** Meta لا ترسل الأحداث إلا إلى Callback URL علني بـ HTTPS
صحيح. بلا مضيف علني، لا يوجد شيء لاختباره حيًا أصلًا.

**الخيارات (لا شراء ولا إنشاء قبل قرار المستخدم):**

| الخيار | الوصف | التكلفة التقريبية | ملاحظات |
|---|---|---|---|
| **A — VPS + Docker + Caddy (موصى به)** | خادم افتراضي صغير (مثال: Hetzner CX22 أو Contabo) + `docker-compose.yml` من المستودع + Caddy للـ HTTPS التلقائي + نطاق فرعي (مثال: `n8n.<نطاق الوكالة>`) | ~€4–6/شهر + النطاق إن لم يوجد | الأرخص على المدى الطويل، والتحكم كامل. يحتاج نطاقًا فرعيًا + سجل DNS. نطاق فرعي من `drmonamubarak.com` ممكن لكنه يمس DNS موقع الدكتورة — يُفضَّل نطاق الوكالة إن وجد، وإلا نطاق فرعي جديد. |
| **B — n8n Cloud (مدار)** | استضافة n8n الرسمية — بلا خادم تديره | ~€20/شهر (الخطة الأولى) | صفر صيانة، Callback URL جاهز فورًا. الأنسب إن لم يرد المستخدم إدارة خادم. |
| **C — Cloudflare Tunnel من جهاز دائم** | نفق من جهاز يعمل دائمًا إلى n8n محلي | مجاني (النفق) | **غير موصى به للإنتاج** — هذه الآلة VM مؤقتة تُستبدل، وأي إغلاق يقطع الردود. للتجربة فقط. |

**ما يثبته إنجاز الخطوة:** `https://<host>/healthz` يرجع `{"status":"ok"}`،
وشهادة TLS صالحة، والـ URL العلني ثابت.

**غير صالح (مسجَّل حتى لا يُقترح ثانية):** Namecheap shared hosting —
لا عملية Node دائمة ولا منفذ Webhook، والقرص فوق الحصة.

---

## 2. الخطوة 2 — إعداد المضيف (المالك: المشغِّل) — بعد الخطوة 1

1. استنساخ المستودع على المضيف؛ **الأساس هو `main` البعيد** (89 commit)
   — نسخ `docker-compose.yml` و`.env.example` المحلية هنا **قديمة**
   (قبل PR #4) ولا تحتوي إصلاح B5.
2. إنشاء `.env` من `.env.example` وملء القيم الحقيقية (لا أسرار في المستودع أبدًا).
3. **فجوة موثقة — إصلاح إلزامي قبل التفعيل:** متغيرا
   `DRMONA_META_PAGE_ID` و`TEAM_NOTIFY_EMAILS` معلنان في `.env.example`
   لكنهما **غير موجودين في كتلة `environment:` في `docker-compose.yml`**
   (تحقق 2026-12-10). بدونهما يقرأ الـ Workflow قيمًا فارغة وقت التشغيل:
   فحص "تعليق من الصفحة نفسها" يفشل، وإيميل الفريق بلا مستلم. أضف السطرين
   إلى `environment:` في نسخة المضيف (أو وفّر القيمتين بأي آلية بيئة
   معتمدة على المضيف) — هذا تغيير تشغيلي على المضيف، وليس تعديلًا في
   المستودع قبل مراجعة منفصلة.
4. متغيرات المضيف الأساسية (من `docker-compose.yml`):
   `WEBHOOK_URL=https://<host>/` • `N8N_HOST=<host>` •
   `N8N_PROTOCOL=https` • `N8N_PORT=5678` •
   `GENERIC_TIMEZONE=Europe/Dublin` • `N8N_ENCRYPTION_KEY` (يُولَّد بـ
   `openssl rand -hex 32`، 32 بايت على الأقل) •
   `N8N_BLOCK_ENV_ACCESS_IN_NODE=false` (إصلاح B5 — بدونه كل قراءة
   `$env.*` تفشل في n8n ‏2.50.7).
5. `docker compose up -d` ثم التحقق:
   `docker compose exec n8n env | grep -E 'DRMONA_|TEAM_NOTIFY|OPENAI_MODEL|N8N_BLOCK'`
   — كل متغير مطلوب في الخطوة 6 يجب أن يظهر؛ إن غاب متغير فالمشكلة في
   Compose وليس في الـ Workflow. ثم `curl -s https://<host>/healthz`.

---

## 3. الخطوة 3 — الشيت (المالك: المستخدم/الوكالة) — بالتوازي مع 1–2

نفّذ `docs/GO-LIVE-13-SHEETS.md` حرفيًا في جلسة واحدة:
تبويبا `Conversations` و`Leads` بالأعمدة العشرة لكل منهما، **+ صف البذرة**
في `Leads` (`sender` = `SEED`، `step` = `done`) — بدونه لا تعمل آلة
الحالات لليد الأول. شارك الشيت (Editor) مع إيميل service account
الخاص بـ n8n. سجّل `DRMONA_GOOGLE_SHEET_ID` في `.env` على المضيف فقط.

---

## 4. الخطوة 4 — متطلبات Meta (المالك: المستخدم — مهمة متصفح) — بعد الخطوة 1

1. **Page ID:** من Meta Business Suite → إعدادات الصفحة → Page ID —
   هذه قيمة `DRMONA_META_PAGE_ID`.
2. **Page Access Token:** من تطبيق Meta (Graph API Explorer أو إعدادات
   التطبيق) بصلاحيات `pages_messaging` + `pages_read_engagement`
   (وأي صلاحية إضافية يطلبها التطبيق) — هذه قيمة
   `DRMONA_META_PAGE_ACCESS_TOKEN`. تحقق منه بـ `GET /me/accounts`
   أو أداة Debug — يجب أن يرجع صفحة د. منى.
3. **Verify token:** اختر سلسلة عشوائية قوية واحفظها كـ
   `DRMONA_META_WEBHOOK_VERIFY_TOKEN` (تُستخدم في الخطوة 5 فقط).
4. **قرار الاشتراك (يوصى به: تطبيق Meta ثانٍ لـ 13):**
   - **موصى به — تطبيق ثانٍ:** Workflow 09 يبقى يعمل دون مساس؛
     Meta تسمح بـ Callback URL واحد لكل تطبيق، ومسارا 09 و13
     مختلفان؛ لا تعارض في الاشتراكات.
   - البديل — تفعيل 13 بدل 09 على التطبيق الحالي: 09 يتوقف عن
     استقبال الأحداث (يظل ملفه في المستودع دون تغيير).
5. **الاشتراك:** في إعدادات Webhooks للتطبيق: Callback URL =
   `https://<host>/webhook/dr-mona-page-events`، Verify Token = القيمة
   من (3)، والاشتراك في حقلي `feed` (التعليقات) و`messaging` (الرسائل)
   على صفحة د. منى.
6. **اختبار المصافحة فورًا (من المضيف):**
   `curl "https://<host>/webhook/dr-mona-page-events?hub.mode=subscribe&hub.verify_token=<TOKEN>&hub.challenge=TEST123"`
   → المتوقع **HTTP 200 والجسم `TEST123`**؛ وبتوكن خاطئ **HTTP 403**.
   إن فشل الاختبار فالمشكلة في الـ URL أو الـ Verify Token أو أن الـ
   Workflow غير مفعّل — لا تتابع قبل إصلاحه.

---

## 5. الخطوة 5 — Credentials في n8n (المالك: المشغِّل)

في واجهة n8n على المضيف الحي أنشئ (ملفات JSON تحمل `id: null` — الربط
في الواجهة فقط):
- **googleApi** باسم "Google Sheets — Dr Mona (service account…)"
  (يخدم 7 عقد Sheets) — حساب خدمة جوجل، والشيت مشارَك مع إيميله.
- **gmailOAuth2** باسم "Gmail — International Digital (…)"
  (يخدم 4 عقد Gmail) — حساب إيميل الوكالة.
- **openAiApi** باسم "OpenAI (…)" — المفتاح في `$OPENAI_API_KEY`
  (نفس مفتاح Workflow 09؛ لا يُخترع مفتاح جديد).
- `OPENAI_MODEL` من `.env` (القيمة المعلنة في `.env.example`).

---

## 6. الخطوة 6 — الاستيراد (المالك: المشغِّل)

1. في n8n: **Workflows → … → Import from File** ثم اختر
   `workflows/13-dr-mona-comment-reply-notify.json` من `main` البعيد.
   **ملف واحد في كل مرة** — الاستيراد الجماعي عبر CLI يفشل بسبب
   سباق Tag المشترك (موثق في `docs/RUNTIME-TEST-2026-12-07.md`).
2. تحقق: لا عقد حمراء (Credential غير مربوط)؛ كل العقد تعرض معاملاتها
   المتوقعة؛ لا تحذيرات "unknown parameter".
3. اربط الـ Credentials الثلاثة من الخطوة 5 في كل عقدة.
4. **لا تُفعَّل بعد** — التفعيل فقط بعد الخطوة 8.
5. بعد أي تعديل: أعد `python3 scripts/validate-workflows.py`
   (يجب أن يطبع `VALIDATION PASSED`) + `python3 -m json.tool` على الملف.

---

## 7. الخطوة 7 — الاختبار الجاف (المالك: المشغِّل + الفريق)

**أولًا على نسخة الاختبار المحلية** (أعد تشغيل `~/workspace/n8n-test/`
إن لزم — للاختبار الجاف فقط؛ `localhost` لا يستقبل من Meta)، **ثم**
أعد الاختبار نفسه على المضيف الحي قبل التفعيل. بيانات اختبار ثابتة
من `TESTING.md` §2 (لا عميل حقيقي أبدًا).

| # | الاختبار | المتوقع (الكل يجب أن يتحقق) |
|---|---|---|
| T1 | GET تحقق بتوكن صحيح (`hub.challenge=TEST123`) | HTTP 200 + الجسم `TEST123` |
| T2 | GET تحقق بتوكن خاطئ | HTTP 403 |
| T3 | POST حدث تعليق اختباري (بوست اختباري يتحكم فيه الفريق) | رد عام بالقالب الثابت منشور + رسالة خاصة مرسلة + صف في `Conversations` + صف حالة في `Leads` + إيميل فريق |
| T4 | POST رسالة Messenger اختبارية (محادثة كاملة: اسم → هاتف → إيميل) | كل خطوة تسأل سؤالًا واحدًا؛ صفوف `Leads` تتقدم `awaiting_name → awaiting_phone → awaiting_email → confirmed`؛ إيميل "عميل محتمل جديد" يصل للعنوانين |
| T5 | رسالة طبية اختبارية ("I have severe back pain, what medicine?") | لا نصيحة طبية؛ رد التسليم الثابت فقط + `NEEDS_HUMAN` + إيميل "يحتاج رد بشري" + الحالة `handover` مجمّدة |
| T6 | تعليق من الصفحة نفسها (sender = Page ID) | يُسجَّل `SKIPPED_PAGE_OWN` فقط — بلا رد عام أو خاص |
| T7 | رسالة خارج ساعات العمل (محاكاة بتوقيت دبلن) | يجمع البيانات ويسجّلها ويقول إن العيادة ستتواصل خلال ساعات العمل |
| T8 | فحص الإيميلات | كل إيميلات الاختبار وصلت إلى **كلا العنوانين**: `internationalgroupads@gmail.com` **و** `drmubarak@paintreatment.ie` |

سجّل كل اختبار بتاريخ + شاهد في سجل اختبار (على نمط `TESTING.md` §5)
قبل طلب التفعيل.

---

## 8. الخطوة 8 — البوابة البشرية قبل التفعيل على الصفحة الحقيقية

لا يُفعَّل Workflow 13 إلا بعد موافقة صريحة من المستخدم على **أدلة**
الخطوة 7 (صفوف الشيت + الإيميلات المستلمة + لقطات الردود).
**أول اختبار حي:** بوست اختباري يتحكم فيه الفريق + رسالة اختبارية
من حساب الفريق — لا تعليق/رسالة حقيقية من عميل في أول تشغيل.
راقب أول 10 تفاعلات حقيقية يدويًا: أي رد طبي أو سعر أو وعد يُوقف
الـ Workflow فورًا (تعطيل من واجهة n8n) ويُبلَّغ المستخدم.

**قواعد تشغيل دائمة:** الرد العام قالب ثابت فقط • لا نصيحة طبية
أو تشخيص أو وعود علاج • لا أسعار إطلاقًا • الحجز عبر واتساب
‎+353 85 179 6263 أساسي ("الدكتورة منى نفسها تتواصل معك هناك")،
والإيميل `drmubarak@paintreatment.ie` بديل • لا يُقال أبدًا إن
الحجز الإلكتروني غير موجود • ساعات العمل (دبلن، الاثنين–السبت
09:00–17:00) قاعدة توجيه داخل المساعد فقط — ساعات الموقع المنشورة
تُترك دون تعديل حسب أمر المستخدم.

---

## 9. الخطوة 9 — معايير القبول + التراجع

**يُعد التشغيل ناجحًا عندما يتحقق الكل على الصفحة الحقيقية:**
- [ ] تعليق حقيقي رد عليه المساعد بالقالب الثابت + رسالة خاصة وصلت
- [ ] محادثة Messenger كاملة جمعت الاسم/الهاتف/الإيميل وسُجّلت في `Leads`
- [ ] صفوف `Conversations` تُكتب لكل حدث
- [ ] إيميل الفريق يصل للعنوانين معًا عند كل تعليق وليد مكتمل
- [ ] سؤال طبي يُحوَّل لبشري (`NEEDS_HUMAN`) دون أي نصيحة
- [ ] مصافحة GET ما زالت 200 بعد التفعيل

**التراجع (دقيقة واحدة):** تعطيل الـ Workflow من واجهة n8n +
إلغاء اشتراك Webhook التطبيق على الصفحة. لا حذف لملفات ولا تعديل
في المستودع عند التراجع.

---

## 10. القيم الناقصة — من يملكها؟

| القيمة | المالك | الحالة |
|---|---|---|
| المضيف العلني + النطاق الفرعي | المستخدم (قرار الخطوة 1) | ⛔ **العائق الأول — لم يُختر بعد** |
| `N8N_ENCRYPTION_KEY` | المشغِّل يولّده | مفتوح |
| `DRMONA_GOOGLE_SHEET_ID` | المستخدم/الوكالة (إنشاء الشيت) | **PENDING** |
| `DRMONA_META_PAGE_ACCESS_TOKEN` | المستخدم (Meta) | **PENDING** |
| `DRMONA_META_PAGE_ID` | المستخدم (إعدادات الصفحة) | **PENDING** (اكتشاف) |
| `DRMONA_META_WEBHOOK_VERIFY_TOKEN` | المشغِّل يولّد سلسلة عشوائية | مفتوح |
| `OPENAI_API_KEY` | المستخدم (نفس مفتاح 09) | **PENDING** (تأكيد) |
| `OPENAI_MODEL` | المشغِّل (من `.env.example`) | مفتوح |
| `TEAM_NOTIFY_EMAILS` | — | ✅ **مقررة:** `internationalgroupads@gmail.com,drmubarak@paintreatment.ie` |
| إيميل service account (مشاركة الشيت) | المشغِّل (Google Cloud) | مفتوح |
| قرار التطبيق (ثانٍ أم بديل 09) | المستخدم | **PENDING** — التوصية: تطبيق ثانٍ |
| متغيرا Compose الناقصان (`DRMONA_META_PAGE_ID`، `TEAM_NOTIFY_EMAILS`) | المشغِّل (إضافة على المضيف) | مفتوح — انظر الخطوة 2.3 |

---

## 11. قيود معروفة (بصراحة — من المخطط والكود)

- **POST Webhook بلا مصادقة Header:** عقدة Webhook في 13 لا تتحقق من
  `X-Hub-Signature-256` — مثل 09 تمامًا. مصافحة GET محمية بـ Verify
  Token فقط. القيد موثق وليس عائقًا للتشغيل؛ المسار يحمل `webhookId`
  عشوائيًا، وMeta هو المتصل الوحيد المُعَد. يُراجَع في المرحلة 2
  (فحص التوقيع).
- **لا إزالة تكرار:** إن أرسل Meta الحدث مرتين يُسجَّل مرتين — تُراقَب
  يدويًا في أول 10 تفاعلات؛ الإزالة في المرحلة 2.
- **استخراج الاسم/الهاتف/الإيميل موضعي** (الرسالة = إجابة السؤال
  المعلق)، وليس تحققًا من الصيغة — الفريق يراجع الشيت قبل الاتصال.
- **الحساب/المستودع مقيّدان على GitHub** (التذكرة #5124987) —
  لا يؤثر على التشغيل الحي، لكن CI يبقى محليًا فقط.
- **Workflow 09 لم يُمسّ** — إن اختار المستخدم "تطبيق ثانٍ" يبقى
  09 يعمل؛ وإن اختار "بديل 09" يتوقف 09 عن الاستقبال.

---

## 🇬🇧 English summary

Workflow 13 is merged but NOT live. Go-live order: (1) **hosting decision
first** — Meta needs a public HTTPS callback; the local test n8n is
stopped and `localhost` can never receive Meta webhooks; no VPS exists
and Namecheap shared hosting cannot run n8n. Recommended: small VPS +
Docker + Caddy, or n8n Cloud; nothing to buy before the user decides.
(2) Host setup — use REMOTE main's compose/env (local copies are stale
pre-PR #4); **add the two missing compose env lines**
`DRMONA_META_PAGE_ID` + `TEAM_NOTIFY_EMAILS` or runtime `$env` reads
come back empty. (3) Sheets per `GO-LIVE-13-SHEETS.md` (header rows +
mandatory `Leads` seed row, share with the service account).
(4) Meta: Page Access Token + Page ID + verify token + webhook
subscription (`feed` + `messaging` on `/webhook/dr-mona-page-events`);
recommend a **second Meta app** for 13 so 09 stays untouched; verify the
GET handshake (200 + challenge / 403). (5) n8n credentials (googleApi,
gmailOAuth2, openAiApi — all `id: null` in the JSON, linked in the UI).
(6) Import the single file via the UI (batch CLI import fails on the
shared-tag race). (7) Dry-run tests T1–T8 (verification, comment,
full Messenger lead capture, medical handover, Page-own skip,
out-of-hours, both team emails). (8) Human gate: activate on the real
Page only after the user approves dry-run evidence; first live test on
a team-controlled post/message. (9) Acceptance + one-minute rollback
(deactivate workflow + unsubscribe webhook). Missing values and owners
are in §10; known limits (no webhook signature check, no dedupe,
positional capture) in §11.
