# AGENCY-AI-TOOLS.md — طبقة أدوات الذكاء الاصطناعي للوكالة

> **International Advertising Agency — Agency OS**
> آخر تحديث: 2026-12-29 (بحث وتحقق مباشر من مستودعات GitHub نفسها — الأرقام أدناه حقيقية، لا أرقام ريلز).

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

## 5) بحث 2026-12-21 — Cropus / Astra 6.3 / AutoPILOT + أدوات إضافية

طلب المالك بعد ريل من cropus.ai: «Astra 6.3 + AutoPILOT = 9 Agents» و«Claim
your free usage». التحقق من المواقع الرسمية والمستودعات نفسها، لا من الريل:

| الأداة | ما هي فعلًا | السعر / المجاني | الحكم |
|---|---|---|---|
| **Cropus AI + AutoPILOT** | خدمة SaaS مغلقة (مشغّل فردي مسجل في إسرائيل حسب شروطها) تصنع Shorts بلا وجه (سيناريو/صوت/مرئيات/مونتاج) وتقصّ فيديو طويلًا إلى Shorts وتجدول النشر؛ AutoPILOT هو وكيلها الداخلي الواحد — لا توثيق رسمي لـ«9 وكلاء» ولا مستودع GitHub ولا MCP/API عام موثّق وُجد. تصدير 1080p بلا علامة مائية للخطط المدفوعة فقط | حساب مجاني بكريدت تقديري قابل للسحب في أي وقت؛ Lite ‏$5/شهر (89 كريدت، قصّ فقط)، Starter ‏$29 (600 كريدت ≈ 9 فيديوهات قصيرة)، Plus ‏$69 (1,500)، Pro ‏$129 (3,000)؛ بلا استرداد | **مراقبة/قرار مالك** — لا تُثبَّت ولا يُفتح حساب ولا يُدفع بلا موافقة صريحة بخطة مسماة. تتداخل مع قصّاص الفيديو #3 وKling/Higgsfield، وربط قناة يوتيوب بها يعني منح طرف ثالث صلاحية نشر |
| **Astra 6.3** | **GPT-6.3 Astra** من OpenAI (أُطلق 2026-12-11): نموذج رائد بفهم صوت/فيديو أصلي ووضع persistent؛ ليس أداة قابلة للتثبيت ولا مجانيًا | ChatGPT Plus فأعلى، أو API ‏$8/$40 لكل مليون توكن (إدخال/إخراج) | **قرار مالك** — Workflows تقرأ `OPENAI_MODEL` أصلًا، فيمكن نظريًا ضبطه على `gpt-6.3-astra` عند توفر مفتاح وفوترة OpenAI؛ لا تغيير ولا مفتاح بلا موافقة، وانتبه لتكلفة التوكن |
| **OpenShorts** | [mutonby/openshorts](https://github.com/mutonby/openshorts) — 10,743 نجمة، MIT، آخر دفع 2026-12-20: قصّ فيديو طويل إلى 9:16 بكابشن وتتبع وجه + MCP/REST ونشر اختياري | استضافة ذاتية مجانية (جهاز مناسب + مفتاح Gemini الخاص)؛ مستضاف: 20 دقيقة/شهر مجانًا بعلامة مائية، مدفوع من $12/شهر | **مُعتمد جزئيًا** — ثُبّتت مهارة `agency-openshorts` بالطريقة الآمنة (Markdown فقط، بلا كود/حساب/مفتاح) لقصّاص الفيديو #3؛ التشغيل الفعلي ينتظر قرار الاستضافة/المفتاح أو خطة مدفوعة معتمدة |
| **Postiz** | [gitroomhq/postiz-app](https://github.com/gitroomhq/postiz-app) — 44,271 نجمة، AGPL-3.0، نشط: جدولة ونشر وتحليلات لـ30+ شبكة + MCP/API | استضافة ذاتية مجانية (خادم + تطبيقات مطوّر واعتمادات كل شبكة قد تأخذ أسابيع)؛ سحابي من $29/شهر، بلا خطة مجانية | **مراقبة** — مفيد بعد الاستضافة، لكنه يكرر جزءًا من Meta Business Suite/n8n؛ لا تثبيت ولا حساب الآن |
| **Umami** | [umami-software/umami](https://github.com/umami-software/umami) — 40,923 نجمة، MIT: تحليلات ويب بلا كوكيز | استضافة ذاتية مجانية؛ سحابي Hobby مجاني 100K حدث/شهر لموقع واحد، Pro ‏$20/شهر | **مراقبة** — GA4 يعمل أصلًا على موقع العيادة؛ لا إضافة تتبع لموقع حي بلا قائمة تغييرات معتمدة |
| **MoneyPrinterTurbo** | [harry0703/MoneyPrinterTurbo](https://github.com/harry0703/MoneyPrinterTurbo) — 150,113 نجمة، MIT: خط تجميع فيديو قصير من موضوع (سيناريو + لقطات مخزون + صوت + كابشن) يعمل محليًا | البرنامج مجاني؛ يحتاج مفاتيح LLM ولقطات (Pexels مجاني) أو بدائل محلية | **مراقبة** — مهارته الرسمية تأمر الوكيل بالتثبيت وتنفيذ سكربت وطلب مفاتيح بلا تأكيد، وهو ما تمنعه قواعدنا؛ لا تثبيت ولا تنفيذ بلا مراجعة كود وموافقة صريحة |

الخلاصة: «المجاني» في الريل تجربة محدودة، لا تشغيل كامل. ما دخل فعليًا اليوم
هو مهارة OpenShorts التعليمية فقط؛ كل ما عداها قرار مالك بسعر معلن أعلاه.


## 6) بحث 2026-12-22 — خرائط AI Engineer وتركيبات Claude Code

طلب المالك بعد 4 صور (خارطة AI Engineer، 15 تركيبة Claude Code، لغات
البرمجة، لغات التطبيقات الشهيرة). الخطة الكاملة:
[`docs/AGENCY-TECH-STACK-PLAN.md`](AGENCY-TECH-STACK-PLAN.md). الخلاصة:
خرائط تعلّم مهندس، لا قائمة شراء؛ تركيبات Claude Code مكافئها عندنا المساعد
+ المهارات + CI + n8n. ثُبّتت بالطريقة الآمنة (€0) ثلاث مهارات:
`agency-playwright-qa` (microsoft/playwright-mcp ‏41,337★ Apache-2.0)،
`agency-rag-knowledge` (qdrant/qdrant ‏36,140★ Apache-2.0)،
`agency-sentry-monitoring` (getsentry/sentry ‏46,024★؛ مهارة أصلية).
التالي بقرار مالك: Qdrant (مجاني/ذاتي)، Sentry Developer مجاني ثم Team
‏$29/شهر، Context7 مجاني 1,000 طلب/شهر ثم Pro ‏$10/مقعد. مراقبة:
Prometheus/Grafana/LangGraph/LlamaIndex/Obsidian/Notion/Linear/Vercel/
Stripe/Figma/Evidently. مرفوض للوكالة: تدريب النماذج وMLOps وKubernetes.


## 7) بحث 2026-12-29 — وكلاء قائمة المالك: Instinct / Manus / Qwen / Claude / Abdo Naser Duet 2

طلب المالك بعد صورة قائمة وكلائه (6 وكلاء؛ Muse هو المساعد الحالي فلا يُبحث
عنه). عندنا أصلًا: Muse + 15 مهارة وكالة + 23 workflow n8n + فريق 33 وكيلًا.
الأسعار أدناه منشورة وقُرئت 2026-12-29 من المصادر المذكورة؛ لا حسابات جديدة
ولا شراء ولا مفاتيح API بلا موافقة مالك بخطة مسماة.

| الأداة | ما هي فعلًا | السعر / المجاني | الربط (API/MCP/مهارات) | الحكم |
|---|---|---|---|---|
| **Instinct** | مساعد شخصي بالرسائل والمكالمات من Spear Street Technology (سان فرانسيسكو، مؤسسها باحث سابق في Sierra): يحجز ويشتري ويدير مهام عبر تطبيقاتك، وله تطبيق iPhone/Android. بدعوة فقط. تنبيه: يوجد منتج آخر بنفس الاسم (جناح إبداعي فيديو/صور من $9.99/شهر حسب Capterra) — ليس هذا | مجاني حاليًا بلا خطة مدفوعة معلنة (شروطه المعدلة 2026-11-17: بلا رسوم الآن، وقد تُضاف لاحقًا بإشعار؛ نموذج الربح المرجح عمولة على المشتريات). تدفع فقط ثمن ما يشتريه لك | لا API ولا MCP عام موثّق وُجد؛ منتج مغلق للمستهلك، وواتساب مقيد في أغلب الأسواق منذ 2026-12-14 بقواعد Meta | **مراقبة** — يكرر دور Muse الشخصي، ولا يضيف للوكالة شيئًا لا عندنا؛ لا ربط ولا حساب عمل بلا قرار مالك. مصدر: [aiagentfieldguide.com](https://aiagentfieldguide.com/tools/instinct) |
| **Manus** | وكيل سحابي مستقل (Manus AI / Butterfly Effect، سنغافورة): من برومبت واحد ينتج بحثًا موثقًا أو عرضًا أو موقعًا أو تطبيقًا سريعًا على كمبيوتر سحابي خاص به. ملفات Manus عندنا في `docs/` أضافها المالك حرفيًا سابقًا — لا ربط حي | مجاني 300 كريدت/يوم (Manus 2.0 Lite)؛ Pro ‏$20/شهر ($17 سنويًا) 4,000 كريدت؛ Max ‏$200/شهر 40,000؛ Team ‏$20/مقعد/شهر. الكريدت يغطي التوكن والكمبيوتر السحابي وبيانات مدفوعة، وتكلفته صعبة التنبؤ | API رسمي v2 (REST + webhooks + مهارات مخصصة) يستهلك نفس رصيد الكريدت؛ توثيق MCP العام يغطي وصل خوادم خارجية إلى Manus لا العكس | **مراقبة/قرار مالك** — مفيد لمهام بحث/عروض متقطعة، لكنه يكرر Muse + مهاراتنا، وشروط المستهلك تسمح باستخدام المحتوى في تحسين الخدمة (خطر على بيانات العملاء/المرضى). أي استخدام: حساب بلا بيانات حساسة وخطة مسماة بموافقة مالك. مصدر: [workstak.co](https://workstak.co/tools/manus) (تحقق 2026-12-26) |
| **Qwen** | عائلة نماذج Alibaba (Tongyi Qianwen): نماذج مفتوحة الأوزان أغلبها Apache-2.0 على GitHub/Hugging Face + API مدفوع عبر Alibaba Cloud Model Studio + وكيل برمجة مفتوح `qwen-code` ‏(31,651★، Apache-2.0، MCP ومهارات وsubagents) | الأوزان المفتوحة مجانية (تشغيل ذاتي يحتاج عتادًا)؛ API من $0.03/$0.13 لكل مليون توكن (Qwen3.7-Flash) إلى $2.50/$7.50 (Qwen3.7-Max)، والرائد Qwen3.8-Max ‏$2/$6؛ حسابات Model Studio الجديدة 1 مليون توكن مجانًا/نموذج لمدة 90 يومًا (سنغافورة فقط) | API متوافق عمليًا مع أدوات كثيرة، و`qwen-code` يدعم MCP ومهارات ونماذج متعددة؛ مهارات markdown منه مرشح آمن محتمل لاحقًا (مراجعة فردية، بلا سكربتات) — لم يُثبّت شيء | **مراقبة واعدة** — أرخص بديل API لمهام n8n الحجمية بعد الاستضافة، وخيار تشغيل ذاتي مستقبلي لبيانات حساسة؛ يحتاج حساب Alibaba Cloud ومفتاحًا وفوترة = قرار مالك. مصادر: [github.com/QwenLM](https://github.com/QwenLM)، [cloudzero.com](https://www.cloudzero.com/blog/qwen-api-pricing/) |
| **Claude (كلود)** | عائلة نماذج Anthropic — وهي عائلة النماذج التي يعمل بها مساعدنا أصلًا، ليست أداة منفصلة عندنا. يشمل Claude Code وClaude Duet (وكيل استباقي بكمبيوتر سحابي، خرج من المعاينة 2026-12-10، غير متاح في المنطقة الاقتصادية الأوروبية/بريطانيا/سويسرا بعد). Fable 5.2 بُحث 2026-12-21 (Higgsfield) ومدفوع | Free محدود؛ Pro ‏$20/شهر ($17 سنويًا)؛ Max ‏$100؛ Ultra ‏$200 (الأخيران مع كريدت API شهري بقيمتهما)؛ Team من $20/مقعد سنويًا؛ Duet مشمول في الخطط المدفوعة بلا تكلفة إضافية. API لكل مليون توكن: Haiku 5.5 ‏$0.10/$0.50، Sonnet 5.6 ‏$2/$10، Opus 5.6 ‏$4/$20، Fable 5.2 ‏$8/$40 | API رسمي + MCP (Anthropic صاحبة البروتوكول) + مهارات؛ ربطه بـ n8n ممكن كمزوّد نموذج بديل عن OpenAI | **عندنا عبر Muse** — لا اشتراك منفصل إلا بقرار مالك لسبب محدد (مثل Duet أو API لمهام حجمية)؛ أي مفتاح API وفوترة بقرار مالك. مصدر: [airanklab.com](https://www.airanklab.com/blog/claude-pricing) (تحقق 2026-12-23) |
| **Abdo Naser Duet 2** | **لا أثر موثوق لمنتج بهذا الاسم** في البحث. الأرجح أنه اسم وكيل Claude Duet مسمّى شخصيًا في قائمة وكلاء المالك (الأيقونة في الصورة تطابق أيقونة كلود، وحالته «لم يصل بعد») — أي نسخة Duet ثانية باسم شخص، لا أداة تُشترى أو تُربط | لا سعر — ليس منتجًا | لا API/MCP — يُدار من حساب Claude/Duet نفسه إن وُجد | **لا إجراء** — إن كان وكيل Duet عند المالك فهو تابع لاشتراك Claude المدفوع أعلاه؛ لا تثبيت ولا حساب. مصدر Duet: [apps.apple.com](https://apps.apple.com/iq/app/claude-duet-by-anthropic/id6803276000?platform=watch) |

الخلاصة: لا شيء يُثبّت أو يُشترى اليوم. القيمة الحقيقية المحتملة اثنتان:
Qwen كبديل API رخيص/ذاتي التشغيل بعد الاستضافة، وManus لمهام متقطعة بلا
بيانات حساسة — وكلاهما قرار مالك بخطة مسماة. Instinct يكرر Muse، وClaude
عندنا أصلًا، وAbdo Naser Duet 2 اسم وكيل لا منتج.


---

# Agency AI Tools Layer (English)

> **International Advertising Agency — Agency OS** · Updated 2026-12-29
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

## 5) Research 2026-12-21 — Cropus / Astra 6.3 / AutoPILOT + more tools

Owner request after a cropus.ai reel ("Astra 6.3 + AutoPILOT = 9 Agents",
"Claim your free usage"). Verified against official sites/repos, not the reel:

| Tool | What it really is | Price / free limits | Verdict |
|---|---|---|---|
| **Cropus AI + AutoPILOT** | Closed SaaS (sole proprietor registered in Israel per its terms): faceless Shorts (script/voice/visuals/edit), long-video clipping, scheduled posting. AutoPILOT is its single in-workspace agent — no official "9 agents" documentation, GitHub repo, or public MCP/API found. 1080p watermark-free export is paid-only | Free account with discretionary, withdrawable credits; Lite $5/mo (89 credits, clipping only), Starter $29 (600 credits ≈ 9 short videos), Plus $69 (1,500), Pro $129 (3,000); non-refundable | **Watch / owner decision** — no install, account, or payment without explicit named-plan approval. Overlaps Video Cutter #3 and Kling/Higgsfield; connecting a YouTube channel grants a third party publishing rights |
| **Astra 6.3** | **GPT-6.3 Astra** by OpenAI (released 2026-12-11): flagship model, native audio/video understanding, persistent mode. Not installable, not free | ChatGPT Plus and up, or API $8/$40 per 1M input/output tokens | **Owner decision** — workflows already read `OPENAI_MODEL`, so `gpt-6.3-astra` is a config choice once an OpenAI key/billing exist; no change or key without approval, mind token cost |
| **OpenShorts** | [mutonby/openshorts](https://github.com/mutonby/openshorts) — 10,743 stars, MIT, pushed 2026-12-20: long video → captioned 9:16 clips, face tracking, MCP/REST, optional publishing | Self-host free (suitable machine + own Gemini key); hosted 20 min/mo free watermarked, paid from $12/mo | **Partially adopted** — `agency-openshorts` skill installed via the safe route (Markdown only, no code/account/key) for Video Cutter #3; actually running it waits on hosting/key or an approved paid plan |
| **Postiz** | [gitroomhq/postiz-app](https://github.com/gitroomhq/postiz-app) — 44,271 stars, AGPL-3.0, active: scheduling/publishing/analytics for 30+ networks + MCP/API | Self-host free (server + per-network developer apps/approvals can take weeks); cloud from $29/mo, no free plan | **Watch** — useful after hosting, overlaps Meta Business Suite/n8n; no install or account now |
| **Umami** | [umami-software/umami](https://github.com/umami-software/umami) — 40,923 stars, MIT: cookieless web analytics | Self-host free; cloud Hobby free 100K events/mo, 1 site; Pro $20/mo | **Watch** — GA4 already runs on the clinic site; no tracking added to a live site without an approved change list |
| **MoneyPrinterTurbo** | [harry0703/MoneyPrinterTurbo](https://github.com/harry0703/MoneyPrinterTurbo) — 150,113 stars, MIT: local topic→short-video assembly (script, stock footage, voice, captions) | Software free; needs LLM + footage keys (Pexels free) or local alternatives | **Watch** — its official skill tells agents to install, run a script, and request keys without confirmation, which our rules forbid; no install/execution without code review + explicit approval |

Bottom line: the reel's "free" is a limited trial, not full operation. The
only thing actually added today is the OpenShorts instruction skill;
everything else is an owner decision at the prices above.

## 6) Research 2026-12-22 — AI Engineer roadmaps + Claude Code combos

Owner request after 4 screenshots (AI Engineer roadmap, 15 Claude Code
combinations, programming languages, languages behind popular apps). Full
plan: [`docs/AGENCY-TECH-STACK-PLAN.md`](AGENCY-TECH-STACK-PLAN.md).
Bottom line: engineer learning maps, not a shopping list; Claude Code combos
already map to assistant + skills + CI + n8n here. Installed via the safe
route (€0): `agency-playwright-qa` (microsoft/playwright-mcp 41,337★
Apache-2.0), `agency-rag-knowledge` (qdrant/qdrant 36,140★ Apache-2.0),
`agency-sentry-monitoring` (getsentry/sentry 46,024★; original skill).
Next, owner decision: Qdrant (free/self-host), Sentry Developer free then
Team $29/mo, Context7 free 1,000 calls/mo then Pro $10/seat. Watch:
Prometheus/Grafana/LangGraph/LlamaIndex/Obsidian/Notion/Linear/Vercel/
Stripe/Figma/Evidently. Rejected for the agency: model training, MLOps,
Kubernetes.

## 7) Research 2026-12-29 — Owner's agent list: Instinct / Manus / Qwen / Claude / Abdo Naser Duet 2

Owner request after a screenshot of his agent list (6 agents; Muse is the
current assistant, not researched). Already in place: Muse + 15 agency
skills + 23 n8n workflows + 33-agent roster. Prices below are published and
were read 2026-12-29 from the cited sources; no new accounts, purchases, or
API keys without owner approval of a named plan.

| Tool | What it really is | Price / free limits | Integration (API/MCP/skills) | Verdict |
|---|---|---|---|---|
| **Instinct** | Personal assistant by text/call from Spear Street Technology (San Francisco; founder ex-Sierra): books, buys, and runs errands across your apps; iPhone/Android apps; invite-only. Note: a different product shares the name (creative video/image suite from $9.99/mo per Capterra) — not this one | Free for now, no paid plan announced (terms revised 2026-11-17: currently without charge, fees may come later with notice; likely revenue is a cut of purchases). You pay only for what it buys you | No documented public API/MCP found; closed consumer product; WhatsApp restricted in most markets since 2026-12-14 under Meta rules | **Watch** — duplicates Muse's personal role, adds nothing the agency lacks; no connection or work account without owner decision. Source: [aiagentfieldguide.com](https://aiagentfieldguide.com/tools/instinct) |
| **Manus** | Autonomous cloud agent (Manus AI / Butterfly Effect, Singapore): one prompt → cited research, deck, website, or quick app on its own cloud computer. Manus files already sit in `docs/` added verbatim by the owner — no live connection | Free 300 credits/day (Manus 2.0 Lite); Pro $20/mo ($17 yearly) 4,000 credits; Max $200/mo 40,000; Team $20/seat/mo. Credits cover tokens, the cloud computer, and paid data; cost per task is hard to predict | Official v2 REST API + webhooks + custom skills, billed from the same credit balance; public MCP docs cover connecting external servers into Manus, not the reverse | **Watch / owner decision** — handy for occasional research/deck tasks but duplicates Muse + our skills, and consumer terms allow using content to improve the service (risk for client/patient data). Any use: no sensitive data, named plan, owner approval. Source: [workstak.co](https://workstak.co/tools/manus) (checked 2026-12-26) |
| **Qwen** | Alibaba's model family (Tongyi Qianwen): mostly Apache-2.0 open-weight models on GitHub/Hugging Face + paid API via Alibaba Cloud Model Studio + open coding agent `qwen-code` (31,651★, Apache-2.0, MCP/skills/subagents) | Open weights free (self-hosting needs hardware); API $0.03/$0.13 per 1M tokens (Qwen3.7-Flash) to $2.50/$7.50 (Qwen3.7-Max), flagship Qwen3.8-Max $2/$6; new Model Studio accounts get 1M free tokens/model for 90 days (Singapore only) | API works with common tooling; `qwen-code` supports MCP, skills, multi-model. Its markdown skills are a possible safe-route candidate later (individual review, no scripts) — nothing installed | **Promising watch** — cheapest API alternative for volume n8n tasks after hosting, and a future self-host option for sensitive data; needs an Alibaba Cloud account/key/billing = owner decision. Sources: [github.com/QwenLM](https://github.com/QwenLM), [cloudzero.com](https://www.cloudzero.com/blog/qwen-api-pricing/) |
| **Claude** | Anthropic's model family — the family our assistant already runs on, not a separate tool here. Includes Claude Code and Claude Duet (proactive agent with cloud computer; left preview 2026-12-10; not yet in EEA/UK/Switzerland). Fable 5.2 was researched 2026-12-21 (Higgsfield) and is paid | Free limited; Pro $20/mo ($17 yearly); Max $100; Ultra $200 (last two include equal monthly API credits); Team from $20/seat yearly; Duet included in paid plans at no extra cost. API per 1M tokens: Haiku 5.5 $0.10/$0.50, Sonnet 5.6 $2/$10, Opus 5.6 $4/$20, Fable 5.2 $8/$40 | Official API + MCP (Anthropic created the protocol) + skills; can serve n8n as an alternative model provider to OpenAI | **Already ours via Muse** — no separate subscription except by owner decision for a specific reason (e.g. Duet or volume API); any API key/billing is an owner decision. Source: [airanklab.com](https://www.airanklab.com/blog/claude-pricing) (checked 2026-12-23) |
| **Abdo Naser Duet 2** | **No reliable trace of a product by this name.** Most likely a personally named Claude Duet agent in the owner's agent list (icon matches Claude's; status "not arrived yet") — a second Duet instance named after a person, not a tool to buy or connect | No price — not a product | No API/MCP — managed from the Claude/Duet account itself if it exists | **No action** — if it is the owner's Duet agent it rides on the paid Claude subscription above; nothing to install or sign up for. Duet source: [apps.apple.com](https://apps.apple.com/iq/app/claude-duet-by-anthropic/id6803276000?platform=watch) |

Bottom line: nothing to install or buy today. Two real potential values:
Qwen as a cheap/self-hostable API after hosting, and Manus for occasional
non-sensitive tasks — both owner decisions with a named plan. Instinct
duplicates Muse, Claude is already ours, and Abdo Naser Duet 2 is an
agent's name, not a product.
