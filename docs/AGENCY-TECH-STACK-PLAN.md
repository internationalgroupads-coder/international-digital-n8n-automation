# AGENCY-TECH-STACK-PLAN.md — خطة العمل التقنية للوكالة

> **International Advertising Agency — Agency OS**
> آخر تحديث: 2026-12-22. مبنية على تحقق من 4 صور أرسلها المالك (خارطة AI
> Engineer 2026، 15 تركيبة Claude Code، شجرة لغات البرمجة، لغات التطبيقات
> الشهيرة) — الأرقام أدناه من المستودعات والأسعار الرسمية، لا من الريلز.

الخلاصة أولًا: الصور خرائط تعلّم لمهندس ذكاء اصطناعي، لا قائمة شراء لوكالة
إعلانات. ما يخدمنا منها فعلًا 6 أدوات؛ الباقي (C++/R/رياضيات/تدريب نماذج/
MLOps) ضجيج تعليمي بالنسبة لنا — لن نبني نماذج، بل نشغّل أدوات جاهزة فوق
n8n والموقع والتطبيق. وتركيبات «Claude Code + X» عندنا مكافئها أصلًا: المساعد
(Muse) + مهارات الوكالة + GitHub CI + n8n؛ لا نشتري Claude Code منفصلًا.

---

## 1) مُعتمد الآن (€0 — ثُبّت 2026-12-22 بالطريقة الآمنة)

مهارات تعليمات فقط في `~/workspace/custom-skills/`، بلا كود أو حسابات أو مفاتيح:

| المهارة | المصدر | الدور | ماذا تفتح |
|---|---|---|---|
| `agency-playwright-qa` | microsoft/playwright-mcp — 41,337★ Apache-2.0 (Playwright نفسه 103,139★) | QA + أمن سيبراني #31 | فحص تدفقات الحجز وروابط واتساب والقوائم موبايل+ديسكتوب قبل/بعد أي تغيير حي — حماية مباشرة للحجوزات |
| `agency-rag-knowledge` | qdrant/qdrant — 36,140★ Apache-2.0 + qdrant/skills | حارس المعرفة #22، مزامنة #23 | تصميم قاعدة معرفة بحث دلالي بفصل مستأجرين صارم؛ أساس مساعد أسئلة شائعة موثّق بالمصادر |
| `agency-sentry-monitoring` | getsentry/sentry — 46,024★ (Fair Source؛ مهارة أصلية بلا نسخ) | كشف أخطاء + #31 | انضباط مراقبة أخطاء التطبيق/الموقع مع تنقية خصوصية صارمة؛ الخطة المجانية تكفي البداية |

## 2) التالي بعد الاستضافة (قرارات مالك بأسعار معلنة)

| الأداة | المجاني | المدفوع | الشرط |
|---|---|---|---|
| **Qdrant** (قاعدة متجهات) | Cloud Free: ‏0.5 vCPU/1GB/4GB للأبد بلا بطاقة (يُعلَّق بعد أسبوع خمول)؛ أو ذاتي مجاني بجانب n8n | Cloud استخدامي بالساعة | حساب بموافقة المالك؛ الإنتاج على الذاتي أو مدفوع، لا على المجاني القابل للتعليق |
| **Sentry** | Developer ‏$0: ‏5,000 خطأ/شهر، مستخدم واحد، مراقب uptime+cron، MCP | Team ‏$29/شهر ($26 سنويًا) | حساب + SDK على التطبيق بقائمة تغييرات معتمدة؛ لا replay على أسطح العيادة |
| **Context7** (توثيق مكتبات حي) | ‏1,000 طلب/شهر بلا بطاقة (ثم 20/يوم)؛ upstash/context7 ‏66,814★ MIT | Pro ‏$10/مقعد/شهر (2,000 طلب) | حساب/مفتاح مجاني بموافقة المالك؛ يقلل أخطاء API عند بناء Workflows/التطبيق |
| **Playwright MCP/CLI الفعلي** | مجاني Apache-2.0 | — | تثبيت بموافقة + مراجعة أمنية؛ فحوص ليلية مجدولة لصفحات العيادة/الوكالة |
| **Supabase** (موجود، متوقف) | 500MB + pgvector | Pro | قرار إحياء التطبيق؛ pgvector بديل Qdrant إن عاد |
| **n8n-mcp** | مجاني MIT | — | بعد الاستضافة فقط (قواعد §2 في AGENCY-AI-TOOLS) |

## 3) مراقبة (لا الآن)

- **Prometheus ‏68,527★ + Grafana ‏78,683★**: مراقبة بنية تحتية — بعد أن
  توجد بنية تستحق؛ Sentry + Error Watchdog يكفيان الآن.
- **LangGraph ‏46,645★ / LlamaIndex ‏53,359★**: أطر وكلاء/RAG — n8n يغطي
  الأتمتة؛ LlamaIndex مرشح فقط إن تعقد خط RAG.
- **Obsidian/Notion/Linear**: معرفة/مهام — ذاكرة المساعد + GitHub Issues/PRs
  تغطيها؛ Notion/Linear مدفوعان للفرق بلا عائد حجوزات مباشر.
- **Vercel/Stripe/Figma**: لا نشر ويب جديد ولا مدفوعات ولا تصميم ملفات
  حاليًا؛ تُعاد دراستها عند منتج يحتاجها فعلًا.
- **Evidently ‏8,170★**: تقييم نماذج ML — لا نماذج ندربها.

## 4) مرفوض لهذه الوكالة

لغات وتدريب النماذج (C++/R/NumPy/PyTorch/TensorFlow/XGBoost...) وMLOps
(MLflow/DVC/W&B) وKubernetes/Terraform/AWS: مسار تعلّم مهندس، لا احتياج
تشغيلي. لغاتنا الفعلية: JavaScript/TypeScript (n8n/Expo) وPython (سكربتات)
وPHP (WordPress) — وهي ما تشغّل التطبيقات الشهيرة في الصورة الرابعة أيضًا.
يبقى رفض Agent-Reach/OpenClaw/MemPalace كما في AGENCY-AI-TOOLS §3.

## 5) ترتيب التنفيذ

1. **الآن (€0)**: المهارات الثلاث تعمل في الفحص والتصميم والفرز فورًا.
2. **مع قرار الاستضافة**: n8n حي → Qdrant ذاتي بجانبه → RAG للمعرفة
   (وكالة أولًا، عيادة بمحتوى عام معتمد فقط) → Playwright فحوص مجدولة.
3. **مع إحياء التطبيق**: Sentry مجاني على التطبيق + قرار Supabase/pgvector.
4. **عند الحاجة المثبتة بالأرقام فقط**: أي خطة مدفوعة (Sentry Team،
   Context7 Pro، Qdrant Cloud) بموافقة مالك بخطة مسماة.

المقياس لكل خطوة: حجوزات ومحادثات ومشاهدات محمية أو مفتوحة — لا أدوات
لأجل الأدوات.

---

# Agency Tech Stack Plan (English)

> **International Advertising Agency — Agency OS** · Updated 2026-12-22.
> Verified from the owner's 4 screenshots (AI Engineer Roadmap 2026, 15
> Claude Code combinations, programming-languages tree, languages behind
> popular apps) against official repos/pricing, not the reels.

Bottom line: the screenshots are a learning map for an AI engineer, not a
shopping list for an advertising agency. Six tools genuinely serve us; the
rest (C++/R/math/model training/MLOps) is learning-roadmap noise here — we
run ready tools over n8n, the website, and the app; we do not train models.
The "Claude Code + X" combos already have their equivalent here: the
assistant (Muse) + agency skills + GitHub CI + n8n; no separate Claude Code
purchase.

## 1) Adopted now (€0 — installed 2026-12-22 via the safe route)

Instruction-only skills in `~/workspace/custom-skills/`, no code/accounts/keys:

| Skill | Source | Role | What it unlocks |
|---|---|---|---|
| `agency-playwright-qa` | microsoft/playwright-mcp — 41,337★ Apache-2.0 (Playwright 103,139★) | QA + Cybersecurity #31 | Booking-flow/WhatsApp-CTA/menu checks, mobile + desktop, before/after any live change — direct booking protection |
| `agency-rag-knowledge` | qdrant/qdrant — 36,140★ Apache-2.0 + qdrant/skills | Knowledge Keeper #22, Sync #23 | Semantic knowledge-base design with strict tenant isolation; source-grounded FAQ assistant foundation |
| `agency-sentry-monitoring` | getsentry/sentry — 46,024★ (Fair Source; original skill, no copied text) | Bug detection + #31 | App/site error-monitoring discipline with strict privacy scrubbing; free tier suffices to start |

## 2) Next after hosting (owner decisions, prices stated)

| Tool | Free | Paid | Condition |
|---|---|---|---|
| **Qdrant** (vector DB) | Cloud Free: 0.5 vCPU/1GB/4GB forever, no card (suspends after 1 week idle); or self-host free beside n8n | Cloud usage-based hourly | Owner-approved account; production on self-hosted/paid, never the suspendable free tier |
| **Sentry** | Developer $0: 5,000 errors/mo, 1 user, uptime+cron monitors, MCP | Team $29/mo ($26 yearly) | Account + app SDK via approved change list; no replay on clinic surfaces |
| **Context7** (live library docs) | 1,000 calls/mo, no card (then 20/day); upstash/context7 66,814★ MIT | Pro $10/seat/mo (2,000 calls) | Owner-approved free account/key; fewer API mistakes building workflows/app |
| **Actual Playwright MCP/CLI** | Free, Apache-2.0 | — | Install with approval + security review; scheduled nightly page checks |
| **Supabase** (exists, paused) | 500MB + pgvector | Pro | App-revival decision; pgvector is the Qdrant alternative if it returns |
| **n8n-mcp** | Free, MIT | — | Only after hosting (rules in AGENCY-AI-TOOLS §2) |

## 3) Watch (not now)

- **Prometheus 68,527★ + Grafana 78,683★**: infra monitoring — after there
  is infra worth it; Sentry + Error Watchdog suffice now.
- **LangGraph 46,645★ / LlamaIndex 53,359★**: agent/RAG frameworks — n8n
  covers automation; LlamaIndex only if the RAG pipeline gets complex.
- **Obsidian/Notion/Linear**: knowledge/tasks — assistant memory + GitHub
  Issues/PRs cover it; paid team tools with no direct booking return.
- **Vercel/Stripe/Figma**: no new web deployment, payments, or design-file
  workflow today; revisit when a product actually needs them.
- **Evidently 8,170★**: ML model evaluation — we train no models.

## 4) Rejected for this agency

Languages and model training (C++/R/NumPy/PyTorch/TensorFlow/XGBoost...),
MLOps (MLflow/DVC/W&B), Kubernetes/Terraform/AWS: an engineer's learning
path, not an operational need. Our real languages: JavaScript/TypeScript
(n8n/Expo), Python (scripts), PHP (WordPress) — the same stack behind the
popular apps in screenshot four. Agent-Reach/OpenClaw/MemPalace rejections
stand (AGENCY-AI-TOOLS §3).

## 5) Execution order

1. **Now (€0)**: the three skills work immediately for QA, design, triage.
2. **With the hosting decision**: live n8n → self-hosted Qdrant beside it →
   RAG knowledge (agency first; clinic only approved public content) →
   scheduled Playwright checks.
3. **With app revival**: free Sentry on the app + Supabase/pgvector decision.
4. **Only on numbers-proven need**: any paid plan (Sentry Team, Context7
   Pro, Qdrant Cloud) with owner approval of a named plan.

Every step is measured by bookings, conversations, and views protected or
opened — never tools for tools' sake.
