# AGENCY-AI-TOOLS.md — طبقة أدوات الذكاء الاصطناعي للوكالة

> **International Advertising Agency — Agency OS**
> آخر تحديث: 2026-12-20 (بحث وتحقق مباشر من مستودعات GitHub نفسها — الأرقام أدناه حقيقية، لا أرقام ريلز).

هذه الوثيقة تصف طبقة الأدوات الذكية التي تعمل فوق Agency OS: مهارات (Skills) داخل
المساعد، وأتمتة n8n، وقواعد الأمان. لا توجد "أداة واحدة جاهزة" تجمع كل شيء —
التركيبة هي: **المساعد (Muse) + مهارات الوكالة + Agency OS (هذا الريبو) + n8n**
تحت اسم الوكالة.

---

## 1) المهارات المثبّتة (Skills) — آمنة ومجانية

> تحديث 2026-12-20: ثُبّتت فعليًا 11 مهارة وكالة (agency-ads، agency-ad-creative، agency-seo-audit، agency-ai-seo، agency-competitors، agency-copywriting، agency-cro، agency-social، agency-video، agency-impeccable، agency-ui-ux-pro-max) بالطريقة الآمنة: ملفات تعليمات وبيانات فقط، بلا سكربتات أو برامج، وبعد فحص أمني وإزالة أي ترويج مدفوع، مع قواعد الوكالة في مقدمة كل مهارة.

المهارات ملفات تعليمات بصيغة `SKILL.md` (المعيار المفتوح
[agentskills.io](https://agentskills.io/specification)): مجلد لكل مهارة،
واجهة YAML فيها `name` + `description` إلزاميان، والجسم تعليمات Markdown.
تُحمَّل تدريجيًا: الاسم والوصف عند البدء، والجسم الكامل عند التفعيل فقط.

| المهارة | المصدر | النجوم (2026-12-20) | الرخصة | الدور في الوكالة |
|---|---|---|---|---|
| marketingskills | [coreyhaines31/marketingskills](https://github.com/coreyhaines31/marketingskills) | 67,278 | MIT | تسويق: إعلانات، كتابة إعلانية، SEO، تحليل منافسين، CRO — تُنتقى مهارات مختارة فقط، لا الكل |
| impeccable | [pbakaus/impeccable](https://github.com/pbakaus/impeccable) | 128,561 | Apache-2.0 | جودة تصميم: نقد وصقل ضد الشكل "القالبـي" — يدعم بوابة الجودة 85/100 |
| ui-ux-pro-max | [nextlevelbuilder/ui-ux-pro-max-skill](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) | 165,737 | MIT | أنظمة تصميم: أنماط وألوان وخطوط وإرشادات UX لصفحات الهبوط وواجهات التطبيقات |

قواعد التثبيت والاستخدام:

- تُثبَّت كمهارات خاصة بالوكالة مع تكييف لقواعدنا (لا أسماء مرضى في المنشورات
  والإعلانات، لا أسعار استشارات، لا وعود شفاء، صور د. منى الحقيقية فقط،
  بوابة جودة 85/100، مجاني أولًا — لا اشتراكات مدفوعة بلا موافقة صريحة).
- مهارات التسويق تروّج في وثائقها لشركاء مدفوعين (خوادم MCP مستضافة لحسابات
  إعلانية) — تُعامل كإعلانات، لا تُوصَل ولا تُستخدم.
- لا تُشغَّل مثبّتات `npx` ولا ملفات تنفيذية من هذه الحزم؛ نأخذ ملفات
  التعليمات (Markdown) والبيانات فقط بعد قراءتها.

## 2) n8n-mcp — مخطط له، بعد الاستضافة فقط

[czlonkowski/n8n-mcp](https://github.com/czlonkowski/n8n-mcp) (~23,427 نجمة، MIT)
خادم MCP يتيح للمساعد بناء وتصحيح Workflows الـ n8n مباشرة مقابل مخططات العقد
الحقيقية، بدل كتابة JSON يدويًا.

**الحالة: لم يُثبَّت بعد** — ينتظر استضافة n8n الحية (الحاجز الحالي للتشغيل).

قواعد أمان ملزمة عند التفعيل:

- **مفتاح n8n API = تحكم كامل** في النسخة (Workflows وبيانات اعتماد وتنفيذات).
  لا يُرسَل لأي خدمة مستضافة، ولا يُكتب في الريبو أبدًا.
- تشغيل محلي فقط (stdio)، وعدم تعريض نقطة MCP للعامة.
- البدء بوضع التوثيق فقط (بدون مفتاح) أو على نسخة اختبار، مع مفتاح مخصص
  محدود الصلاحيات، وتعطيل أدوات الكتابة/الحذف/التشغيل غير اللازمة
  (`DISABLED_TOOLS`)، وموافقة بشرية قبل كل استدعاء مؤثر.
- إيقاف القياس عن بُعد (`N8N_MCP_TELEMETRY_DISABLED=true`) — مفعّل افتراضيًا
  ويرسل بيانات استخدام وهياكل Workflows منظّفة لخدمة المؤلف.

ملحوظة بحث (2026-12-20): n8n نفسه يشحن خادم MCP مدمجًا على مستوى النسخة في
الإصدارات الحديثة؛ عند الاستضافة نقارن بينه وبين n8n-mcp قبل اعتماد أيهما.

## 3) أدوات مرفوضة — بالأسباب

| الأداة | النجوم | سبب الرفض |
|---|---|---|
| Agent-Reach | 122,244 | بحث/كشط بجلستك المسجلة على المنصات — مخالف لشروطها وقد يقيّد الحسابات. لا يُوصَل أبدًا بحسابات الوكالة أو العيادة |
| OpenClaw | 396,474 | مساعد شخصي يكرر ما يفعله مساعدنا أصلًا، بمخاطر أمان موثقة (تنفيذ على المضيف افتراضيًا، مهارات سوق خبيثة متكررة) |
| MemPalace | 61,037 | ذاكرة ذكاء اصطناعي — المساعد لديه نظام ذاكرته أصلًا؛ ادعاءات أدائه متنازع عليها |
| anthropics/skills | 209,919 | أمثلة رسمية لصيغة المهارات — مرجع للصيغة فقط، ليست أداة تشغيل (ولا "محاسبًا") |

النجوم العالية ليست معيار القبول: المعيار هو الأمان + الفائدة الفعلية للوكالة.

## 4) حالة n8n (بحث 2026-12-20)

- المشروع مثبّت على **n8n 2.50.9** في `docker-compose.yml` (يحمل إصلاحات أمان
  2026-12-10؛ الـ Workflows اختُبرت حيًا على 2.50.7 من نفس خط 2.50 — يُعاد
  التحقق على المضيف قبل التشغيل الحي).
- n8n v3 أصبح الافتراضي منذ 2026-12-01 ووسوم `latest`/`stable` تشير إليه —
  **لا تستخدمها أبدًا هنا**؛ خط 2.x في صيانة (إصلاحات أمان حتى 2027-12-01 على
  الأقل). الترقية إلى v3 خطوة مقصودة بعد Migration Report نظيف واختبار staging
  ونسخة احتياطية مجرّبة الاستعادة — ليست الآن.

---

# Agency AI Tools Layer (English)

> **International Advertising Agency — Agency OS** · Updated 2026-12-20
> (verified directly against the GitHub repos; star counts are real).

There is no single ready-made all-in-one tool. The assembly under the agency
name is: **the assistant (Muse) + agency skills + Agency OS (this repo) +
n8n**.

## 1) Installed skills — safe and free

> Update 2026-12-20: 11 agency skills actually installed (agency-ads, agency-ad-creative, agency-seo-audit, agency-ai-seo, agency-competitors, agency-copywriting, agency-cro, agency-social, agency-video, agency-impeccable, agency-ui-ux-pro-max) via the safe route: instruction/data files only, no scripts or binaries, after security review and removal of paid promotions, with agency rules prepended to each skill.

Skills are `SKILL.md` instruction files (open
[agentskills.io](https://agentskills.io/specification) format: one folder per
skill, YAML frontmatter with required `name` + `description`, Markdown body,
loaded progressively).

| Skill | Source | Stars (2026-12-20) | License | Agency role |
|---|---|---|---|---|
| marketingskills | [coreyhaines31/marketingskills](https://github.com/coreyhaines31/marketingskills) | 67,278 | MIT | Marketing: ads, ad creative, SEO, competitors, CRO — cherry-picked, not all |
| impeccable | [pbakaus/impeccable](https://github.com/pbakaus/impeccable) | 128,561 | Apache-2.0 | Design quality: critique/polish against the template look; supports the 85/100 gate |
| ui-ux-pro-max | [nextlevelbuilder/ui-ux-pro-max-skill](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) | 165,737 | MIT | Design systems: styles, palettes, fonts, UX guidelines |

Rules: installed as agency custom skills adapted to agency rules (no patient
names in posts/ads, no consultation prices, no cure promises, Dr Mona's real
photos only, 85/100 quality gate, free-first). Paid "partner" integrations
promoted in upstream docs are treated as ads and never wired. No `npx`
installers or binaries are run — instruction files and data only, after review.

## 2) n8n-mcp — planned, only after hosting

[czlonkowski/n8n-mcp](https://github.com/czlonkowski/n8n-mcp) (~23,427 stars,
MIT) lets the assistant build/debug n8n workflows against real node schemas.
**Not installed yet** — it waits for the live n8n host (the current go-live
blocker).

Binding safety rules when enabled: an n8n API key means full instance control
— never send it to a hosted service, never commit it; local stdio only, never
expose the MCP endpoint publicly; start documentation-only or on a test
instance with a dedicated scoped key, disable unneeded write/delete/run tools
(`DISABLED_TOOLS`), human approval per impactful call; telemetry off
(`N8N_MCP_TELEMETRY_DISABLED=true`, on by default upstream). Note: n8n also
ships its own instance-level MCP server in recent versions — compare before
adopting either.

## 3) Rejected tools — with reasons

| Tool | Stars | Why rejected |
|---|---|---|
| Agent-Reach | 122,244 | Logged-in scraping violates platform ToS and can get accounts restricted; never point it at agency/clinic accounts |
| OpenClaw | 396,474 | Duplicates our assistant, with documented security risks |
| MemPalace | 61,037 | Duplicates the assistant's memory; disputed performance claims |
| anthropics/skills | 209,919 | Official format examples — reference only, not an operations tool |

High stars are not the acceptance criterion; safety + real agency value are.

## 4) n8n version status (research 2026-12-20)

Pinned to **n8n 2.50.9** in `docker-compose.yml` (carries the 2026-12-10
security fixes; workflows were live-tested on 2.50.7, same 2.50 line —
re-verify on the host before go-live). n8n v3 became the default on
2026-12-01 and `latest`/`stable` tags point to it — **never use them here**;
the 2.x line is in maintenance (security fixes until at least 2027-12-01).
A v3 upgrade is a deliberate step after a clean Migration Report, staging
test, and a restore-tested backup — not now.
