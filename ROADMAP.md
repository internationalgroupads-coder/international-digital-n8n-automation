# n8n Mastery Map — Roadmap 1–100

> **تصحيح العلامات — 2026-12-06:** تمت مراجعة كل علامة `[x]` / `[ ]` في هذا الملف بمطابقتها مع ملفات `workflows/*.json` الفعلية في الريبو (10 workflows: 00–09) بعد تدقيق 2026-12-06. أُلغيت علامات الخطوات غير المنفَّذة في أي Workflow، وعُلّمت خطوات المرحلة 7 المنفَّذة (61–65، 68–70) وخطوات المرحلة 8 الجاهزة (توثيق + `docker-compose.yml` — وليس VPS منشغلًا فعليًا بعد) والخطوة 20 (Error Trigger — `workflows/00-error-watchdog.json`). استثناءان: الخطوة 30 (Code Node) بقيت `[x]` لأن Workflow 03 يستخدم عقدة Code فعليًا (أُضيفت في إصلاح P0-3 بعد التدقيق)؛ والخطوة 64 (Lead Qualification) بلا عقدة Scoring مستقلة — التصنيف ضمني في ملخص Workflow 07 (يحدد الليدز المحتاجة متابعة).
>
> الخريطة الكاملة من الصورة (The Complete n8n Mastery Map — shwetacreates).
> ✅ المراحل 1–6: جاهزة للاستخدام — الـ workflows في مجلد `workflows/` تغطيها (ما عدا الخطوات الملغاة أعلاه).
> 📚 المراحل 7–10: مسار تعلّم جزئيًا — المرحلة 7 منفَّذة أغلبها (Workflows 01/04/05/07/08)، والمرحلة 8 موثَّقة وجاهزة للإعداد — الدروس في `docs/07-ai-workflows.md` حتى `docs/10-power-user.md`.

- [x] = جاهز / مطبَّق في المشروع — [ ] = خطوة تعلّم (لم تُطبَّق بعد كـ workflow)

---

## Stage 1 — Fundamentals (1–10) ✅

**GOAL: Set Up n8n & Understand the Basics**

- [x] 1. What is n8n
- [x] 2. How n8n Works
- [x] 3. Use Cases & Benefits
- [x] 4. n8n vs Make/Zapier
- [x] 5. Cloud vs Self-Hosted
- [x] 6. Tour of the Interface
- [x] 7. Workflows, Nodes & Data Flow
- [x] 8. Credentials & Connections
- [x] 9. Executions & Logs
- [x] 10. Your First Workflow

📄 الدرس: [`docs/01-fundamentals.md`](docs/01-fundamentals.md)

## Stage 2 — Core Nodes (11–20) ✅

**GOAL: Get Comfortable with Key Nodes**

- [x] 11. Trigger Nodes
- [x] 12. Action Nodes
- [x] 13. HTTP Request
- [x] 14. Edit Fields (Set)
- [x] 15. IF (Conditions)
- [ ] 16. Switch Node
- [ ] 17. Merge Node
- [ ] 18. Loop Over Items (Split in Batches)
- [x] 19. Wait / Delay
- [x] 20. Error Trigger — موجود في `workflows/00-error-watchdog.json` (ينبّه الفريق على Slack وإيميل عند فشل أي Workflow؛ مش بيعيد المحاولة)

📄 الدرس: [`docs/02-core-nodes.md`](docs/02-core-nodes.md)

## Stage 3 — Data & Logic (21–30) ✅

**GOAL: Control, Transform & Route Data**

- [x] 21. Work with Data Expressions `{{ }}`
- [ ] 22. Split Out (Separate Items)
- [ ] 23. Aggregate (Combine Data)
- [x] 24. Sort (Order Data)
- [ ] 25. Limit (Keep First #)
- [ ] 26. Remove Duplicates
- [x] 27. Date & Time Transformation
- [x] 28. Summarize (Combine Data)
- [x] 29. Filter, Sort & Limit
- [x] 30. Code Node — منفَّذة في Workflow 03 (Code — Aggregate Daily Leads)

📄 الدرس: [`docs/03-data-logic.md`](docs/03-data-logic.md)

## Stage 4 — Integrations (31–40) ✅

**GOAL: Connect Your Favourite Tools**

- [x] 31. Connect Google Workspace (Gmail, Sheets, Drive)
- [x] 32. Gmail (Send/Read)
- [x] 33. Google Sheets (Write/Read)
- [ ] 34. Notion — غير منفَّذة في أي Workflow
- [x] 35. Slack
- [ ] 36. Airtable — غير منفَّذة في أي Workflow
- [x] 37. Telegram
- [x] 38. WhatsApp (via API)
- [ ] 39. Shopify (via API) — غير منفَّذة في أي Workflow
- [x] 40. Webhooks (Connect any app)

📄 الدرس: [`docs/04-integrations.md`](docs/04-integrations.md)

## Stage 5 — Workflows (41–50) ✅

**GOAL: Build Real, Useful Workflows**

- [x] 41. Plan a Workflow
- [x] 42. Build Multi-Step Workflows
- [x] 43. Use Branching Logic
- [x] 44. Automate Data Collection
- [ ] 45. Create Reusable Sub-Workflows — غير منفَّذة في أي Workflow
- [x] 46. Schedule Workflows
- [x] 47. Pass Data Between Nodes
- [ ] 48. Handle Large Data — غير منفَّذة في أي Workflow
- [x] 49. Workflow Templates
- [x] 50. Test & Debug

📄 الدرس: [`docs/05-workflows.md`](docs/05-workflows.md)

## Stage 6 — Automations (51–60) ✅

**GOAL: Automate Your Work & Save Time**

- [x] 51. Lead Capture & CRM
- [x] 52. Email Automation
- [x] 53. Content Automation
- [ ] 54. Social Media Posting — غير منفَّذة (Workflow 04 يتوقف عند الموافقة؛ لا يوجد نشر تلقائي)
- [ ] 55. E-Commerce Automation — غير منفَّذة في أي Workflow
- [x] 56. Notifications & Alerts
- [x] 57. Data Sync (Between Apps)
- [x] 58. Report & Summary Automation
- [x] 59. Client Onboarding
- [x] 60. Recurring Tasks

📄 الدرس: [`docs/06-automations.md`](docs/06-automations.md)

## Stage 7 — AI Workflows (61–70) ✅ — منفَّذة أغلبها (ما عدا 66–67)

**GOAL: Build AI-Powered Automations**

- [x] 61. Connect OpenAI / Claude / Gemini — منفَّذة في Workflows 01/04/05/07/08
- [x] 62. AI Content Creation — منفَّذة في Workflow 04
- [x] 63. Summarize & Extract Data — منفَّذة في Workflow 07
- [x] 64. AI for Lead Qualification — ضمنيًا في Workflow 07 (يحدد الليدز المحتاجة متابعة؛ بلا عقدة Scoring مستقلة)
- [x] 65. Auto-Reply to Messages (AI) — منفَّذة في Workflows 01/05/08
- [ ] 66. AI Agent (Tools)
- [ ] 67. Use AI as Chatbot
- [x] 68. Use AI in Content — منفَّذة في Workflow 04
- [x] 69. Build a Content Machine — منفَّذة في Workflow 04 (فورم → AI → Queue → موافقة)
- [x] 70. AI Use Cases — Real-World Examples — الـ Workflows نفسها أمثلة حقيقية

📄 الدرس: [`docs/07-ai-workflows.md`](docs/07-ai-workflows.md)

## Stage 8 — Self-Hosting (71–80) ✅ — موثَّق وجاهز للإعداد (الدروس + `docker-compose.yml`؛ لم يُنشر VPS فعليًا بعد)

**GOAL: Run n8n on Your Own Server**

- [x] 71. Self-Host n8n (Why & When)
- [x] 72. Set Up a VPS (Recommended)
- [x] 73. Using Docker (Recommended)
- [x] 74. Environment Variables (Configuration)
- [x] 75. Reverse Proxy & Custom Domain
- [x] 76. Backups & Updates
- [x] 77. Security & Access Control
- [x] 78. Custom Domains & SSL
- [x] 79. Scaling for Higher Volume
- [x] 80. Self-Host Checklist

📄 الدرس: [`docs/08-self-hosting.md`](docs/08-self-hosting.md) + [`docs/self-hosting.md`](docs/self-hosting.md) — وملف `docker-compose.yml` جاهز في الريبو.

## Stage 9 — Best Practices (81–90) 📚

**GOAL: Build Reliable, Maintainable Automations**

- [ ] 81. Plan Before You Build
- [ ] 82. Use Clear Naming
- [ ] 83. Keep Workflows Simple
- [ ] 84. Handle Errors Properly
- [ ] 85. Add Logs & Monitoring
- [ ] 86. Secure Your Credentials
- [ ] 87. Optimize for Speed
- [ ] 88. Version & Change Management
- [ ] 89. Team Collaboration
- [ ] 90. Common Mistakes to Avoid

📄 الدرس: [`docs/09-best-practices.md`](docs/09-best-practices.md)

## Stage 10 — Power User (91–100) 📚

**GOAL: Become an n8n Power User**

- [ ] 91. Advanced Workflow Patterns
- [ ] 92. Build Custom Nodes
- [ ] 93. Use the n8n API
- [ ] 94. Integrate with Python, SQL, etc.
- [ ] 95. Automate Business Processes
- [ ] 96. Build Internal Tools with n8n
- [ ] 97. Performance Tuning
- [ ] 98. Real-World Case Studies
- [ ] 99. Scale & Manage in Production Level
- [ ] 100. Share & Contribute to the n8n Community

📄 الدرس: [`docs/10-power-user.md`](docs/10-power-user.md)

---

## Agency OS — نظام تشغيل الوكالة (2026-12-10)

> مخطط كامل: [`docs/AGENCY-OS-BLUEPRINT.md`](docs/AGENCY-OS-BLUEPRINT.md) • وصف الوظائف: [`docs/TEAM-ROLES.md`](docs/TEAM-ROLES.md) • طبقة أدوات الذكاء: [`docs/AGENCY-AI-TOOLS.md`](docs/AGENCY-AI-TOOLS.md) •
> فرع العمل: `feature/agency-os-2026-12-10` (مبني محليًا على `main` المحلي `a750f91` —
> الـ Rebase المحلي متعذّر من هذه الآلة؛ يُنشأ الفرع البعيد من `main` البعيد عبر محرر الويب).
> الفكرة من لقطة SkillTree ("How 48 AI Agents Run A One-Person Company"):
> 8 أقسام، 33 دورًا مسمّى (25 أصليًا + 8 أدوار معيّنة في 2026-12-20)، وطابور موافقة واحد عند المؤسس.

- [x] **المرحلة 1 (مبنية — تحقق ثابت فقط، لم تُختبر حيًا):**
  - [x] 10 — تقييم وتوجيه الليدز (`workflows/10-lead-scoring-routing.json` — LEAD)
  - [x] 11 — مخطط تقويم محتوى أسبوعي (`workflows/11-content-calendar-planner.json` — MARKETING)
  - [x] 12 — فرز البريد + مسودات رد (`workflows/12-inbox-triage.json` — INBOX)
  - [x] 13 — مساعد صفحة د. منى: تعليقات + محادثة لجمع بيانات التواصل + إيميل فريق (`workflows/13-dr-mona-comment-reply-notify.json` — INBOX + LEAD)
  - [x] مخطط كامل + قائمة أصلية 25 وكيلًا، ثم ترقية إلى 33 دورًا (`docs/AGENCY-OS-BLUEPRINT.md` + `docs/TEAM-ROLES.md`)
- [x] **المرحلة 2 (بدأت — 14 + 15 مبنيان):** 14 موجّه البريد الاجتماعي (إنستغرام + يوتيوب → فريق الموديريتور/المبيعات) • [x] 15 قصّاص فيديو (مقترحات قص فقط، بُني 2026-12-23) • [x] 16 باحث زوايا إعلانية (مسودات فقط، بُني 2026-12-24) • [x] 17 حاجز مكالمات (مسودات مواعيد مقترحة فقط، بُني 2026-12-25) • [x] 18 كاتب عروض (مسودات فقط، الأسعار من المالك فقط، بُني 2026-12-26) • [x] 19 مذكّر فواتير (مسودات فقط، المبالغ من المالك فقط، بُني 2026-12-27) • [x] 20 كاتب عقود (مسودات فقط، قالب بشري، بُني 2026-12-28) • [x] 21 مراقب مصاريف (مسودات تنبيه فقط، بُني 2026-12-29) • 22 حارس تقويم • 23 مزامنة قاعدة المعرفة • 24 مجيب تذاكر دعم
- [ ] **المرحلة 3 (أفكار):** محسّن أداء إعلانات • طالب تقييمات • مراقب مراجعات GBP (قراءة فقط) • مزامنة تقويم العيادة (طلبات فقط)

- [x] **ترقية الأدوار (2026-12-20 — تعيين 8 أدوار؛ القائمة 25 ← 33):**
  - [x] 26 موظف الاستقبال — INBOX — **READY** (12 + 13 + 14؛ الحي ينتظر الاستضافة والتوكن)
  - [x] 27 الوكيل — SALES — **READY** (تأهيل ومتابعة عبر 10)
  - [x] 28 المدير — OPS + FINANCE — **READY** (03 + 07 + طابور اعتماد؛ المؤسس نهائي)
  - [x] 29 المحرر — MARKETING — **ACTIVE** (مهارات تحرير/تصميم مثبّتة؛ بوابة 85/100)
  - [x] 30 الموارد البشرية — ADMIN/HR — **READY** (حزمة التهيئة مبنية 2026-12-21؛ لا بيانات مرضى)
  - [x] 31 الأمن السيبراني — OPS + FINANCE/KNOWLEDGE — **ACTIVE** (فحص أسرار CI؛ أول تدقيق شهري 2026-12-22)
  - [x] 32 التخطيط — CALENDAR/MARKETING — **ACTIVE جزئيًا** (أتمتة 11 READY وتنتظر الاستضافة)
  - [x] 33 السكرتير — ADMIN/CALENDAR — **READY** (Workflow 25 مبني 2026-12-20؛ دُمج في main 2026-12-21؛ الحي ينتظر الاستضافة)
  - [x] وصف وظيفي كامل ومؤشرات أداء وبوابات بشرية (`docs/TEAM-ROLES.md`)
- [ ] مرجع جاهزية إطلاق أول حملات وموقع INTL Ads — `docs/LAUNCH-READINESS.md` (بحث بمصادر 2026-12-31: تجهيز Meta/Google، تتبع قبل إنفاق، ميزانية اختبار، ثيم موقع وكالة؛ خطوات إطلاق ببوابات إنسان وقرارات مالك مفتوحة — لا إطلاق ولا إنفاق بلا موافقة بخطة مسماة)
- [ ] **قائمة البناء التالية بعد قرار الاستضافة (بالأولوية):**
  - [x] 1. Workflow السكرتير — `workflows/25-secretary-assistant.json` (15 عقدة؛ الترقيم 25 لأن 15–24 محجوزة للمرحلة 2) — طلبات اجتماع/محاضر/تذكير كمسودات + فحص يومي للإجراءات المتأخرة؛ لا إرسال خارجي أو تأكيد موعد بلا اعتماد؛ اختُبر ثابتًا + تجريبيًا ببيانات عينة 2026-12-20، لم يُستورد على n8n حي بعد
  - [x] 2. حزمة تهيئة الموارد البشرية — `docs/HR-ONBOARDING-PACK.md` (بطاقة دور، مصفوفة صلاحيات L0–L3، قوائم تهيئة/تدريب/إنهاء خدمة، قالب سجل تسليم)؛ قوالب فارغة فقط والنسخ المملوءة خارج المستودع؛ بلا بيانات مرضى؛ بُنيت 2026-12-21
  - [x] 3. تدقيق الأمن السيبراني الشهري — `docs/SECURITY-AUDIT-2026-12.md` + `scripts/security-audit.py` (يعمل في CI)؛ 0 أسرار في 65 ملفًا، إصدارات مثبّتة، فصل مستأجرين 39/39؛ مخاطر مفتوحة بقرار مالك: حماية فرع main، إيميل شخصي في ملفين بمستودع عام، HMAC للـ Webhooks قبل الإطلاق، Dependabot؛ بُني 2026-12-22
  - [x] أدوات 2026-12-21 — بحث Cropus/Astra 6.3/AutoPILOT + Postiz/Umami/MoneyPrinterTurbo موثّق في `docs/AGENCY-AI-TOOLS.md` §5؛ مهارة `agency-openshorts` مثبّتة بالطريقة الآمنة لقصّاص الفيديو #3
  - [ ] قرار مالك: تشغيل OpenShorts فعليًا (استضافة ذاتية مجانية + مفتاح Gemini، أو مستضاف من $12/شهر) و/أو Cropus Starter ‏$29/شهر و/أو ضبط `OPENAI_MODEL=gpt-6.3-astra` عند توفر فوترة OpenAI — لا حسابات ولا دفع بلا موافقة بخطة مسماة
  - [x] خطة الحزمة التقنية 2026-12-22 — `docs/AGENCY-TECH-STACK-PLAN.md`؛ مهارات `agency-playwright-qa` + `agency-rag-knowledge` + `agency-sentry-monitoring` مثبّتة بالطريقة الآمنة (€0)؛ Qdrant/Sentry/Context7 بقرار مالك بعد الاستضافة
  - [x] 4. Workflow 15 قصّاص الفيديو — `workflows/15-video-cutter-brief.json` (10 عقد؛ مقترحات قص + هوك + كابشن كمسودات PENDING APPROVAL فقط؛ لا قصّ ولا رندر ولا نشر داخل الـ Workflow؛ بوابات: إقرار عدم وجود أسماء مرضى، ترانسكريبت إلزامي، سعر/وعد علاج/علاج طبيعي ← NEEDS_HUMAN)؛ اختُبر ثابتًا + تجريبيًا ببيانات عينة 2026-12-23، لم يُستورد على n8n حي بعد؛ القصّ الفعلي ينتظر قرار الاستضافة/OpenShorts
  - [x] 5. Workflow 16 باحث زوايا إعلانية — `workflows/16-ad-angle-research.json` (10 عقد؛ زوايا مرتبة بقوة دليل الجمهور كمسودات PENDING APPROVAL فقط؛ لا إطلاق ولا تعديل ولا صرف داخل الـ Workflow؛ بوابات: إشارات جمهور مُعاد صياغتها إلزامية، إقرارا عدم وجود أسماء مرضى وعدم نقل نص حرفي، سعر/خصم/وعد علاج/علاج طبيعي ← NEEDS_HUMAN)؛ اختُبر ثابتًا + تجريبيًا ببيانات عينة 2026-12-24، لم يُستورد على n8n حي بعد؛ التفعيل الحي ينتظر الاستضافة
  - [x] 6. Workflow 17 حاجز مكالمات — `workflows/17-call-booker.json` (10 عقد؛ مواعيد مقترحة يزوّدها الإنسان بعد فحص تقويم الفريق، كمسودات PENDING APPROVAL فقط؛ لا إرسال لليد ولا تأكيد حجز ولا قراءة/تعديل تقويم داخل الـ Workflow؛ بوابات: وكالة فقط، نافذتان مقترحتان على الأقل، إقرارات عدم وجود أسماء مرضى وموافقة التواصل وفحص الإنسان للتقويم، طبي/عيادة/سعر/خصم/وعد علاج/علاج طبيعي ← NEEDS_HUMAN)؛ اختُبر ثابتًا + تجريبيًا ببيانات عينة 2026-12-25، لم يُستورد على n8n حي بعد؛ التفعيل الحي ينتظر الاستضافة
  - [x] 7. Workflow 18 كاتب عروض — `workflows/18-proposal-writer.json` (10 عقد؛ مسودة عرض خدمة كمسودات PENDING APPROVAL فقط؛ لا إرسال لليد داخل الـ Workflow؛ الأسعار إما سطور يزوّدها المالك حرفيًا `owner_supplied` مع إقرار، أو placeholder فقط `to_be_confirmed_by_owner` بلا أي رقم — لا سعر ولا خصم ولا نطاق ولا موعد يُخترع؛ بوابات: وكالة فقط، نطاق يزوّده الإنسان، إقرارا عدم وجود أسماء مرضى ونطاق بشري، سعر خارج `price_lines`/خصم/طبي/عيادة/وعد علاج/علاج طبيعي ← NEEDS_HUMAN)؛ اختُبر ثابتًا + تجريبيًا ببيانات عينة 2026-12-26، لم يُستورد على n8n حي بعد؛ التفعيل الحي ينتظر الاستضافة
  - [x] 8. Workflow 19 مذكّر فواتير — `workflows/19-invoice-reminder.json` (10 عقد؛ مسودة تذكير دفع كمسودات PENDING APPROVAL فقط؛ لا إرسال للعميل ولا تحصيل داخل الـ Workflow؛ المبالغ إما سطر يزوّده المالك حرفيًا `owner_supplied` مع إقرار، أو placeholder فقط `to_be_confirmed_by_owner` بلا أي رقم — لا مبلغ ولا موعد استحقاق ولا رابط دفع ولا غرامة تأخير تُخترع، وأي رابط دفع يضعه الإنسان يدويًا بعد المراجعة؛ بوابات: وكالة فقط، تفاصيل فاتورة يزوّدها الإنسان، إقرارا عدم وجود أسماء مرضى وتفاصيل بشرية، سعر خارج `amount_line`/رابط دفع/خصم/تهديد قانوني/طبي/عيادة/وعد علاج/علاج طبيعي ← NEEDS_HUMAN)؛ اختُبر ثابتًا + تجريبيًا ببيانات عينة 2026-12-27، لم يُستورد على n8n حي بعد؛ التفعيل الحي ينتظر الاستضافة
  - [x] 9. Workflow 20 كاتب عقود — `workflows/20-contract-drafter.json` (10 عقد؛ مسودة عقد بملء قالب يزوّده الإنسان حرفيًا كمسودات PENDING APPROVAL فقط؛ لا إرسال للعميل ولا توقيع ولا توقيع إلكتروني داخل الـ Workflow، ومحامٍ/مالك يراجع قبل أي توقيع؛ الرسوم إما سطر يزوّده المالك حرفيًا `owner_supplied` مع إقرار، أو placeholder فقط `to_be_confirmed_by_owner` بلا أي رقم — لا بند ولا رسم ولا مدة ولا قانون حاكم يُخترع؛ بوابات: وكالة فقط، قالب بشري إلزامي، إقرارا عدم وجود أسماء مرضى وقالب بشري، سعر خارج `fee_line`/رابط توقيع/بند قانوني (جزائي/مسؤولية/قانون حاكم) خارج القالب/خصم/طبي/عيادة/وعد علاج/علاج طبيعي ← NEEDS_HUMAN)؛ اختُبر ثابتًا + تجريبيًا ببيانات عينة 2026-12-28، لم يُستورد على n8n حي بعد؛ التفعيل الحي ينتظر الاستضافة
  - [x] 10. Workflow 21 مراقب مصاريف — `workflows/21-spend-watcher.json` (10 عقد؛ مسودة تنبيه تجاوز مصاريف أدوات/اشتراكات للمالك كمسودات PENDING APPROVAL فقط؛ لا صرف ولا شراء ولا إلغاء/ترقية/تخفيض اشتراك ولا دخول حسابات أدوات داخل الـ Workflow، والمالك يقرر ويتصرف يدويًا؛ المبالغ والحدود إما سطر يزوّده المالك حرفيًا `owner_supplied` مع إقرار، أو placeholder فقط `to_be_confirmed_by_owner` بلا أي رقم — لا مبلغ ولا حد ولا موعد تجديد يُخترع؛ بوابات: وكالة فقط، أداة وفترة يزوّدهما الإنسان، إقرارات عدم وجود أسماء مرضى وعدم وجود بيانات دفع وأرقام بشرية، سعر خارج `spend_line`/بيانات بطاقة أو بنك/رابط فوترة/طلب إلغاء أو ترقية اشتراك/خصم/طبي/عيادة/وعد علاج/علاج طبيعي ← NEEDS_HUMAN)؛ اختُبر ثابتًا + تجريبيًا ببيانات عينة 2026-12-29، لم يُستورد على n8n حي بعد؛ التفعيل الحي ينتظر الاستضافة
  - [x] 11. Workflow 22 حارس تقويم — `workflows/22-calendar-guard.json` (10 عقد؛ تعارضات وفجوات حرة محسوبة من نطاقات HH:MM-HH:MM يزوّدها الإنسان حرفيًا + مسودة تنبيه تعارض ومقترح وقت تركيز PENDING APPROVAL فقط؛ لا قراءة ولا تعديل تقويم حقيقي ولا تأكيد/حجز/إلغاء مواعيد ولا إرسال لعملاء داخل الـ Workflow، والإنسان يعدّل تقويمه بنفسه؛ بوابات: وكالة فقط، مالك تقويم ومنطقة زمنية ويوم ونافذة يوم وكتل مشغولة بشرية إلزامية، إقرارا عدم وجود أسماء مرضى وجدول بشري، طلب تأكيد/حجز/إلغاء/نقل أو رابط أو سعر/خصم/طبي/عيادة/وعد علاج/علاج طبيعي ← NEEDS_HUMAN)؛ اختُبر ثابتًا + تجريبيًا ببيانات عينة 2026-12-29، لم يُستورد على n8n حي بعد؛ التفعيل الحي ينتظر الاستضافة
  - [ ] **بنود الأمن السيبراني (أُضيفت 2026-12-29 بقرار المالك — خط خدمة أمن سيبراني للوكالة، الدور #31؛ نفس نمط المسودات وبوابة الإنسان، لا لمس حي بلا اعتماد وقائمة تغييرات مسماة ونسخة/تراجع مؤكدين):**
    - [ ] 12. تحقق HMAC لتوقيع Webhooks (`X-Hub-Signature-256`) قبل إطلاق Workflow 13 حيًا — بند ما قبل إطلاق من تدقيق ديسمبر 2026؛ ينتظر قرار الاستضافة، والتنفيذ عند البروكسي أو خطوة تحقق بلا كسر اشتراك Meta الحالي؛ قرار مالك/استضافة
    - [x] 13. تدقيق الأمن السيبراني الشهري — يناير 2027 — `docs/SECURITY-AUDIT-2027-01.md` (قراءة فقط، 2027-01-02: 0 أسرار في 82 ملفًا، فصل مستأجرين 48/48، تحقق بنية 0 أخطاء؛ اتقفل من قائمة ديسمبر: حماية فرع `main` بفحص CI إلزامي + Dependabot للـ Actions أسبوعيًا وتنبيهات مفتوحة 0؛ المفتوح بقرار مالك/ما قبل إطلاق: إيميل شخصي في ملفين بمستودع عام، HMAC بند 12، تثبيت Actions بـ SHA و`SECURITY.md`/`CODEOWNERS` بند 18، اختبار استعادة بند 17)؛ لا تغيير إعدادات في التدقيق
    - [x] 14. Workflow 26 مراقب تنبيهات أمنية — `workflows/26-security-alert-monitor.json` (10 عقد؛ مسودة تقرير تنبيهات من بيانات يزوّدها الإنسان (GitHub/Dependabot/تسجيل دخول) كمسودات PENDING APPROVAL فقط؛ لا دخول حسابات ولا إغلاق/رفض تنبيهات ولا تغيير صلاحيات ولا إلغاء/تدوير اعتمادات داخل الـ Workflow، ولا استنتاج أن حسابًا آمن أو مخترق؛ بوابات: وكالة فقط، مصدر وأصل وعنوان وملخص وخطورة ووقت ملاحظة بشرية إلزامية، إقرارات عدم وجود أسماء مرضى وعدم وجود أسرار وتنبيهات بشرية، خطورة `critical`/قيمة اعتماد/بيانات دفع/رابط/طلب إغلاق أو إلغاء أو تدوير أو تغيير صلاحيات/سعر/خصم/طبي/عيادة/وعد علاج/علاج طبيعي ← NEEDS_HUMAN فوري بلا مسودة AI)؛ اختُبر ثابتًا + تجريبيًا ببيانات عينة 2026-12-30، لم يُستورد على n8n حي بعد؛ التفعيل الحي ينتظر الاستضافة
    - [x] 15. حزمة تدقيق أمن موقع للعملاء — `docs/CLIENT-SECURITY-AUDIT-PACK.md` (بوابة موافقة مكتوبة ونطاق مسمى قبل أي فحص، قائمة فحص قراءة فقط: حسابات وصلاحيات/تحديثات وإضافات/SSL ورؤوس/نسخ احتياطية واستعادة/تسريبات عامة/سجلات ومراقبة، تصنيف خطورة بلا مبالغة، قالب تقرير فارغ يُملأ خارج المستودع، بوابة تنفيذ إصلاحات منفصلة بقائمة مسماة ونسخة/تراجع، إغلاق بسحب حساب الفحص؛ لا اختبار اختراق بلا عقد مكتوب، لا أسعار في الحزمة أو التقرير — عرض سعر عند الطلب ومن المالك فقط، لا وعد حماية كاملة، لا بيانات مرضى أو أسرار في أي مخرج)؛ بُنيت 2026-12-31 كقالب فارغ فقط، اعتمادها كخدمة وفحص أي موقع عميل قرار مالك وموافقة عميل مكتوبة لكل مرة
    - [x] 16. تدقيق صلاحيات Meta دوري كمسودة — `docs/META-PERMISSIONS-AUDIT.md` (قائمة فحص + قالب تقرير فارغ: محفظة أعمال/صفحات/حسابات إعلانية وفوترة/بيكسل وداتاسيت وكتالوجات/واتساب/أشخاص وتطبيقات ومستخدمو نظام، من يملك ماذا وبأي مستوى، تحقق بخطوتين، حسابات خاملة ودعوات معلّقة، تصنيف خطورة بلا مبالغة، إجراءات مقترحة كمسودة فقط وبوابة تنفيذ منفصلة بقائمة تغييرات مسماة؛ قراءة/توثيق فقط، لا منح أو إزالة صلاحيات ولا دخول حسابات حقيقية في الحزمة، لا أسرار أو رموز تحقق في أي مخرج، لا بيانات مرضى، لا أسعار — عرض سعر عند الطلب ومن المالك فقط، والقالب يُملأ خارج المستودع)؛ بُنيت 2027-01-01 كقالب فارغ فقط، وأي تدقيق حي ينتظر جلسة المالك ونطاقًا مسمى لكل مرة
    - [ ] 17. خطة نسخ احتياطي/استرجاع موثقة ومجربة على المستودع — توثيق إجراء الاستعادة واختباره على نسخة معزولة من المستودع/الإعدادات (لا بيانات حية) وتسجيل النتيجة؛ اختبار استعادة المضيف الحي ينتظر قرار الاستضافة
    - [ ] 18. تحصين المستودع من بنود تدقيق ديسمبر المنخفضة — `SECURITY.md` + `CODEOWNERS` + تثبيت GitHub Actions بـ SHA بدل الوسم؛ تغييرات مستودع فقط عبر PR وCI أخضر، والدمج بقرار المالك

**قواعد ثابتة:** إعادة استخدام Workflows 00–09 بلا تعديل • بوابة بشرية قبل أي نشر/إرسال/صرف • فصل المستأجرين (د. منى: 09 + 13 + 14 فقط، ببياناتها الخاصة) • لا نصيحة طبية — الطبي يُحوَّل لبشري (`NEEDS_HUMAN`) • الحجز عبر واتساب ‎+353 85 179 6263 هو طريق الحجز الإلكتروني الأساسي (الدكتورة نفسها تتواصل هناك) • إيميل الفريق في 13 يُرسل مباشرة للعنوانين معًا (الوكالة + د. منى)؛ وفي 14 يُرسل للوكالة فقط (`MODERATOR_TEAM_EMAIL`) — قرار منفصل.
