# International Digital — n8n Automation

> **مشروع الأتمتة لفريق International Digital — وكالة الإعلانات الدولية**
> n8n Mastery Map (1–100) — من مبتدئ إلى Power User — مطبَّق على عمل الوكالة الحقيقي: إعلانات، ليدز، تقارير، محتوى.
>
> **الوكالة:** International Advertising Agency — International Digital •
> **فيسبوك:** https://www.facebook.com/InternationalAdsagency •
> **تليفون:** ‎+201010528200 • **إيميل:** internationalgroupads@gmail.com

> **الشرح المبسّط (في سطر واحد):** شغّل n8n → استورد ملف JSON من مجلد `workflows/` → اربط Gmail وGoogle Sheets وOpenAI → جرّب بليد واحد → فعّل الـ Workflow → تابع النتايج من Sheets. الشرح الكامل خطوة بخطوة للمبتدئين في [`HOW-TO-USE.md`](HOW-TO-USE.md).

---

## 🇪🇬 العربية

### ما هذا المشروع؟

مشروع جاهز على GitHub لفريق **International Digital** يحوّل خريطة **n8n Mastery Map** (10 مراحل، 100 خطوة) إلى نظام أتمتة عملي للوكالة:

- **استقبال ليدز** من الموقع وMeta Lead Ads وحفظها في Google Sheets.
- **رد تلقائي بالذكاء الاصطناعي** (OpenAI) على الليدز والإيميلات.
- **تقارير يومية** لأداء الحملات تُرسل بالإيميل.
- **إنشاء محتوى** (بوستات/كابشن) بالذكاء الاصطناعي مع **موافقة بشرية قبل النشر**.
- **تنبيهات فورية** لفريق العمل عند عميل جديد.

### الوكالة

| | |
|---|---|
| **الاسم** | International Advertising Agency — International Digital Team |
| **الخدمات** | Google Ads • Meta Ads • TikTok • Snapchat • SEO • Web Design • Visual Identity • Online Strategy |
| **الأسواق** | مصر • الخليج • أوروبا • العالم |
| **الهاتف** | ‎+201010528200 |
| **البريد** | internationalgroupads@gmail.com |
| **فيسبوك** | https://www.facebook.com/InternationalAdsagency |

### خريطة المراحل العشر (ملخص)

| المرحلة | الخطوات | الهدف | الحالة |
|---|---|---|---|
| 1. Fundamentals | 1–10 | Set Up n8n & Understand the Basics | ✅ جاهز للاستخدام |
| 2. Core Nodes | 11–20 | Get Comfortable with Key Nodes | ✅ جاهز للاستخدام |
| 3. Data & Logic | 21–30 | Control, Transform & Route Data | ✅ جاهز للاستخدام |
| 4. Integrations | 31–40 | Connect Your Favourite Tools | ✅ جاهز للاستخدام |
| 5. Workflows | 41–50 | Build Real, Useful Workflows | ✅ جاهز للاستخدام |
| 6. Automations | 51–60 | Automate Your Work & Save Time | ✅ جاهز للاستخدام |
| 7. AI Workflows | 61–70 | Build AI-Powered Automations | 📚 مسار تعلّم |
| 8. Self-Hosting | 71–80 | Run n8n on Your Own Server | 📚 مسار تعلّم |
| 9. Best Practices | 81–90 | Build Reliable, Maintainable Automations | 📚 مسار تعلّم |
| 10. Power User | 91–100 | Become an n8n Power User | 📚 مسار تعلّم |

التفاصيل الكاملة (100 خطوة كـ checklist): [`ROADMAP.md`](ROADMAP.md)

### البدء السريع (Quick Start)

```bash
# 1. انسخ ملف البيئة واملأ القيم الخاصة بك (لا ترفعها أبدًا إلى GitHub)
cp .env.example .env

# 2. شغّل n8n + Postgres
docker compose up -d

# 3. افتح n8n في متصفحك على: http://localhost:5678
```

### استيراد الـ Workflows

1. في n8n: **Workflows → … → Import from File**.
2. اختر ملفًا من مجلد [`workflows/`](workflows/).
3. اربط الـ Credentials الخاصة بك (Gmail / Google Sheets / OpenAI / Meta / WhatsApp).
4. فعّل الـ Workflow (Active = ON) واختبره.

شرح كل Workflow: [`workflows/README.md`](workflows/README.md)

### الاستضافة الذاتية (Self-Hosting)

راجع [`docs/self-hosting.md`](docs/self-hosting.md) و[`docs/08-self-hosting.md`](docs/08-self-hosting.md): إعداد VPS، نسخ احتياطي، تحديث، Reverse Proxy (HTTPS).

### 🔒 الأمان — مهم جدًا

- **لا تضع أي كلمة سر أو API Key حقيقي في هذا الريبو أبدًا.**
- كل الأسرار في ملف `.env` (غير مرفوع — موجود في `.gitignore`) أو في **GitHub Secrets** و **n8n Credentials**.
- ملف `.env.example` يحتوي Placeholders فقط مثل `REPLACE_ME`.
- قبل أي Commit: راجع `git status` وتأكد أن `.env` غير موجود.

---

## 🇬🇧 English

### What is this?

A GitHub-ready automation project for the **International Digital** team, turning the **n8n Mastery Map** (10 stages, 100 steps) into real agency automations: lead capture, AI auto-replies, daily campaign reports, AI-assisted content creation (with human approval before publishing), and instant team alerts.

### Quick Start

```bash
cp .env.example .env        # fill in YOUR values — never commit .env
docker compose up -d        # n8n + Postgres
# Open http://localhost:5678 in your browser
```

### Import a workflow

n8n → **Workflows → … → Import from File** → pick a file from `workflows/` → connect your credentials → set Active = ON → test.

### Workflows included

| # | Workflow | Trigger | Notes |
|---|---|---|---|
| 00 | Error Watchdog (Error Trigger) | Error Trigger (any workflow fails) | Alerts the team on Slack + email — never retries |
| 01 | Lead Capture & Auto-Reply | Webhook (new lead) | AI replies are saved as Gmail **drafts** — a human reviews and sends each one |
| 02 | Meta Lead Ads → Sheets + WhatsApp | Webhook (Meta Lead Ads) | |
| 03 | Daily Business Report | Schedule (daily) | |
| 04 | Content Create & Publish (with approval) | Manual / Form | |
| 05 | AI Auto-Reply to Lead Emails | Gmail (new email) | AI replies are saved as Gmail **drafts** — a human reviews and sends each one |
| 06 | New Client Onboarding Alert | Form (new client) | |
| 07 | Marketing Automation Hub | Schedule (daily) | |
| 08 | Auto-Reply Hub | Webhook (incoming message) | |
| 09 | Dr Mona Page Auto-Reply (Messenger) | Webhook (Messenger) | Dr Mona tenant only — separate Meta token, Sheet & credential |

### Safety

No real secrets in this repo. All secrets live in `.env` (git-ignored) or n8n credentials / GitHub Secrets. See [`.env.example`](.env.example).

License: MIT — see [`LICENSE`](LICENSE) (copyright: International Advertising Agency).

### Docs

- Full 1–100 checklist: [`ROADMAP.md`](ROADMAP.md)
- Stage guides: [`docs/`](docs/) — `01-fundamentals.md` … `10-power-user.md`
- GitHub setup (account + repo + push): [`SETUP-GITHUB.md`](SETUP-GITHUB.md)
- Beginner guide (Arabic, step by step): [`HOW-TO-USE.md`](HOW-TO-USE.md)

### Meta API

- Practical tutorial notebook: [`Meta_API_Tutorial.ipynb`](Meta_API_Tutorial.ipynb) — Meta Graph API + Marketing API for the agency team (token check, ad accounts, campaigns, insights, Lead Ads, paused campaign draft, common errors). Uses env vars only — never put a real access token in the notebook or repo.

### Automation Academy

- Teaching guide for the team: [`docs/11-automation-academy.md`](docs/11-automation-academy.md) — what automation is, the agency's daily flow, 5 real examples from this repo, team exercises, and a 4-week learning plan.
- Every agency tool in one place: [`docs/agency-tools.md`](docs/agency-tools.md) — what each tool does, how it connects to n8n, and which workflow uses it.
- Best global tools (agency + doctors): [`docs/best-tools.md`](docs/best-tools.md) — marketing automation, electronic auto-reply, CRM, ads & analytics, website design & development, and AI — including clinic use cases (appointment auto-reply, lead follow-up, review requests).
- New: the daily marketing hub workflow `workflows/07-marketing-automation-hub.json` (leads → AI summary → team digest) and the auto-reply hub `workflows/08-auto-reply-hub.json` (incoming message → AI draft → reply → log).

### Meta AI — Agency Notebook

- Agency adaptation of the Meta Muse Spark tutorial: [`notebooks/Meta_AI_Tutorial_International_Agency.ipynb`](notebooks/Meta_AI_Tutorial_International_Agency.ipynb) — first API call, chat history, streaming, reasoning, web search, and function calling rewritten for agency work (ad-copy drafts, lead summaries, campaign reports — fictional data only). API key from env var or Colab Secrets only. Original tutorial by adidror005 is credited inside the notebook.

### Dr Mona Page Automation

- New workflow `workflows/09-dr-mona-page-auto-reply.json` — talks to clients on Dr Mona Mubarak's Facebook Page and directs them straight to the clinic WhatsApp (https://wa.me/353851796263) and email (drmubarak@paintreatment.ie). Medical questions hand over to a human immediately — no medical advice in any auto-reply. Booking is via the clinic only. Activation needs the Page Access Token + Meta app webhook subscription (user must provide).

### Tenant Separation

- Two completely separate tenants: `international_agency` (workflows 01–08) and `dr_mona_mubarak` (workflow 09 only). See [`config/tenants.json`](config/tenants.json) for the validated tenant config (metadata only — never credentials), [`docs/WORKFLOW_ARCHITECTURE.md`](docs/WORKFLOW_ARCHITECTURE.md) for the full architecture, and [`n8n/POSTGRES_SCHEMA.sql`](n8n/POSTGRES_SCHEMA.sql) for migration 001 (tenant-scoped tables, row-level security, booking *requests* — never confirmed appointments).
- Workflow 09 uses only Dr Mona credentials (`DRMONA_META_PAGE_ACCESS_TOKEN`, `DRMONA_META_WEBHOOK_VERIFY_TOKEN`, `DRMONA_GOOGLE_SHEET_ID`, separate "Google Sheets — Dr Mona" credential). It never shares the agency's Sheet, Meta token, or Google credential. Verify with `python3 scripts/test-tenant-isolation.py` (32 checks).
- Work on this branch: `feature/tenant-separation-vip` — staging first, no push to `main` without review, no production deploy without approval. Health-data tables (Pain Journal / Body Pain Map) are excluded pending a documented privacy/security assessment.

### Work Channel

- Project coordination: **agency WhatsApp only**. Clinic enquiries for Dr Mona Mubarak go to her WhatsApp / email — never through the agency's automated replies as medical advice.

---

**International Advertising Agency — International Digital**
Facebook: https://www.facebook.com/InternationalAdsagency • Phone: +201010528200 • Email: internationalgroupads@gmail.com
Services: Google Ads • Meta Ads • TikTok • Snapchat • SEO • Web Design • Visual Identity • Online Strategy — Egypt • Gulf • Europe • Worldwide
