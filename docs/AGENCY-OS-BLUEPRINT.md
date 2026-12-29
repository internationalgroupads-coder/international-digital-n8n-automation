# Agency OS — نظام تشغيل الوكالة (المخطط الكامل)

> **الحالة: مخطط + المرحلة 1 مبنية (2026-12-10) + المرحلة 2 بدأت بـ 14 +
> ترقية أدوار 2026-12-20 (تعيين 8 أدوار؛ القائمة 33 دورًا).** وصف الوظائف:
> [`TEAM-ROLES.md`](TEAM-ROLES.md). الاستضافة والتشغيل الحي متوقفان حتى قرار
> المالك؛ التعيين توثيق وهندسة أدوار وربط أصول موجودة، لا أتمتة حية جديدة.
> فرع العمل: `feature/agency-os-2026-12-10` — مبني محليًا على `main` المحلي `a750f91`
> (8 commits — نسخة محلية قديمة؛ `main` البعيد 76 commit بعد دمج PR #4
> `4f5c012`). **تعذّر الـ Rebase محليًا من هذه الآلة** (الجلب المجهول من GitHub
> يرجع 404 — الحساب/المستودع غير مرئي علنًا أثناء التقييد). لذلك يُنشأ الفرع
> البعيد من `main` البعيد مباشرة عبر محرر الويب، وتُرفع الملفات الخمسة الجديدة،
> وتُطبَّق إضافتا `.env.example` و`ROADMAP.md` كتعديلات على نسختي `main` البعيد
> (لا استبدال كامل من النسخة القديمة).
>
> **الاختبار بصراحة:** تحقق ثابت فقط (`scripts/validate-workflows.py` + فحص
> JSON). **لم يتم استيراد أو تشغيل أي Workflow جديد على n8n حي في هذه الجولة**
> — لا استيراد، لا تنفيذ، لا إرسال حقيقي. كل Workflow جديد حالته NOT RUN حتى
> يُختبَر حسب `TESTING.md` (صف لكل Workflow في سجل الاختبار قبل تفعيله).

---

## 🇪🇬 العربية

### 1. الفكرة — من أين جاءت؟

المستخدم شارك لقطة شاشة من SkillTree بعنوان "How 48 AI Agents Run A One-Person
Company": 8 أقسام (تسويق، مبيعات، عمليات ومالية، إدارة، تقويم، بريد، عملاء
محتملين، معرفة)، في كل قسم وكلاء مسمّون (باحث أسئلة المشترين، كاتب بوستات،
قصّاص فيديو، رادّ على الرسائل، حاجز مكالمات، مرسل ترحيب، مجيب تذاكر دعم،
مرسل فواتير، كاتب عقود، حارس تقويم، فارز إيميلات، كاتب مسودات رد…) — وكلهم
يصبّون في **طابور موافقة واحد عند المؤسس**: لا شيء يُنشر أو يُرسل أو يُصرف
إلا بعد موافقة بشرية.

**Agency OS هو نفس الفكرة، مبنية على الواقع:** نفس المستودع، نفس الـ n8n،
نفس الـ Workflows العشرة الموجودة (00–09) كأساس — لا نعيد بناء ما يعمل،
ولا نكرر أي Workflow موجود. الفرق الوحيد: بدل 48 وكيلًا دفعة واحدة، نبني
**25 وكيلًا مسمّى على 3 مراحل** (المرحلة 1: 4 Workflows جديدة، 10–13)، ثم **8 أدوار معيّنة في 2026-12-20 فأصبحت القائمة 33 دورًا**،
وكل وكيل له وظيفة ومحفّز ومدخلات ومخرجات وبوابة بشرية مكتوبة باسمه.

### 2. العمل الحقيقي الذي يخدمه النظام

| | |
|---|---|
| **الوكالة** | International Advertising Agency — International Digital |
| **الخدمات** | Google Ads • Meta Ads • TikTok • Snapchat • SEO • Web Design • Visual Identity • Online Strategy |
| **الأسواق** | مصر • الخليج • أوروبا |
| **التواصل** | ‎+201010528200 • internationalgroupads@gmail.com • facebook.com/InternationalAdsagency |
| **العميل الطبي** | **الدكتورة منى مبارك — استشارية ألم مزمن**، دبلن (Affidea Clinic, Tallaght) + غالواي (Suite 8, Doughiska) |
| **حجز العيادة** | **واتساب ‎+353 85 179 6263 (wa.me/353851796263) هو طريق الحجز الإلكتروني الأساسي — والدكتورة منى نفسها تتواصل مع المريض هناك.** الإيميل drmubarak@paintreatment.ie بديل. لا يوجد نموذج حجز على الموقع — ولا يُخترع رابط أو موعد أو توفر. (تصحيح 2026-12-10: صيغة "لا يوجد حجز إلكتروني" كانت خاطئة — واتساب هو قناة الحجز الإلكتروني.) |

### 3. الأقسام الثمانية — والـ Workflows الموجودة (إعادة استخدام، لا تكرار)

| القسم | الـ Workflows الموجودة (00–09) | الجديد في Agency OS |
|---|---|---|
| **MARKETING — تسويق** | 04 (إنشاء محتوى + موافقة)، 07 (مركز التسويق اليومي) | **11** (مخطط تقويم محتوى أسبوعي) • **المحرر #29** • التخطيط #32 بتنسيق • المرحلة 2: 15 (قصّاص فيديو)، 16 (باحث زوايا إعلانية) |
| **SALES — مبيعات** | 08 (مركز الرد التلقائي)، 01 (التقاط ليد + رد) | **الوكيل #27** (تأهيل ومتابعة عبر 10) • المرحلة 2: 17 (حاجز مكالمات)، 18 (كاتب عروض) |
| **OPS + FINANCE — عمليات ومالية** | 03 (تقرير يومي)، 06 (تنبيه عميل جديد) | **المدير #28** • **الأمن السيبراني #31** • المرحلة 2: 19 (مذكّر فواتير)، 21 (مراقب مصاريف الأدوات) |
| **ADMIN — إدارة** | 06 (ترحيب عميل جديد) | **الموارد البشرية #30** (وظيفة داخل الإدارة) • **السكرتير #33** • المرحلة 2: 20 (كاتب عقود) |
| **CALENDAR — تقويم** | 03 و07 (مجدولة يوميًا) | **التخطيط #32** • السكرتير #33 بتنسيق • المرحلة 2: 22 (حارس تقويم + حاجز وقت تركيز) |
| **INBOX — بريد** | 05 (رد AI على إيميلات الليدز — مسودات فقط) | **موظف الاستقبال #26** عبر **12** (فرز بريد + مسودات) • **13** (مساعد صفحة د. منى — تعليقات + محادثة) • **14** (موجّه البريد الاجتماعي — إنستغرام + يوتيوب → فريق الموديريتور/المبيعات) |
| **LEAD — عملاء محتملون** | 02 (Meta Lead Ads → Sheets + واتساب)، 01 | **10** (تقييم + توجيه الليدز) • **13** (التقاط بيانات التواصل) |
| **KNOWLEDGE — معرفة** | `docs/` + قاعدة معرفة VIP (MANUS) | الأمن السيبراني #31 بتنسيق (ضوابط وتوثيق) • المرحلة 2: 23 (مزامنة قاعدة المعرفة)، 24 (مجيب تذاكر دعم) |

**القاعدة الذهبية:** أي Workflow من 00–09 يعمل لا يُعاد بناؤه ولا يُعدَّل.
Agency OS يضيف حولها فقط. Workflow 09 (رد صفحة د. منى) يبقى كما هو تمامًا —
Workflow 13 ملف منفصل بجانبه، وليس بديلًا عنه (انظر §6 لشرط الاشتراك).

### 4. قائمة الوكلاء والأدوار — 33 دورًا مسمّى (الأصلية 1–25 + المعيّنة 26–33)

كل وكيل: **الوظيفة / المحفّز / المدخلات / المخرجات / البوابة البشرية**.
الحالة: ✅ مبني (المرحلة 1) • 📋 مخطط (المرحلة 2) • 👤 بشري (ليس وكيلًا، بل البوابة نفسها).
الأدوار 26–33 عُيّنت في 2026-12-20 وحالاتها: **ACTIVE** فعّال الآن،
**READY** مبني/مُتحقق وينتظر التفعيل الحي، **PLANNED** مخطط فقط.
الوصف الوظيفي الكامل ومؤشرات الأداء في [`TEAM-ROLES.md`](TEAM-ROLES.md).

#### MARKETING — تسويق

| # | الوكيل | الوظيفة | المحفّز | المدخلات → المخرجات | البوابة البشرية |
|---|---|---|---|---|---|
| 1 | **Content Planner — مخطط المحتوى** ✅ (11) | يصيغ خطة محتوى أسبوعية للوكالة (7 أيام) | كل اثنين 09:00 القاهرة | خدمات الوكالة + أسواقها → صف في تبويب Content Plan | مراجعة واعتماد الخطة في الشيت — لا نشر تلقائي |
| 2 | **Post Writer — كاتب البوستات** ✅ (04) | يكتب مسودة بوست من فورم موضوع | فورم طلب محتوى | موضوع + منصة + لغة → مسودة في Content Queue | اعتماد في الشيت قبل أي نشر؛ انتظار 24 ساعة |
| 3 | **Video Cutter — قصّاص الفيديو** 📋 (15) | يجهّز مقاطع قصيرة من فيديو طويل (نقاط قص + كابشن) | فورم / مجدول | رابط فيديو → قائمة مقترحات قص | الإنسان يختار المقاطع وينشر بنفسه |
| 4 | **Ad Angle Finder — باحث الزوايا الإعلانية** ✅ (16) | يجمع أسئلة واعتراضات الجمهور الحقيقية لزوايا إعلانية | مجدول أسبوعي | تعليقات + رسائل → قائمة زوايا | لا يُستخدم أي نص حرفي من عميل دون مراجعة |

#### SALES — مبيعات

| # | الوكيل | الوظيفة | المحفّز | المدخلات → المخرجات | البوابة البشرية |
|---|---|---|---|---|---|
| 5 | **DM Replier — رادّ الرسائل** ✅ (08) | يرد على رسائل واتساب الواردة بمسودة AI | Webhook رسالة واردة | رسالة → رد + سجل | ساعات العمل فقط؛ الرد يرسله النظام بعد مسودة AI (مراجعة لاحقة في السجل) |
| 6 | **Call Booker — حاجز المكالمات** ✅ (17) | يصيغ مسودة اقتراح مواعيد مكالمة يزوّدها الإنسان بعد فحص تقويم الفريق | Webhook داخلي | تفضيل العميل + نوافذ مقترحة → مسودة اقتراح | الإنسان يؤكد الموعد قبل إرساله — لا إرسال ولا حجز ولا تعديل تقويم تلقائيًا |
| 7 | **Proposal Writer — كاتب العروض** ✅ (18) | يصيغ مسودة عرض خدمة من نطاق يزوّده الإنسان وأسعار يزوّدها المالك حرفيًا (أو placeholder) | Webhook داخلي | نطاق + أسعار مالك → مسودة عرض | الإنسان يراجع الأسعار ويرسل بنفسه — لا سعر يُخترع أبدًا، ولا إرسال تلقائي |

#### OPS + FINANCE — عمليات ومالية

| # | الوكيل | الوظيفة | المحفّز | المدخلات → المخرجات | البوابة البشرية |
|---|---|---|---|---|---|
| 8 | **Daily Reporter — المراسل اليومي** ✅ (03) | تقرير أداء يومي من بيانات حقيقية في Sheets | يوميًا 09:00 القاهرة | صفوف الليدز → إيميل تقرير | التقرير قراءة فقط؛ لا إجراء تلقائي |
| 9 | **Invoice Reminder — مذكّر الفواتير** ✅ (19) | يصيغ مسودة تذكير دفع من تفاصيل فاتورة يزوّدها الإنسان ومبلغ يزوّده المالك حرفيًا (أو placeholder) | Webhook داخلي | تفاصيل فاتورة + مبلغ مالك → مسودة تذكير | الإنسان يراجع المبلغ ويرسل بنفسه — لا مبلغ ولا رابط دفع يُخترع أبدًا، ولا إرسال ولا تحصيل تلقائي |
| 10 | **Spend Watcher — مراقب المصاريف** ✅ (21) | يصيغ مسودة تنبيه تجاوز مصاريف أدوات/اشتراكات من أرقام يزوّدها الإنسان ومبالغ/حدود يزوّدها المالك حرفيًا (أو placeholder) | Webhook داخلي | أداة + فترة + أرقام مالك → مسودة تنبيه للمالك | المالك يراجع ويتصرف يدويًا — لا مبلغ ولا حد ولا موعد تجديد يُخترع أبدًا، ولا صرف ولا إلغاء/ترقية اشتراك تلقائي |

#### ADMIN — إدارة

| # | الوكيل | الوظيفة | المحفّز | المدخلات → المخرجات | البوابة البشرية |
|---|---|---|---|---|---|
| 11 | **Onboarding Sender — مرسل الترحيب** ✅ (06) | يرحّب بالعميل الجديد وينبّه الفريق (Slack/Telegram/إيميل) | فورم عميل جديد | بيانات العميل → ترحيب + سجل | الترحيب قالب ثابت؛ الفشل في قناة لا يوقف الباقي |
| 12 | **Contract Drafter — كاتب العقود** ✅ (20) | يملأ قالب عقد يزوّده الإنسان ببيانات العميل كمسودة فقط (الرسوم من المالك حرفيًا أو placeholder) | Webhook داخلي | قالب بشري + بيانات العميل → مسودة عقد | محامٍ/مالك يراجع قبل أي إرسال أو توقيع — لا بند ولا رسم يُخترع أبدًا، ولا إرسال ولا توقيع تلقائي |

#### CALENDAR — تقويم

| # | الوكيل | الوظيفة | المحفّز | المدخلات → المخرجات | البوابة البشرية |
|---|---|---|---|---|---|
| 13 | **Calendar Keeper — حارس التقويم** 📋 (22) | يزامن مواعيد الفريق ويمنع التعارض | حدث تقويم جديد | أحداث → تنبيه تعارض | الإنسان يحسم التعارض |
| 14 | **Focus Blocker — حاجز وقت التركيز** 📋 (22) | يحجز وقت تركيز أسبوعي للفريق | مجدول أسبوعي | قواعد الفريق → حجوزات | قابلة للحذف من التقويم مباشرة |

#### INBOX — بريد

| # | الوكيل | الوظيفة | المحفّز | المدخلات → المخرجات | البوابة البشرية |
|---|---|---|---|---|---|
| 15 | **Email Sorter — فارز الإيميلات** ✅ (12) | يصنّف الإيميلات الواردة (LEAD/CLIENT/SUPPORT/SPAM/OTHER) | Gmail Trigger كل دقيقة | إيميل → تصنيف + صف سجل | التصنيف اقتراح؛ الإنسان يصححه في الشيت |
| 16 | **Reply Drafter — كاتب مسودات الرد** ✅ (12 + 05) | يكتب مسودة رد بلغة المرسل | إيميل مصنّف | إيميل → مسودة Gmail | **المسودة لا تُرسل أبدًا تلقائيًا** — إنسان يراجع ويرسل |
| 17 | **Dr Mona Page Assistant — مساعد صفحة د. منى** ✅ (13) | يرد على التعليقات والرسائل في صفحة د. منى، ويجمع بيانات التواصل، ويُبلغ الفريق بالإيميل | Webhook صفحة فيسبوك | تعليق/رسالة → رد + سجل + إيميل فريق | الرد العام قالب ثابت؛ الطبي يُحوَّل لبشري فورًا (انظر §6) |
| 18 | **Social Inbox Router — موجّه البريد الاجتماعي** ✅ (14) | يجمع تعليقات ورسائل إنستغرام + تعليقات يوتيوب لد. منى، ويوجّهها لفريق الموديريتور/المبيعات مع مسودة رد مقترحة | Webhook إنستغرام + استطلاع مجدول كل 30 دقيقة + Webhook يدوي احتياطي | تعليق/رسالة → سجل في تبويب Social Inbox + إيميل فريق بمسودة الرد | **الفريق هو من يرد — لا نشر تلقائي أبدًا**؛ الطبي يُحوَّل لبشري فورًا |
#### LEAD — عملاء محتملون

| # | الوكيل | الوظيفة | المحفّز | المدخلات → المخرجات | البوابة البشرية |
|---|---|---|---|---|---|
| 19 | **Lead Capturer — ملتقط الليدز** ✅ (01 + 02) | يحفظ الليد من الموقع وMeta Lead Ads في Sheets | Webhook ليد | ليد → صف + تنبيه واتساب | لا رد تلقائي على العميل هنا |
| 20 | **Lead Scorer — مقيّم الليدز** ✅ (10) | يقيّم الليد 0–100 (هاتف +30، إيميل +25، خدمة معروفة +25، رسالة طويلة +10، مصدر Meta/واتساب +10) | Webhook `/webhook/lead-score` | ليد → درجة + فئة HOT/WARM/COLD | الأوزان أولية — تُضبط بعد 30 يوم بيانات حقيقية |
| 21 | **Lead Router — موجّه الليدز** ✅ (10) | يوجّه حسب الفئة: HOT → مبيعات فورًا، WARM → متابعة 48 ساعة، COLD → رعاية | نتيجة التقييم | فئة → مسار + تنبيه للـ HOT فقط | التنبيه إيميل للفريق؛ الاتصال بالعميل بشري |

#### KNOWLEDGE — معرفة

| # | الوكيل | الوظيفة | المحفّز | المدخلات → المخرجات | البوابة البشرية |
|---|---|---|---|---|---|
| 22 | **Knowledge Keeper — حارس المعرفة** 📋 (23) | يزامن قاعدة معرفة VIP والملفات في `docs/` | تحديث ملف | ملف → فهرس محدّث | لا حذف تلقائي لأي محتوى |
| 23 | **Support Answerer — مجيب الدعم** 📋 (24) | يجيب عن أسئلة الدعم المتكررة من قاعدة المعرفة | رسالة دعم | سؤال → مسودة إجابة | الإنسان يراجع قبل الإرسال |
| 24 | **Error Watchdog — حارس الأعطال** ✅ (00) | ينبّه الفريق عند فشل أي Workflow | Error Trigger | خطأ → تنبيه Slack + إيميل | **لا يعيد المحاولة أبدًا** — التنبيه فقط |
| 25 | **Founder Approver — المؤسس المُعتمِد** 👤 | **إنسان — صاحب القرار النهائي في طابور الموافقة** | كل نشر/إرسال/صرف | مسودة → قرار اعتماد/رفض | هو البوابة نفسها — لا وكيل يحل محله |

#### الأدوار المعيّنة في 2026-12-20 (26–33)

اختيارات الربط: الاستقبال في INBOX لأنه الباب الأول للمحادثات؛ الوكيل في
SALES لأنه ممثل العميل والمتابعة لا وكيل AI عام؛ المدير في OPS + FINANCE
لأنه يملك التقارير والمصاريف وطابور الاعتماد؛ المحرر في MARKETING لجودة
المحتوى؛ HR وظيفة داخل ADMIN حتى يبقى النموذج 8 أقسام؛ الأمن السيبراني
أساسه OPS + FINANCE وبخط تنسيق مع KNOWLEDGE؛ التخطيط أساسه CALENDAR وبخط
مع MARKETING؛ السكرتير أساسه ADMIN وبخط مع CALENDAR.

| # | الدور | القسم | المسؤوليات | الأدوات / Workflows / المهارات | البوابة البشرية والحدود | الحالة |
|---|---|---|---|---|---|---|
| 26 | **Receptionist — موظف الاستقبال** | INBOX (+ LEAD) | استقبال التعليقات والرسائل والإيميل، جمع بيانات التواصل، التوجيه والتصعيد | 12 + 13 + 14، قوالب معتمدة، Sheets، إيميل الفريق | الطبي/العاجل لبشري؛ لا نصيحة طبية ولا أسعار ولا أسماء مرضى علنًا | **READY** — مبني ومُتحقق تجريبيًا؛ الحي ينتظر الاستضافة والتوكن |
| 27 | **Agency Representative — الوكيل** | SALES (+ LEAD) | تأهيل الليد، المتابعة، تحويل الاهتمام لمكالمة/عرض | 01 + 02 + 08 + 10، `agency-ads`، `agency-copywriting` | الإنسان يجري المكالمة ويرسل العرض ويعتمد السعر | **READY** — التقييم والتوجيه مُتحقق منهما؛ الالتقاط الحي معلق |
| 28 | **Manager — المدير** | OPS + FINANCE | التقارير، الأولويات، طابور الموافقة، متابعة الأرقام والعوائق | 00 + 03 + 07 + 10، ROADMAP، Sheets، CI | اعتماد أول وتوصية؛ المؤسس #25 نهائي للنشر/الإرسال/الصرف | **READY** — الأصول مبنية؛ البيانات الحية تنتظر الربط |
| 29 | **Editor — المحرر** | MARKETING | تحرير النص والتصميم والفيديو، فحص الادعاءات، بوابة جودة 85/100 | `agency-copywriting`، `agency-ad-creative`، `agency-impeccable`، `agency-ui-ux-pro-max`، 04 | لا نشر بلا اعتماد بشري؛ يفرض قواعد أسماء المرضى والأسعار والصور الحقيقية | **ACTIVE** — مهارات مثبّتة |
| 30 | **Human Resources — الموارد البشرية** | ADMIN / HR | بطاقات أدوار، تهيئة، تدريب، مصفوفة صلاحيات | حزمة HR Onboarding وقوالب أدوار (`docs/HR-ONBOARDING-PACK.md`) | المؤسس يعتمد التوظيف والأجور والصلاحيات الحساسة؛ لا بيانات مرضى إطلاقًا | **READY** — الحزمة مبنية 2026-12-21 |
| 31 | **Cybersecurity Officer — موظف الأمن السيبراني** | OPS + FINANCE (+ KNOWLEDGE) | فحص الأسرار والصلاحيات، تثبيت الإصدارات، تدقيق شهري، سلامة التغييرات | CI secrets check، 00، compose المثبّت، وثائق النسخ/التراجع | لا لمس لموقع حي بلا اعتماد وقائمة تغييرات ونسخة/تراجع مؤكدين | **ACTIVE — جزئيًا**؛ التدقيق الشهري مخطط |
| 32 | **Planning Officer — موظف التخطيط** | CALENDAR (+ MARKETING) | خطة محتوى/حملات/بناء، كشف التعارض، مقارنة المخطط بالفعلي | 11، ROADMAP، `agency-social`، `agency-ads`، `agency-competitors` | المالك يعتمد الأولويات والميزانية والإطلاق | **ACTIVE — جزئيًا**؛ أتمتة 11 READY وتنتظر الاستضافة |
| 33 | **Secretary — السكرتير** | ADMIN (+ CALENDAR) | مواعيد، تذكيرات، محاضر، قوائم إجراءات ومتابعة داخلية | Workflow 25 سكرتير (مسودات + متابعة متأخرات) + بريد/شيت | لا إرسال خارجي أو تأكيد موعد أو تعديل تقويم آخر بلا اعتماد | **READY** — مبني 2026-12-20، دُمج في main 2026-12-21؛ الحي ينتظر الاستضافة |

#### الهيكل التنظيمي

```text
المؤسس المُعتمِد #25 (إنسان — القرار النهائي: نشر / إرسال / صرف / تغيير حي)
└── المدير #28 (تقارير + أولويات + طابور اعتماد أول)
    ├── MARKETING: مخطط المحتوى #1، كاتب البوستات #2، قصّاص الفيديو #3،
    │              باحث الزوايا #4، المحرر #29، التخطيط #32 (تنسيق)
    ├── SALES: رادّ الرسائل #5، حاجز المكالمات #6، كاتب العروض #7، الوكيل #27
    ├── OPS + FINANCE: المراسل اليومي #8، مذكّر الفواتير #9،
    │                  مراقب المصاريف #10، الأمن السيبراني #31
    ├── ADMIN: مرسل الترحيب #11، كاتب العقود #12، الموارد البشرية #30، السكرتير #33
    ├── CALENDAR: حارس التقويم #13، حاجز التركيز #14، التخطيط #32، السكرتير #33 (تنسيق)
    ├── INBOX: فارز الإيميلات #15، كاتب المسودات #16، مساعد د. منى #17،
    │          موجّه البريد الاجتماعي #18، موظف الاستقبال #26
    ├── LEAD: ملتقط الليدز #19، مقيّم الليدز #20، موجّه الليدز #21
    └── KNOWLEDGE: حارس المعرفة #22، مجيب الدعم #23، حارس الأعطال #24،
                   الأمن السيبراني #31 (تنسيق ضوابط وتوثيق)
```

المدير ينسّق ويجهّز القرار، ولا يلغي بوابة المؤسس. الأدوار ذات الخط الثاني
تظهر في قسمين للتنسيق فقط؛ لكل دور مسؤولية ومالك واحد في جدول القائمة.

### 5. المرحلة 1 — ما تم بناؤه (Workflows 10–13)

| # | الملف | القسم | المحفّز | ما يفعله (باختصار) | البوابة البشرية |
|---|---|---|---|---|---|
| 10 | `workflows/10-lead-scoring-routing.json` | LEAD | Webhook POST `/webhook/lead-score` (مصادقة Header) | يقيّم الليد 0–100 ويوجّهه؛ الـ HOT ينبّه الفريق بالإيميل فورًا | التقييم حسابي فقط؛ الاتصال بالعميل بشري |
| 11 | `workflows/11-content-calendar-planner.json` | MARKETING | مجدول: كل اثنين 09:00 القاهرة | يصيغ خطة محتوى أسبوعية (7 أيام) للوكالة ويحفظها في تبويب Content Plan | الخطة PENDING APPROVAL — لا نشر تلقائي؛ محتوى د. منى الطبي **ليس** في هذه الخطة أبدًا |
| 12 | `workflows/12-inbox-triage.json` | INBOX | Gmail Trigger (كل دقيقة) | يصنّف إيميلات الوكالة ويكتب مسودة رد بلغة المرسل | **المسودة لا تُرسل** — إنسان يراجع ويرسل؛ إيميلات الوكالة نفسها تُتخطى (ضد الحلقة المفرغة) |
| 13 | `workflows/13-dr-mona-comment-reply-notify.json` | INBOX + LEAD | Webhook صفحة فيسبوك (تعليقات + رسائل) | يرد على تعليقات صفحة د. منى (قالب ثابت علنًا + رسالة خاصة)، ويتحادث في Messenger لجمع الاسم/الهاتف/الإيميل، ويُبلغ الفريق بالإيميل | الطبي يُحوَّل لبشري؛ التفاصيل الكاملة في §6 |

**المرحلة 2 بدأت بـ 14** (انظر §14): موجّه البريد الاجتماعي (إنستغرام + يوتيوب → فريق الموديريتور/المبيعات) — مبني على فرع `feature/agency-os-phase2-2026-12-10`، تحقق ثابت فقط.

**تبويبات Sheets المطلوبة (إعداد قبل التفعيل):** في شيت الوكالة (`GOOGLE_SHEET_LEADS_ID`):
تبويب `Lead Scores`؛ وفي شيت المحتوى (`GOOGLE_SHEET_CONTENT_ID`): تبويب
`Content Plan`؛ وفي شيت جديد (`GOOGLE_SHEET_INBOX_ID`): تبويب `Inbox Triage`؛
وفي شيت د. منى (`DRMONA_GOOGLE_SHEET_ID`): تبويبا `Conversations` و`Leads`، **بالإضافة إلى تبويب `Social Inbox`** (لـ 14 — يحتاج صف رأسي + صف Seed).

### 6. Workflow 13 بالتفصيل — مساعد صفحة الدكتورة منى (محادثة + التقاط ليد)

#### 6.1 لماذا Webhook واحد؟

Meta تسمح بـ **Callback URL واحد لكل تطبيق** — لذلك التعليقات والرسائل
تصل كلها إلى نفس المسار `/webhook/dr-mona-page-events` (POST للفعاليات +
GET للتحقق)، والـ Workflow يفرّع داخليًا حسب نوع الحدث (تعليق `feed` أو
رسالة `messaging`). **Workflow 09 لم يُمسّ** ويبقى كما هو؛ لكن لا يمكن
تشغيل 09 و13 على اشتراك Webhook واحد — كل واحد يحتاج اشتراك تطبيق Meta
منفصل (أو يُفعَّل واحد منهما فقط على التطبيق الحالي). هذا قرار إعداد،
وليس تغييرًا في الكود.

#### 6.2 فرع التعليقات (عام + خاص)

1. **تخطّي تعليقات الصفحة نفسها:** إذا كان `from.id` يساوي
   `DRMONA_META_PAGE_ID` → يُسجَّل `SKIPPED_PAGE_OWN` فقط، بلا رد.
2. **الرد العام — قالب ثابت فقط** (لا نص AI حر في العلن أبدًا، لا أسماء
   مرضى، لا محتوى طبي، لا أسعار):
   > "شكرًا لتواصلك معنا — أرسلنا لك رسالة خاصة، وفريقنا جاهز لمساعدتك.
   > Thank you for reaching out — we've sent you a private message and our
   > team is ready to help."
3. **الرسالة الخاصة (هي التواصل نفسه — "تم التواصل"):** عبر
   `POST /{comment-id}/private_replies` — تحية ثابتة + سؤال عن الاسم
   (بداية آلة الحالات). تعمل خلال 7 أيام من التعليق.
4. **تعليق طبي؟** فحص كلمات (ألم/علاج/تشخيص/دواء/أعراض + pain/diagnosis/
   treatment/dose/symptom…) → نصا تسليم ثابتان (عام + خاص) + `NEEDS_HUMAN`
   + حالة `handover` (تجمّد آلة الحالات — لا أسئلة آلية بعدها).
5. **التسجيل + الإبلاغ:** كل تعليق يُسجَّل في تبويب `Conversations`، وحالة
   أولية في تبويب `Leads`، **وإيميل فوري للفريق** (انظر §6.5).

#### 6.3 فرع Messenger — آلة حالات محادثة (Lead Capture)

الحالة تُحفظ في تبويب `Leads` — كل رسالة تضيف صفًا جديدًا، و"الحالة
الحالية" هي **آخر صف لذلك المرسل**. الخطوات:

| الخطوة | ماذا يحدث | السؤال التالي |
|---|---|---|
| `new` | لا صف سابق — تحية + سؤال عن الاسم | `awaiting_name` |
| `awaiting_name` | الرسالة الواردة تُحفظ كـ **الاسم** | `awaiting_phone` |
| `awaiting_phone` | الرسالة الواردة تُحفظ كـ **الهاتف** | `awaiting_email` |
| `awaiting_email` | الرسالة الواردة تُحفظ كـ **الإيميل** | `confirmed` |
| `confirmed` | تأكيد البيانات المجمعة + إرشاد الحجز + **إيميل الفريق بالليد الكامل** | `done` |
| `done` | محادثة عامة — معلومات العيادة فقط | `done` |
| `handover` | مجمّدة — الرد الثابت "سيرد عليك فريق العيادة شخصيًا" فقط | `handover` |

**قواعد المحادثة (صارمة):**
- سؤال واحد في كل مرة، بلغة المرسل (عربي/إنجليزي)، max 60 كلمة.
- **لا يُسأل أبدًا عن تفاصيل طبية** (تشخيص/أعراض/تاريخ مرضي). إذا تطوّع
  الشخص بمعلومة صحية → لا تُناقَش، تُسجَّل كما هي، ويُحوَّل لبشري
  (`NEEDS_HUMAN`).
- لا نصيحة طبية، لا تشخيص، لا وعود علاج أو نتائج، **لا أسعار إطلاقًا**،
  لا طلب بيانات دفع أو كلمات سر.
- **الحجز (تصحيح 2026-12-10):** واتساب ‎+353 85 179 6263 هو طريق الحجز
  الإلكتروني **الأساسي** — "والدكتورة منى نفسها تتواصل معك هناك".
  الإيميل drmubarak@paintreatment.ie بديل. لا يوجد نموذج حجز على الموقع —
  لا يُخترع رابط/موعد/توفر. **المساعد لا يقول أبدًا إن الحجز الإلكتروني
  غير موجود.**
- **ساعات العمل (قاعدة توجيه فقط):** دبلن، الاثنين–السبت 09:00–17:00.
  خارج الساعات: المساعد يقول إن العيادة ستتواصل خلال ساعات العمل، **ويجمع
  البيانات ويسجّلها على أي حال**. ملاحظة: تذييل الموقع ما زال متعارضًا في
  ساعات السبت، والمستخدم أمر بترك ساعات العمل دون تعديل — هذه القاعدة
  للتوجيه داخل المساعد فقط، وليست تعديلًا لأي ساعات منشورة.

#### 6.4 حدود معروفة (بصراحة — لم تُختبر حيًا)

- **صف أولي (Seed row) إلزامي:** قراءة Sheets لتبويب `Leads` فارغ تعيد صفر
  صفوف، فلا يعمل عقدة الحالة للّيد الأول إطلاقًا. الإعداد: أنشئ تبويب
  `Leads` بالعناوين + صف أولي واحد (مثال: sender = `SEED`، step = `done`)،
  ويمكن حذفه لاحقًا.
- **لا إزالة تكرار (Dedupe):** إذا أرسل Meta نفس الحدث مرتين، سيُسجَّل
  مرتين — الإزالة بالسجل في المرحلة 2، ولا يُدَّعى أنها مثبتة.
- **استخراج الاسم/الهاتف/الإيميل قائم على موضع الرسالة** (الرسالة = إجابة
  السؤال المعلق) — وليس تحققًا من الصيغة. الفريق يراجع البيانات في الشيت
  قبل الاتصال.
- **الذاكرة الحقيقية متعددة الأدوار تعتمد على بحث Sheets** — لم تُختبر حيًا
  في هذه الجولة (تحقق ثابت فقط).

#### 6.5 إيميل الفريق — يُرسَل مباشرة (وليس مسودة)

بناءً على تعليم صريح من المستخدم ("ابلاغ فريق العمل عبر الايميل مباشر")،
إيميلات Workflow 13 **تُرسَل** (Gmail Send)، على عكس مسودات Workflows
01/05/12. المستلمون **الاثنان معًا** (قرار المستخدم 2026-12-10 ~10:56):
**internationalgroupads@gmail.com** (الوكالة) **و**
**drmubarak@paintreatment.ie** (د. منى) — عبر متغير البيئة
`TEAM_NOTIFY_EMAILS` (قيم مفصولة بفواصل)، ولا عنوان مكتوب داخل ملف الـ JSON.
يُرسَل الإيميل عند: كل تعليق، كل رسالة تحتاج بشريًا، وكل ليد مكتمل
(`confirmed`) مع البيانات المجمعة + ملخص المحادثة. الإيميل الداخلي قد
يذكر اسم المُعلِّق؛ **العلن لا يذكر أسماء مرضى أبدًا**.

### 7. فصل المستأجرين (Tenant Separation) — كما هو، بلا تغيير

- **الوكالة** (`international_agency`، Africa/Cairo): Workflows 01–08، 10–12.
- **د. منى** (`dr_mona_mubarak`، Europe/Dublin): Workflows 09 و13 **فقط** —
  تستخدم فقط `DRMONA_*` (توكن Meta للصفحة، توكن التحقق، شيت العيادة،
  Credential منفصل "Google Sheets — Dr Mona"). لا تشارك أبدًا شيت الوكالة
  أو توكن Meta الخاص بها أو Credential جوجل الخاص بها.
- ملف `config/tenants.json` مرجع البيانات الوصفية (بلا أسرار) — موجود على
  `main` البعيد؛ راجع `docs/WORKFLOW_ARCHITECTURE.md` §3.

### 8. متغيرات البيئة الجديدة (المرحلة 1)

| المتغير | يستخدمه | القيمة |
|---|---|---|
| `GOOGLE_SHEET_INBOX_ID` | 12 | ID شيت فرز البريد (جديد) |
| `DRMONA_META_PAGE_ID` | 13 | ID صفحة فيسبوك الرقمي (لتمييز تعليقات الصفحة نفسها) |
| `TEAM_NOTIFY_EMAILS` | 13 | `internationalgroupads@gmail.com,drmubarak@paintreatment.ie` |
| (الموجودة) `GOOGLE_SHEET_LEADS_ID`، `GOOGLE_SHEET_CONTENT_ID`، `DRMONA_GOOGLE_SHEET_ID`، `TEAM_ALERT_EMAIL`، `OPENAI_MODEL` | 10–13 | كما في `.env.example` |

كلها موثقة في `.env.example` (قسم Agency OS) — والـ Validator يرفض أي
`$env.*` غير معلن هناك.

| `MODERATOR_TEAM_EMAIL` | 14 | `internationalgroupads@gmail.com` — **الوكالة فقط** (قرار 2026-12-10) |
| `DRMONA_INSTAGRAM_BUSINESS_ID` | 14 | **PENDING_DISCOVERY** — يُكتشف من Meta Business Suite |
| `YOUTUBE_API_KEY` | 14 | PENDING — مفتاح YouTube Data API v3 |
| `YOUTUBE_CHANNEL_ID` | 14 | **PROVISIONAL** — المعرف غير مؤكد (انظر §14) |

### 9. المرحلة 2 — التالي (14 مبني، الباقي مخطط)

| # | Workflow | القسم | الوكيل | ملاحظة |
|---|---|---|---|---|
| 14 | `14-social-inbox-router.json` | INBOX + LEAD | Social Inbox Router | ✅ **مبني** — إنستغرام + يوتيوب → فريق الموديريتور/المبيعات (انظر §14) |
| 15 | `15-video-cutter-brief.json` | MARKETING | Video Cutter | مقترحات قص + كابشن من فيديو طويل |
| 16 | `16-ad-angle-research.json` | MARKETING | Ad Angle Finder | ✅ **مبني 2026-12-24** — زوايا إعلانية من أسئلة الجمهور (مسودات فقط، بوابة اعتماد قبل أي إطلاق) |
| 17 | `17-call-booker.json` | SALES | Call Booker | ✅ **مبني 2026-12-25** — مواعيد مكالمات مقترحة (مسودات فقط، الإنسان يؤكد قبل أي إرسال) |
| 18 | `18-proposal-writer.json` | SALES | Proposal Writer | ✅ **مبني 2026-12-26** — مسودة عرض (الأسعار من المالك حرفيًا أو placeholder، الإنسان يرسل) |
| 19 | `19-invoice-reminder.json` | OPS + FINANCE | Invoice Reminder | ✅ **مبني 2026-12-27** — مسودة تذكير دفع (المبالغ من المالك حرفيًا أو placeholder، الإنسان يرسل) |
| 20 | `20-contract-drafter.json` | ADMIN | Contract Drafter | ✅ **مبني 2026-12-28** — مسودة عقد من قالب بشري (الرسوم من المالك حرفيًا أو placeholder، محامٍ/مالك يراجع قبل التوقيع) |
| 21 | `21-spend-watcher.json` | OPS + FINANCE | Spend Watcher | ✅ **مبني 2026-12-29** — مسودة تنبيه تجاوز مصاريف (المبالغ/الحدود من المالك حرفيًا أو placeholder، المالك يتصرف يدويًا) |
| 22 | `22-calendar-keeper.json` | CALENDAR | Calendar Keeper + Focus Blocker | منع تعارض + وقت تركيز |
| 23 | `23-knowledge-base-sync.json` | KNOWLEDGE | Knowledge Keeper | فهرسة `docs/` وقاعدة VIP |
| 24 | `24-support-ticket-answerer.json` | KNOWLEDGE | Support Answerer | مسودات من قاعدة المعرفة |

### 10. المرحلة 3 — لاحقًا (أفكار، بلا أرقام بعد)

محسّن أداء إعلانات (قراءة Insights + اقتراحات بشرية)، طالب تقييمات
(بعد زيارة — بموافقة العيادة)، مراقب مراجعات Google Business (قراءة
فقط — **بلا أي تعديل على GBP** حسب تعليم المستخدم)، مزامنة تقويم العيادة
(طلبات فقط، لا تأكيد مواعيد — مثل migration 001).

### 11. قواعد تقنية — دروس PR #4 (مطبقة في 10–13)

Sheets `sheetId` (لا `documentId`) • كل Webhook له `webhookId` • شروط IF
بصيغة v1 و`equal` (لا `equals`) • رؤوس Respond بصيغة `entries` • HTTP
بـ typeVersion 4.5 • OpenAI بـ `modelId` + `{{$env.OPENAI_MODEL}}` +
credential من نوع `openAiApi` • بيانات الـ Webhook تُقرأ من `$json.body`
• شروط IF المنطقية تتضمن `"value2": true` • formTrigger بـ typeVersion 2
مع path + webhookId • credential جوجل من نوع `googleApi` • كل الـ credentials
في الملفات `id: null` (تُربط في واجهة n8n) • صفر `example.com` • صفر أسرار
حقيقية • لا أسعار/توفر/نتائج مُخترعة.

### 12. ما لم يُختبر (بصراحة)

- لم يُستورد أي من Workflows 10–13 على n8n (لا محلي ولا سحابي) في هذه
  الجولة — التحقق ثابت فقط.
- لم يُستورد Workflow 14 أيضًا — التحقق ثابت فقط. لم تُختبر: Webhook إنستغرام،
الاستطلاعان المجدولان (إنستغرام/يوتيوب)، إزالة التكرار، مسودة الرد، وإيميل
فريق الموديريتور.
- لم تُختبر: مصادقة Webhook لـ 10، جدولة 11، Gmail Trigger لـ 12،
  تحقق Meta لـ 13، `private_replies`، آلة الحالات عبر Sheets، ساعات
  العمل بدبلن، وإرسال Gmail إلى العنوانين.
- قبل تفعيل أي Workflow: استيراد ملف واحد في كل مرة على نسخة اختبار
  (كما في PR #4 — الاستيراد الجماعي يفشل بسبب Tag مشترك)، بيانات اختبار
  ثابتة من `TESTING.md`، وصف PASS في سجل الاختبار مع التاريخ والشاهد.

### 13. قرارات مطلوبة من المستخدم

1. **المرحلة 2 بدأت بـ 14** (طلب المستخدم 2026-12-10: توجيه تعليقات
   ورسائل د. منى من فيسبوك + إنستغرام + يوتيوب لفريق الموديريتور/المبيعات).
   **التالي بعد 14؟** (الاقتراح: SALES — 17/18 — لأن الليدز من 10 تحتاج
   إغلاقًا، أو MARKETING — 15/16.)
2. **اشتراك Meta لـ 13:** تطبيق Meta ثانٍ لصفحة د. منى، أم يُفعَّل 13
   بدل 09 على التطبيق الحالي؟ (يحتاج Page Access Token + اشتراك Webhook —
   نفسه المطلوب لـ 09، وما زال معلقًا.)
3. **إنشاء تبويبات Sheets** (الجدول في §5) + صف Seed لتبويب `Leads` في
   شيت د. منى.
4. **تأكيد:** هل يبقى إيميل الفريق في 13 على العنوانين معًا؟ (القرار
   الحالي: نعم — "الاثنين لو امكن" 2026-12-10.)
5. **Workflow 14 — بنود معلقة:** اكتشاف `DRMONA_INSTAGRAM_BUSINESS_ID`
   (من Meta Business Suite)؛ مفتاح `YOUTUBE_API_KEY`؛ تأكيد
   `YOUTUBE_CHANNEL_ID` (المعرف PROVISIONAL)؛ قرار اشتراك Meta لـ Webhook
   إنستغرام (تطبيق ثانٍ أم إضافة كائن إنستغرام لتطبيق 13). **إيميل فريق
   14 محسوم: الوكالة فقط** (`MODERATOR_TEAM_EMAIL` =
   internationalgroupads@gmail.com — قرار المستخدم "لا الوكالة" 2026-12-10)؛
   إيميل د. منى يبقى على 13 فقط.

---

### 14. Workflow 14 بالتفصيل — موجّه البريد الاجتماعي (إنستغرام + يوتيوب → فريق الموديريتور)

**طلب المستخدم (2026-12-10 ~12:36):** إرسال تعليقات ورسائل الدكتورة منى
من فيسبوك وإنستغرام ويوتيوب إلى فريق الموديريتور/المبيعات **ليردّوا هم**.
النظام يوجّه + يقترح مسودة رد — **لا يرد تلقائيًا أبدًا على إنستغرام
أو يوتيوب**. فيسبوك مغطّى أصلًا بـ 13 (تعليقات + Messenger بمحادثة ذكية) —
14 يضيف إنستغرام ويوتيوب، **بالإضافة إلى Webhook يدوي احتياطي** يرسل عبره
الفريق أي عنصر فاته 13 (بما فيه فيسبوك).

#### 14.1 المحفّزات الثلاثة

| المحفّز | النوع | ماذا يجلب |
|---|---|---|
| Webhook POST `/webhook/dr-mona-instagram-events` (+ GET للتحقق) | Meta Graph API — كائن `instagram` (تعليقات + رسائل مباشرة) | تعليق/رسالة إنستغرام لحظة وصولها |
| مجدول كل 30 دقيقة (×2) | استطلاع احتياطي: Graph API (وسائط + تعليقات إنستغرام) + YouTube Data API v3 `commentThreads` | تعليقات فاتها الـ Webhook — مع إزالة تكرار بالـ `item_id` مقابل تبويب Social Inbox |
| Webhook POST `/webhook/dr-mona-social-fallback` (مصادقة Header `X-Webhook-Secret`) | يدوي — الفريق يرسل JSON `{platform, author, text, link}` | أي عنصر فاته 13 (بما فيه فيسبوك) |

**ملاحظة إعداد صادقة:** Meta تسمح بـ Callback URL واحد لكل تطبيق —
Webhook إنستغرام يحتاج **تطبيق Meta ثانٍ** (لأن 13 يستخدم مسارًا آخر)،
أو إضافة كائن إنستغرام إلى تطبيق 13 مع تعديل التوجيه فيه (قرار إعداد،
وليس تغييرًا في الكود — و13 لم يُمسّ هنا). الاستطلاع المجدول يعمل حتى
بدون اشتراك Webhook.

#### 14.2 خط الأنابيب المشترك (كل العناصر)

استخراج/تطبيع → إزالة تكرار (المستطلَع فقط) → فرز طبي (كلمات EN+AR،
نفس قائمة 13) → OpenAI يصيغ **مسودة رد مقترحة للفريق** (مسودة فقط) →
حفظ في تبويب `Social Inbox` (شيت د. منى) → **إيميل Gmail يُرسَل للفريق**
بالمنصة والكاتب والنص والرابط والمسودة المقترحة.

**إيميل الفريق في 14 — الوكالة فقط (قرار منفصل عن 13):**
`MODERATOR_TEAM_EMAIL` = `internationalgroupads@gmail.com` — قرار
المستخدم 2026-12-10 ~12:39 ("لا الوكالة"). إيميل د. منى
(drmubarak@paintreatment.ie) **لا يصل إليه إشعار من 14 أبدًا**؛ يبقى
على إشعارات 13 فقط (قرار "الاثنين" السابق). لا يُخلط بين القائمتين.

#### 14.3 قواعد صارمة (مثل 13 + إضافات)

- **يوتيوب قراءة فقط:** لا نشر ولا حذف تعليقات تلقائيًا أبدًا.
- **إنستغرام: الرد بشري فقط** — المساعد يقترح مسودة، والفريق يرسل.
- لا نصيحة طبية، لا تشخيص، لا أسعار، لا أسماء مرضى في أي مسودة؛ الطبي
  → `NEEDS_HUMAN`.
- إرشاد الحجز (فقط إذا سُئل عنه): واتساب ‎+353 85 179 6263 هو طريق
  الحجز الإلكتروني الأساسي (الدكتورة نفسها تتواصل هناك)؛ الإيميل بديل.
- ساعات دبلن (الاثنين–السبت 09:00–17:00) سياق في الإيميل فقط — ليست
  حاجزًا ولا تعديلًا لساعات منشورة.

#### 14.4 بنود معلقة (بصراحة — لم تُختبر حيًا)

- `DRMONA_INSTAGRAM_BUSINESS_ID` **غير معروف** — يُكتشف من Meta
  Business Suite (الحساب المرتبط بصفحة فيسبوك). لا يُخترع ID أبدًا.
- `YOUTUBE_API_KEY` معلق — يُنشأ في Google Cloud Console.
- `YOUTUBE_CHANNEL_ID` **PROVISIONAL/غير مؤكد** — المعرف
  `@MonaMubarakDublin` مؤكد في المستندات، لكن الـ ID نفسه غير موثق
  في أي ملف بالمستودع؛ المرشح من الذاكرة `UCBgByFx8BKUl0eQ-ZfRUgsg`
  **يجب تأكيده في YouTube Studio قبل الاستخدام**، ولا يُعتمد عليه.
- تبويب `Social Inbox` يحتاج صف رأسي + **صف Seed واحد** (وإلا قراءة
  الشيت الفارغة تعيد صفر صفوف فلا تعمل عقد إزالة التكرار — نفس قيد 13).
- لم يُختبر: Webhook إنستغرام، الاستطلاعان، إزالة التكرار، المسودة،
  وإيميل فريق الموديريتور (تحقق ثابت فقط).


## 🇬🇧 English

### 1. The idea

The user shared a SkillTree screenshot, "How 48 AI Agents Run A One-Person
Company": 8 departments (Marketing, Sales, Ops + Finance, Admin, Calendar,
Inbox, Lead, Knowledge), named agents in each (buyer question finder, post
writer, video cutter, DM replier, call booker, onboarding sender, support
ticket answerer, invoice sender, contract drafter, calendar keeper, email
sorter, reply drafter…), all feeding **one founder-approval queue**: nothing
is published, sent or spent without a human yes.

**Agency OS is the same idea, built on reality:** the same repo, the same
n8n, the same ten existing workflows (00–09) as the foundation — nothing
that works is rebuilt, no existing workflow is duplicated. Instead of 48
agents at once, we build **25 named agents in 3 phases**, then appointed **8 roles on 2026-12-20 for a 33-role roster** (Phase 1: 4 new
workflows, 10–13), each with a written job, trigger, inputs, outputs and
human gate.

### 2. The real business

International Advertising Agency — International Digital (Google/Meta/
TikTok/Snapchat Ads, SEO, Web Design, Visual Identity, Online Strategy;
Egypt, Gulf, Europe; +201010528200, internationalgroupads@gmail.com) and
**Dr Mona Mubarak, Chronic Pain Consultant** (Dublin — Affidea Clinic
Tallaght; Galway — Suite 8, Doughiska). **Booking: WhatsApp +353 85 179 6263
(wa.me/353851796263) is the primary ONLINE booking route — Dr Mona herself
talks with the patient there.** Email drmubarak@paintreatment.ie is the
alternative. There is no website booking form — never invent a booking link,
date or availability. (Correction 2026-12-10: the earlier "no online
booking" wording was wrong — WhatsApp IS the online booking channel.)

### 3. The eight departments — existing workflows reused (see §3 table above)

Existing workflows 00–09 map to the departments as in the Arabic table;
Phase 1 adds 10 (LEAD), 11 (MARKETING), 12 (INBOX) and 13 (INBOX + LEAD);
Phase 2 adds 14 (built) and 15–24 (planned). The 2026-12-20 appointed
roles map as: Receptionist #26 → INBOX, Agency Representative #27 → SALES,
Manager #28 → OPS + FINANCE, Editor #29 → MARKETING, HR #30 → ADMIN/HR,
Cybersecurity #31 → OPS + FINANCE with KNOWLEDGE, Planning #32 → CALENDAR
with MARKETING, Secretary #33 → ADMIN with CALENDAR. **Golden rule:** a working 00–09 workflow is never
rebuilt or modified. Workflow 09 stays exactly as-is — workflow 13 is a
separate file next to it, not a replacement (see §6 for the subscription
condition).

### 4. Agent and role roster — 33 named roles (original 1–25 + appointed 26–33)

Same roster as the Arabic tables: MARKETING — Content Planner (11) ✅,
Post Writer (04) ✅, Video Cutter (15) ✅, Ad Angle Finder (16) ✅;
SALES — DM Replier (08) ✅, Call Booker (17) ✅, Proposal Writer (18) ✅;
OPS + FINANCE — Daily Reporter (03) ✅, Invoice Reminder (19) ✅,
Spend Watcher (21) ✅; ADMIN — Onboarding Sender (06) ✅, Contract
Drafter (20) ✅; CALENDAR — Calendar Keeper + Focus Blocker (22) 📋;
INBOX — Email Sorter (12) ✅, Reply Drafter (12 + 05) ✅, Dr Mona Page
Assistant (13) ✅, Social Inbox Router (14) ✅; LEAD — Lead Capturer (01 + 02) ✅, Lead Scorer (10) ✅,
Lead Router (10) ✅; KNOWLEDGE — Knowledge Keeper (23) 📋, Support
Answerer (24) 📋, Error Watchdog (00) ✅, Founder Approver 👤 (human —
the approval queue itself).

Appointed roles (2026-12-20; full job descriptions and KPIs in
[`TEAM-ROLES.md`](TEAM-ROLES.md)). Status means **ACTIVE** working now,
**READY** built/verified but waiting for live activation, or **PLANNED**
specification only.

| # | Role | Department | Responsibilities | Tools / workflows / skills | Human gate and guardrails | Status |
|---|---|---|---|---|---|---|
| 26 | **Receptionist** | INBOX (+ LEAD) | Receive comments/messages/email, collect contact details, route and escalate | 12 + 13 + 14, approved templates, Sheets, team email | Medical/urgent to human; no medical advice, prices, or public patient names | **READY** — dry-run verified; live waits for hosting/token |
| 27 | **Agency Representative** | SALES (+ LEAD) | Qualify leads, follow up, move interest to call/proposal | 01 + 02 + 08 + 10, `agency-ads`, `agency-copywriting` | Human calls, sends proposal, approves price | **READY** — scoring/routing verified; live capture pending |
| 28 | **Manager** | OPS + FINANCE | Reports, priorities, approval queue, numbers/blockers | 00 + 03 + 07 + 10, ROADMAP, Sheets, CI | First-line review; Founder #25 final for publish/send/spend | **READY** — assets built; live data links pending |
| 29 | **Editor** | MARKETING | Edit copy/design/video, check claims, enforce 85/100 quality gate | `agency-copywriting`, `agency-ad-creative`, `agency-impeccable`, `agency-ui-ux-pro-max`, 04 | No publishing without human approval; enforces patient-name/price/real-photo rules | **ACTIVE** — skills installed |
| 30 | **Human Resources** | ADMIN / HR | Role cards, onboarding, training, permission matrix | HR onboarding pack and role templates (`docs/HR-ONBOARDING-PACK.md`) | Founder approves hiring/pay/sensitive permissions; no patient data at all | **READY** — pack built 2026-12-21 |
| 31 | **Cybersecurity Officer** | OPS + FINANCE (+ KNOWLEDGE) | Secret/permission checks, version pins, monthly audit, change safety | CI secrets check, 00, pinned compose, backup/rollback docs | No live-site touch without approval, named change list, confirmed backup/rollback | **ACTIVE — partial**; monthly audit planned |
| 32 | **Planning Officer** | CALENDAR (+ MARKETING) | Content/campaign/build plans, clash detection, plan-vs-actual | 11, ROADMAP, `agency-social`, `agency-ads`, `agency-competitors` | Owner approves priorities/budget/launch | **ACTIVE — partial**; workflow 11 automation READY, waits for hosting |
| 33 | **Secretary** | ADMIN (+ CALENDAR) | Appointments, reminders, minutes, action lists, internal follow-up | Secretary workflow 25 (drafts + overdue follow-up) + email/Sheets | No external send, appointment confirmation, or another person's calendar change without approval | **READY** — built 2026-12-20, live waits for merge + hosting |

```text
Founder Approver #25 (human — final publish / send / spend / live-change decision)
└── Manager #28 (reports + priorities + first-line approval queue)
    ├── MARKETING: Content Planner #1, Post Writer #2, Video Cutter #3,
    │              Ad Angle Finder #4, Editor #29, Planning #32 (dotted line)
    ├── SALES: DM Replier #5, Call Booker #6, Proposal Writer #7, Representative #27
    ├── OPS + FINANCE: Daily Reporter #8, Invoice Reminder #9,
    │                  Spend Watcher #10, Cybersecurity #31
    ├── ADMIN: Onboarding Sender #11, Contract Drafter #12, HR #30, Secretary #33
    ├── CALENDAR: Calendar Keeper #13, Focus Blocker #14, Planning #32,
    │             Secretary #33 (dotted line)
    ├── INBOX: Email Sorter #15, Reply Drafter #16, Dr Mona Assistant #17,
    │          Social Inbox Router #18, Receptionist #26
    ├── LEAD: Lead Capturer #19, Lead Scorer #20, Lead Router #21
    └── KNOWLEDGE: Knowledge Keeper #22, Support Answerer #23, Error Watchdog #24,
                   Cybersecurity #31 (dotted line: controls/documentation)
```

The Manager coordinates and prepares decisions; the Founder gate remains.
Dotted-line roles appear in two departments for coordination only, with one
accountable owner in the roster table.

### 5. Phase 1 — built (workflows 10–13)

Same as the Arabic table: 10 lead scoring/routing (LEAD), 11 weekly content
calendar planner (MARKETING), 12 inbox triage (INBOX), 13 Dr Mona comment
reply + conversational lead capture (INBOX + LEAD). Required Sheet tabs:
`Lead Scores` (agency leads sheet), `Content Plan` (content sheet),
`Inbox Triage` (new `GOOGLE_SHEET_INBOX_ID` sheet), `Conversations` +
`Leads` (Dr Mona sheet), **plus `Social Inbox`** (workflow 14 — header row + seed row).

**Phase 2 started with 14** (see §14): the Social Inbox Router
(Instagram + YouTube → moderator/sales team) — built on branch
`feature/agency-os-phase2-2026-12-10`, static validation only.

### 6. Workflow 13 in detail — Dr Mona's page assistant

**One webhook path.** Meta allows ONE callback URL per app, so comments and
messages both arrive at `/webhook/dr-mona-page-events` (POST events + GET
verification) and the workflow routes internally (feed change = comment,
messaging = message). Workflow 09 is untouched; 09 and 13 cannot share one
Meta app subscription — each needs its own app subscription (or only one of
them is activated on the current app).

**Comments.** Skip the Page's own comments (`from.id == DRMONA_META_PAGE_ID`,
logged `SKIPPED_PAGE_OWN`). Public reply is a FIXED template only (never
free AI text in public, never patient names, no medical content, no prices).
Private reply via `POST /{comment-id}/private_replies` — the DM that says
contact was made ("تم التواصل") and starts the lead-capture conversation
(asks for the name). Medical comments (keyword check EN + AR) → fixed
handover texts + `NEEDS_HUMAN` + frozen `handover` state.

**Messenger — conversational state machine.** State lives in the `Leads`
tab: every message appends a row; current state = the LAST row for that
sender. Steps: `new` → `awaiting_name` → `awaiting_phone` →
`awaiting_email` → `confirmed` (team email with the full lead) → `done`;
`handover` freezes the state (fixed "clinic team will reply personally"
only). One question at a time, sender's language, max 60 words. **Never**
ask for medical details; volunteered health info is logged as-is and
handed over. No medical advice/diagnosis/treatment promises, no prices,
no payment details. **Booking (corrected 2026-12-10):** WhatsApp is the
primary online booking route — Dr Mona herself talks with the patient
there. Email is the alternative. No website booking form — never invent a
link/date/availability, and never tell a patient online booking doesn't
exist. **Working hours (routing rule only):** Europe/Dublin, Monday–
Saturday 09:00–17:00; outside hours the assistant says the clinic will
contact them during working hours and still collects + logs details. Note:
the website footer still conflicts on Saturday hours and the user ordered
hours left untouched — this rule routes inside the assistant only.

**Known limits (honest, untested live).** The `Leads` tab needs a header
row AND at least one seed data row, or the Sheets Read returns no items
and the state lookup never runs for the very first lead. No dedupe of
duplicate webhook deliveries (Phase 2). Name/phone/email capture is
positional (the message is the answer to the pending question), not
format-validated — the team reviews the sheet before calling. True
multi-turn memory depends on the Sheets state lookup — validated statically
only.

**Team email — sent directly (not a draft).** Per the user's explicit
instruction, workflow 13's emails are Gmail SEND. Recipients are **BOTH**
(user's decision 2026-12-10 ~10:56, "الاثنين لو امكن"):
**internationalgroupads@gmail.com** (agency) **and**
**drmubarak@paintreatment.ie** (Dr Mona) — via the `TEAM_NOTIFY_EMAILS`
env var (comma-separated); no address is hardcoded in the workflow JSON.
Sent on: every comment, every message needing a human, and every completed
lead (`confirmed`) with collected details + conversation summary. Internal
email may name the commenter; public replies never name patients.

### 7. Tenant separation — unchanged

Agency (`international_agency`, Africa/Cairo): workflows 01–08, 10–12.
Dr Mona (`dr_mona_mubarak`, Europe/Dublin): workflows 09 and 13 **only** —
`DRMONA_*` credentials only, never the agency Sheet, Meta token or Google
credential. See `config/tenants.json` and `docs/WORKFLOW_ARCHITECTURE.md` §3.

### 8. New environment variables (Phase 1)

`GOOGLE_SHEET_INBOX_ID` (12), `DRMONA_META_PAGE_ID` (13),
`TEAM_NOTIFY_EMAILS` (13 — `internationalgroupads@gmail.com,drmubarak@paintreatment.ie`),
plus the existing `GOOGLE_SHEET_LEADS_ID`, `GOOGLE_SHEET_CONTENT_ID`,
`DRMONA_GOOGLE_SHEET_ID`, `TEAM_ALERT_EMAIL`, `OPENAI_MODEL`. All are
documented in `.env.example` (Agency OS section) — the validator rejects
any `$env.*` not declared there.

Phase 2 (workflow 14): `MODERATOR_TEAM_EMAIL` (agency only —
`internationalgroupads@gmail.com`), `DRMONA_INSTAGRAM_BUSINESS_ID`
(PENDING_DISCOVERY), `YOUTUBE_API_KEY` (pending), `YOUTUBE_CHANNEL_ID`
(PROVISIONAL — see §14).

### 9. Phase 2 — next (14 built, rest planned)

14 Social Inbox Router ✅ **BUILT** (INBOX + LEAD — Instagram + YouTube →
moderator/sales team, see §14), 15 video cutter brief (MARKETING),
16 ad-angle research (MARKETING) ✅ built 2026-12-24, 17 call booker (SALES) ✅ built 2026-12-25 (draft proposals only),
18 proposal writer (SALES) ✅ built 2026-12-26 (draft proposals only, owner prices verbatim or placeholder),
19 invoice reminder (OPS + FINANCE) ✅ built 2026-12-27 (draft reminders only, owner amounts verbatim or placeholder),
20 contract drafter (ADMIN) ✅ built 2026-12-28 (draft contracts only, human template copied exactly, owner fees verbatim or placeholder, lawyer/owner reviews before signing), 21 spend watcher (OPS + FINANCE) ✅ built 2026-12-29 (draft owner alerts only, owner figures verbatim or placeholder, no spend or subscription change),
22 calendar keeper (CALENDAR), 23 knowledge-base sync (KNOWLEDGE),
24 support ticket answerer (KNOWLEDGE).

### 10. Phase 3 — later ideas

Ads performance optimiser (Insights + human-approved suggestions),
review requester (after a visit — clinic approval), Google Business
review monitor (read-only — **never edit GBP**, per the user's order),
clinic calendar sync (requests only, never confirmed appointments —
like migration 001).

### 11. Technical rules — PR #4 lessons (applied in 10–13)

Sheets `sheetId` (not `documentId`) • every webhook has a `webhookId` •
IF conditions in v1 format with `equal` (never `equals`) • Respond headers
as `entries` • HTTP nodes typeVersion 4.5 • OpenAI with `modelId` +
`{{$env.OPENAI_MODEL}}` and `openAiApi` credential type • webhook payload
read from `$json.body` • boolean IF conditions include `"value2": true` •
formTrigger typeVersion 2 with path + webhookId • Google Sheets credential
type `googleApi` • all credentials `id: null` in repo files (linked in the
n8n UI) • zero `example.com` • zero real secrets • never invent prices,
availability or results.

### 12. What was NOT tested (honest)

None of workflows 10–13 was imported or executed on n8n (local or cloud)
this round — static validation only. Workflow 14 was not imported or
executed either — untested: the Instagram webhook, both 30-minute polls,
dedupe, the suggested-reply draft, and the moderator-team email. Untested: webhook header auth (10),
the Monday schedule (11), the Gmail trigger (12), Meta verification (13),
`private_replies`, the Sheets state machine, Dublin working hours, and
Gmail sends to both addresses. Before activating any workflow: import one
file at a time on a test instance (batch import fails on the shared tag,
as proven in PR #4), use the pinned test data in `TESTING.md`, and record
PASS with date + witness in the test log.

### 13. Decisions needed from the user

1. **Phase 2 started with 14** (user request 2026-12-10: route Dr Mona's
   Facebook + Instagram + YouTube comments/messages to the moderator/sales
   team). **What comes after 14?** (Suggestion: SALES — 17/18 — leads from
   10 need closing; or MARKETING — 15/16.)
2. Meta subscription for 13: a second Meta app for Dr Mona's Page, or
   activate 13 instead of 09 on the current app? (Needs the Page Access
   Token + webhook subscription — the same items still pending for 09.)
3. Create the Sheet tabs (§5) + the seed row in Dr Mona's `Leads` tab.
4. Confirm: team email in 13 stays on BOTH addresses? (Current decision:
   yes — "الاثنين لو امكن", 2026-12-10.)
5. **Workflow 14 — open items:** discover `DRMONA_INSTAGRAM_BUSINESS_ID`
   (Meta Business Suite); create `YOUTUBE_API_KEY`; confirm
   `YOUTUBE_CHANNEL_ID` (PROVISIONAL); decide the Meta subscription for the
   Instagram webhook (second app vs adding the instagram object to 13's
   app). **Workflow 14's team email is SETTLED: agency only**
   (`MODERATOR_TEAM_EMAIL` = internationalgroupads@gmail.com — user decision
   "لا الوكالة", 2026-12-10); Dr Mona's email stays on 13 only.

### 14. Workflow 14 in detail — Social Inbox Router (Instagram + YouTube → moderator team)

**User request (2026-12-10 ~12:36):** send Dr Mona's comments and messages
from Facebook, Instagram and YouTube to the moderator/sales team **so THEY
reply**. The system routes + drafts a suggested reply — **it never replies
automatically on Instagram or YouTube**. Facebook is already covered by 13
(comments + Messenger with a conversational assistant) — 14 adds Instagram
and YouTube, **plus a manual fallback webhook** through which the team can
forward any item 13 missed (including Facebook).

**Three triggers.** (1) Instagram webhook POST
`/webhook/dr-mona-instagram-events` (+ GET verification) — Meta Graph API
`instagram` object (comments + DMs). (2) Two 30-minute scheduled polls:
Graph API media+comments (IG) and YouTube Data API v3 `commentThreads`
(there is no webhook for YouTube comments) — with dedupe by `item_id`
against the Social Inbox tab. (3) Manual fallback webhook POST
`/webhook/dr-mona-social-fallback` (header auth `X-Webhook-Secret`) — the
team forwards a missed item as JSON `{platform, author, text, link}`.

**Honest setup note:** Meta allows ONE callback URL per app — the Instagram
webhook needs a **second Meta app** (13 uses a different path), or the
instagram object added to 13's app with routing changes (a setup decision,
not a code change — 13 was not touched here). The scheduled polls work even
without a webhook subscription.

**Shared pipeline (every item).** Extract/normalize → dedupe (polled items
only) → medical triage (EN + AR keywords, same list as 13) → OpenAI drafts
a **SUGGESTED reply for the team** (draft only) → append to the `Social
Inbox` tab (Dr Mona sheet) → **Gmail SEND to the team** with platform,
author, text, link and the suggested draft.

**Team email in 14 — agency only (a separate decision from 13):**
`MODERATOR_TEAM_EMAIL` = `internationalgroupads@gmail.com` — user decision
2026-12-10 ~12:39 ("لا الوكالة"). Dr Mona's email
(drmubarak@paintreatment.ie) **never receives a notification from 14**; it
stays on 13's notifications only (the earlier "both" decision). Never
confuse the two recipient lists.

**Hard guardrails (as in 13, plus):** YouTube is read-only — never post or
delete comments automatically. Instagram replies are team-only — the
assistant drafts, the team sends. No medical advice, no diagnosis, no
prices, no patient names in any draft; medical → `NEEDS_HUMAN`. Booking
guidance (only if asked): WhatsApp +353 85 179 6263 is the primary online
booking route (Dr Mona herself talks with the patient there); email is the
alternative. Dublin working hours (Mon–Sat 09:00–17:00) are context in the
email only — not a blocker and not an hours edit.

**Open items (honest — not live-tested).** `DRMONA_INSTAGRAM_BUSINESS_ID`
**unknown** — discover in Meta Business Suite (the account linked to the
Facebook Page); never invent an ID. `YOUTUBE_API_KEY` pending — create in
Google Cloud Console. `YOUTUBE_CHANNEL_ID` **PROVISIONAL/UNVERIFIED** — the
handle `@MonaMubarakDublin` is confirmed in the docs, but the channel ID
itself is documented nowhere in the repo; the candidate from memory,
`UCBgByFx8BKUl0eQ-ZfRUgsg`, **must be confirmed in YouTube Studio before
use** and must not be relied on. The `Social Inbox` tab needs a header row
+ **one seed data row** (otherwise the empty-sheet read returns no items
and the dedupe nodes never run — same limitation as 13). Untested: the
Instagram webhook, both polls, dedupe, the draft, and the moderator-team
email (static validation only).

---

## ملحق 2026-12-20 — طبقة أدوات الذكاء (AI Tools Layer)

> التفاصيل الكاملة والقواعد الملزمة: [`AGENCY-AI-TOOLS.md`](AGENCY-AI-TOOLS.md).
> طبقة الأدوات نفسها لم تضف وكلاء؛ ثم عُيّنت 8 أدوار لاحقًا في 2026-12-20 فأصبحت القائمة **33 دورًا** (انظر §4 و[`TEAM-ROLES.md`](TEAM-ROLES.md)).

| القسم | الأداة | الحالة |
|---|---|---|
| MARKETING | marketingskills (67K★، MIT) — مهارات منتقاة: إعلانات/SEO/منافسون/CRO | مثبّتة كمهارات وكالة |
| MARKETING (جودة تصميم) | impeccable (128K★، Apache-2.0) + ui-ux-pro-max (165K★، MIT) | مثبّتة كمهارات وكالة |
| OPS+FINANCE / التشغيل | n8n-mcp (~23K★، MIT) — بناء وتصحيح Workflows مباشرة | مخطط — بعد استضافة n8n الحية فقط، بمفتاح محلي محدود |
| KNOWLEDGE / INBOX / LEAD | ذاكرة المساعد + بحثه الاجتماعي/المتصفح الحالي | يعمل — لا حاجة لأدوات ذاكرة/كشط خارجية |
| MARKETING (قصّاص الفيديو #3) | OpenShorts (10,743★، MIT) — مهارة `agency-openshorts` | مهارة تعليمية مثبّتة 2026-12-21 بالطريقة الآمنة؛ التشغيل ينتظر استضافة/مفتاح أو خطة معتمدة من $12/شهر |
| MARKETING / OPS | Cropus AutoPILOT ($29/شهر Starter) + GPT-6.3 Astra (API $8/$40) + Postiz/Umami/MoneyPrinterTurbo | مراقبة/قرار مالك — بحث 2026-12-21 في `AGENCY-AI-TOOLS.md` §5؛ لا حسابات ولا دفع بلا موافقة |

مرفوض صراحة: Agent-Reach (كشط بجلستك المسجلة — خطر تقييد حسابات)، OpenClaw
(تكرار للمساعد بمخاطر أمان)، MemPalace (تكرار للذاكرة). النجوم العالية ليست
معيار قبول؛ الأمان والفائدة الفعلية هما المعيار.

**Addendum 2026-12-20 — AI tools layer.** Full detail and binding rules:
[`AGENCY-AI-TOOLS.md`](AGENCY-AI-TOOLS.md). The tools layer itself added no
agents; eight roles were appointed later on 2026-12-20, making the roster **33 roles** (see §4 and [`TEAM-ROLES.md`](TEAM-ROLES.md)).
MARKETING ← marketingskills (cherry-picked); design quality ← impeccable +
ui-ux-pro-max; OPS ← n8n-mcp once n8n is hosted (local, scoped key only);
KNOWLEDGE/INBOX/LEAD keep using the assistant's own memory and search.
Explicitly rejected: Agent-Reach (logged-in scraping/ToS risk), OpenClaw
(duplicates the assistant, security risks), MemPalace (duplicates memory).
