# SETUP-GITHUB.md — إنشاء حساب GitHub والريبو خطوة بخطوة

> **International Advertising Agency — International Digital**
> فيسبوك: https://www.facebook.com/InternationalAdsagency — تليفون: ‎+201010528200 — إيميل: internationalgroupads@gmail.com
>
> ⚠️ **ملاحظة خصوصية:** إيميل تسجيل الدخول إلى GitHub يُستخدم **فقط** داخل إعدادات الحساب — لا يُكتب في أي ملف من ملفات الريبو. الإيميل الظاهر في المشروع هو إيميل الوكالة فقط: `internationalgroupads@gmail.com`.

---

## 1) إنشاء حساب GitHub

1. افتح https://github.com/signup
2. أدخل **إيميل تسجيل الدخول** + باسورد قوي + اسم مستخدم (Username) — سيظهر في رابط الريبو.
3. أكّد الإيميل من رسالة التحقق.
4. اختر الخطة **Free** (كافية تمامًا لهذا المشروع).

## 2) فعّل المصادقة الثنائية (2FA) — إلزامي

1. صورة البروفايل (فوق يمين) → **Settings** → **Password and authentication**.
2. **Enable two-factor authentication** → اختر تطبيق Authenticator (مثل Google Authenticator) أو SMS.
3. احفظ **Recovery codes** في مكان آمن (مدير كلمات سر) — بدونها قد تفقد الحساب.

## 3) إنشاء الريبو (Repository)

1. دوس **+** فوق يمين → **New repository**.
2. **Repository name:** `international-digital-n8n-automation`
3. **Description:** `n8n automation for International Digital — lead capture, AI auto-replies, daily reports, content queue.`
4. **Public أو Private؟**
   - **Public** — أي حد يشوف الكود (مناسب لو عايزين ننشره كمشروع مفتوح؛ تأكدوا أولًا أنه لا يحتوي أي بيانات عملاء أو أسرار).
   - **Private** — الفريق بس.
   - ✅ **القرار محسوم:** الريبو **Public** — الحساب الحالي للوكالة هو `internationalgroupads-coder` على: https://github.com/internationalgroupads-coder/international-digital-n8n-automation (انظر ملاحظة النقل أسفل الملف).
5. **لا** تعلّم Add a README / .gitignore / license — الملفات موجودة أصلًا في المجلد المحلي.
6. دوس **Create repository**.

## 4) حماية الفرع الرئيسي (Branch protection — main)

1. في الريبو → **Settings** → **Branches** → **Add branch protection rule**.
2. **Branch name pattern:** `main`
3. فعّل:
   - ✅ **Require a pull request before merging** (مراجعة قبل الدمج).
   - ✅ **Require approvals** — 1 على الأقل.
   - ✅ **Require status checks to pass before merging** — اختر `Validate JSON + YAML + Markdown` (اسم الـ Job الظاهر في `ci.yml`).
   - ✅ **Do not allow bypassing the above settings**.
4. **Save changes**.

## 5) الأسرار (Secrets) — Settings → Secrets and variables → Actions

> ⚠️ **محجوزة لخط أنابيب نشر مستقبلي — NOT currently used by any workflow.**
> لا يوجد Workflow للنشر (CD) في الريبو حاليًا، فلا يستهلك أي شيء هذه الأسرار.
> **لا تضف هذه الأسرار حتى يوجد Workflow نشر فعلي** — إضافتها الآن بلا مستهلك تعني أسرارًا راكدة بلا فائدة.
> القائمة أدناه محفوظة كمرجع لوقت إنشاء خط النشر، وليست خطوة تنفيذ الآن.

عند إنشاء خط نشر مستقبلي، ستُضاف الأسرار التالية كـ **New repository secret** (الاسم = القيمة تمامًا كما في `.env.example`؛ القيم الحقيقية فقط هنا، never في الكود):

| Secret | مثال |
|---|---|
| `N8N_ENCRYPTION_KEY` | مفتاح n8n (32 حرفًا فأكثر) |
| `POSTGRES_PASSWORD` | باسورد قاعدة البيانات |
| `META_PAGE_ACCESS_TOKEN` | توكن صفحة فيسبوك |
| `META_WEBHOOK_VERIFY_TOKEN` | توكن تحقق Webhook |
| `WHATSAPP_API_TOKEN` | توكن WhatsApp Business |
| `WHATSAPP_PHONE_NUMBER_ID` | رقم الـ Phone Number ID |
| `WHATSAPP_TEAM_NUMBER` | رقم الفريق لاستقبال التنبيهات |
| `SLACK_WEBHOOK_URL` | رابط Webhook الخاص بـ Slack |
| `TELEGRAM_BOT_TOKEN` | توكن بوت تيليجرام |
| `TELEGRAM_CHAT_ID` | معرف محادثة تيليجرام |
| `GOOGLE_SHEET_LEADS_ID` | ID شيت الليدز |
| `GOOGLE_SHEET_REPORT_ID` | ID شيت التقارير |
| `GOOGLE_SHEET_CONTENT_ID` | ID شيت المحتوى |

> **ما حُذف من القائمة الأصلية ولماذا (ليست أسرار GitHub):**
> - `OPENAI_API_KEY` — يُنشأ كـ Credential داخل واجهة n8n فقط (انظر C-6 في تقرير التدقيق)؛ لا يُوضع في GitHub Secrets أبدًا.
> - `N8N_HOST` و `WEBHOOK_URL` — قيم إعداد عادية وليست أسرارًا (الدومين معلن أصلًا)؛ مكانها `.env` على السيرفر.
> - `TEAM_ALERT_EMAIL` — إيميل الوكالة العام (`internationalgroupads@gmail.com`) وليس سرًا؛ مكانه `.env`.

## 6) لوحة المشروع (Projects board)

1. في الريبو → **Projects** → **New project** → اختر **Board**.
2. الأعمدة:
   - **To do** — Workflows مخطط لها ولم تبدأ.
   - **Doing** — قيد التنفيذ/الاختبار.
   - **Done** — مفعّلة وتعمل في الإنتاج.
3. أضف بطاقة لكل Workflow (حاليًا 00–14)، وحرّكها بين الأعمدة مع التقدم.

## 7) رفع المجلد المحلي إلى GitHub (Push)

من داخل مجلد المشروع على جهازك:

```bash
cd international-digital-n8n-automation
git init
git add .
git status        # تأكد أن .env غير موجود في القائمة — لو ظهر، لا تكمل!
git commit -m "Initial commit: International Digital n8n automation (workflows 00-14, docs, docker)"
git branch -M main
git remote add origin https://github.com/internationalgroupads-coder/international-digital-n8n-automation.git
git push -u origin main
```

عند أول Push سيطلب GitHub تسجيل الدخول — استخدم **Personal Access Token** (وليس الباسورد):
**Settings → Developer settings → Personal access tokens → Tokens (classic) → Generate new token** (صلاحية `repo`)، والصقه ككلمة السر عند الطلب.

## 8) التحقق بعد الرفع

- [ ] الريبو ظاهر على github.com/internationalgroupads-coder/international-digital-n8n-automation
- [ ] ملف `.env` **غير** موجود في الريبو (ابحث عنه في GitHub)
- [ ] الـ CI الأخضر (Actions → آخر تشغيل ناجح)
- [ ] Branch protection مفعّلة على `main`
- [ ] الأسرار **لم تُضف بعد عمدًا** — القسم 5 محجوز لخط نشر مستقبلي (لا Workflow نشر حاليًا)

---

## ✅ القرارات المحسومة (تم إنشاء الريبو بالفعل)

1. **اسم المستخدم على GitHub (حساب الوكالة الحالي):** `internationalgroupads-coder`.
2. **الريبو:** Public: https://github.com/internationalgroupads-coder/international-digital-n8n-automation

> **ملاحظة النقل (2026-12-20):** المشروع بدأ على حساب `ahmedtaha2025` (أُنشئ الريبو هناك بتاريخ 2026-12-04، 89 commit + PRs #1–#5). تبيّن أن ذلك الحساب **مقيّد (flagged) منذ 2026-06-26** من GitHub — المحتوى العام مخفي، وGitHub Actions لا يمكن تفعيله، ونقل الملكية مرفوض حرفيًا: "Repository transfers not available for this account". لذلك أُعيد إنشاء المشروع على حساب الوكالة الجديد `internationalgroupads-coder` بنفس المحتوى (التاريخ يبدأ من جديد هنا؛ التاريخ الكامل محفوظ في الريبو القديم ولم يُحذف). طلب إعادة تفعيل الحساب القديم ما زال قيد المراجعة لدى دعم GitHub (تذكرة #5124987).
3. **إيميل تسجيل الدخول إلى GitHub** — يُستخدم فقط في إنشاء الحساب، ولا يُكتب في الريبو (انظر ملاحظة الخصوصية أعلى الملف).
