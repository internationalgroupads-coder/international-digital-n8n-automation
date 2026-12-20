# أدوات الوكالة — Agency Tools

> كل أدوات International Advertising Agency في مكان واحد: بتعمل إيه، وبتتوصل بـ n8n إزاي، وأنهي Workflow بيستخدمها.
> مفيش مفاتيح حقيقية هنا — كل الـ Credentials أسماء متغيّرات بيئة (`$ENV_NAME`) تُملأ في `.env` أو في واجهة n8n.

## جدول سريع

| # | الأداة | دورها في الوكالة | اتصالها بـ n8n | Workflow |
|---|---|---|---|---|
| 1 | Google Ads | إعلانات بحث ويوتيوب | HTTP / API — قراءة الحملات والتقارير | 03، 07 |
| 2 | Meta Ads Manager / Marketing API | إعلانات فيسبوك وإنستجرام | Graph API + Webhook — ليدز وحملات وإنسايتس | 02، 03، 07 |
| 3 | TikTok Ads | إعلانات تيك توك | HTTP / API — حملات وتقارير | 03، 07 |
| 4 | Snapchat Ads | إعلانات سناب شات | HTTP / API — حملات وتقارير | 03، 07 |
| 5 | Google Analytics | قياس زيارات الموقع وسلوك الزوار | HTTP / API — تقارير الزيارات | 03، 07 |
| 6 | Google Search Console | أداء الموقع في بحث جوجل | HTTP / API — كلمات وزيارات | 03، 07 |
| 7 | Yoast SEO | تحسين SEO لموقع ووردبريس | يدوي في ووردبريس — n8n يقرأ المقالات عبر REST | — (محتوى) |
| 8 | WordPress | موقع الوكالة ومواقع العملاء | REST API / Webhook — فورم الليدز | 01 |
| 9 | Google Sheets | قاعدة بيانات الليدز والتقارير | Google Sheets node — قراءة وكتابة | 01، 02، 03، 04، 05، 06، 07 |
| 10 | Gmail | إيميلات الفريق والردود والتقارير | Gmail node — إرسال واستقبال | 01، 02، 03، 04، 05، 06، 07 |
| 11 | WhatsApp Business | تنبيهات فورية للفريق | HTTP — WhatsApp Business Cloud API | 02 |
| 12 | n8n | محرك الأتمتة كله | — (هو المنصة نفسها) | كل الـ Workflows |
| 13 | OpenAI | كتابة ردود وملخصات ومحتوى | OpenAI node — الموديل من `$OPENAI_MODEL` | 01، 04، 05، 07 |
| 14 | Canva | تصميم بوستات وإعلانات | يدوي — n8n يجهّز النص، والإنسان يصمّم | 04 |
| 15 | Meta Business Suite | إدارة صفحات فيسبوك وإنستجرام والرسائل | Graph API — صفحات وليدز | 02، 04 |
| 16 | Facebook / Instagram | قنوات النشر والإعلانات | Graph API + Lead Ads Webhook | 02، 04 |

---

## 1. Google Ads

**بيعمل إيه للوكالة:** إعلانات بحث (Google Search) ويوتيوب و Display لعملاء الوكالة في مصر والخليج وأوروبا.
**اتصاله بـ n8n:** عقدة HTTP تنادي Google Ads API (أو تقرأ تقرير CSV/شيت). الـ Credentials: OAuth2 في واجهة n8n.
**الـ ENV:** `GOOGLE_ADS_CUSTOMER_ID` (أضِفه في `.env` لما تربط الحساب).
**الـ Workflow:** 03 (التقرير اليومي) و 07 (ملخص التسويق) — مكان مخصص للبيانات، استبدل الـ Placeholder بنداء API حقيقي.

## 2. Meta Ads Manager / Marketing API

**بيعمل إيه للوكالة:** إنشاء وإدارة حملات فيسبوك وإنستجرام، وقراءة الإنفاق والنتائج.
**اتصاله بـ n8n:** Graph API عبر HTTP (`https://graph.facebook.com/v21.0`) + Webhook لليدز. الـ Credentials: `META_PAGE_ACCESS_TOKEN`، و Verify Token `META_WEBHOOK_VERIFY_TOKEN`.
**الـ Workflow:** 02 (ليدز الإعلانات) و 03 و 07 (الإنسايتس).
**اتعلّم أكتر:** [`Meta_API_Tutorial.ipynb`](../Meta_API_Tutorial.ipynb) — شرح عملي كامل (توكن، حسابات إعلانية، حملات، إنسايتس، Lead Ads، جدول الأخطاء).

## 3. TikTok Ads

**بيعمل إيه للوكالة:** إعلانات فيديو قصيرة لجمهور تيك توك.
**اتصاله بـ n8n:** عقدة HTTP تنادي TikTok Marketing API لقراءة الحملات والإنفاق. الـ Credentials: OAuth2 / Access Token في واجهة n8n.
**الـ ENV:** `TIKTOK_ACCESS_TOKEN`، `TIKTOK_ADVERTISER_ID` (أضِفهما في `.env` لما تربط الحساب).
**الـ Workflow:** 03 و 07 — نفس مكان التقرير، أضِف نداء TikTok جنب Meta و Google.

## 4. Snapchat Ads

**بيعمل إيه للوكالة:** إعلانات سناب شات، خصوصًا لجمهور الخليج.
**اتصاله بـ n8n:** عقدة HTTP تنادي Snapchat Marketing API. الـ Credentials: OAuth2 في واجهة n8n.
**الـ ENV:** `SNAPCHAT_ACCESS_TOKEN`، `SNAPCHAT_AD_ACCOUNT_ID` (أضِفهما في `.env` لما تربط الحساب).
**الـ Workflow:** 03 و 07 — أضِف نداء Snapchat في التقرير اليومي.

## 5. Google Analytics

**بيعمل إيه للوكالة:** يعرف الفريق جاي منين زوار الموقع، وإيه الصفحات اللي بتجيب ليدز.
**اتصاله بـ n8n:** عقدة HTTP تنادي Google Analytics Data API (GA4). الـ Credentials: OAuth2 في واجهة n8n.
**الـ ENV:** `GA4_PROPERTY_ID` (أضِفه في `.env` لما تربط الحساب).
**الـ Workflow:** 03 و 07 — أرقام الزيارات بتتكتب في شيت Daily Reports.

## 6. Google Search Console

**بيعمل إيه للوكالة:** أداء الموقع في بحث جوجل: الكلمات اللي بتظهر، والضغطات، والأخطاء.
**اتصاله بـ n8n:** عقدة HTTP تنادي Search Console API. الـ Credentials: OAuth2 في واجهة n8n.
**الـ Workflow:** 03 و 07 — خصوصًا لتقارير SEO الشهرية.

## 7. Yoast SEO

**بيعمل إيه للوكالة:** تحسين مقالات وصفحات ووردبريس لمحركات البحث (عناوين، وصف، خريطة موقع).
**اتصاله بـ n8n:** مش مباشر — Yoast شغال جوه ووردبريس. n8n يقدر يقرأ المقالات المنشورة عبر WordPress REST API ويحطها في شيت محتوى.
**الـ Workflow:** مرتبط بـ 04 (المحتوى) — المسودة تتنشر في ووردبريس، و Yoast يراجع الـ SEO بتاعها.

## 8. WordPress

**بيعمل إيه للوكالة:** موقع الوكالة ومواقع العملاء، وفورم الليدز اللي بيبعت لـ n8n.
**اتصاله بـ n8n:** فورم الموقع يبعت POST لـ Webhook في n8n (مسار `/new-lead`). أو WordPress REST API لقراءة/إنشاء المقالات.
**الـ ENV:** `WEBHOOK_URL` (رابط n8n العام).
**الـ Workflow:** 01 — فورم ووردبريس هو مصدر الليدز.

## 9. Google Sheets

**بيعمل إيه للوكالة:** قاعدة البيانات المركزية للفريق: الليدز، والتقارير اليومية، وطابور المحتوى، والعملاء.
**اتصاله بـ n8n:** عقدة Google Sheets (قراءة / إضافة صف / تحديث). الـ Credentials: Google Sheets OAuth2 في واجهة n8n.
**الـ ENV:** `GOOGLE_SHEET_LEADS_ID`، `GOOGLE_SHEET_REPORT_ID`، `GOOGLE_SHEET_CONTENT_ID`.
**الـ Workflow:** كل الـ Workflows من 01 لـ 07 — التبويبات المطلوبة: `Leads`، `Meta Leads`، `Email Replies`، `Clients`، `Daily Reports`، `Content Queue`، `Marketing Digest`.

## 10. Gmail

**بيعمل إيه للوكالة:** إيميل الفريق: ردود الليدز، وتنبيهات، وتقارير يومية، وطلبات موافقة على المحتوى.
**اتصاله بـ n8n:** عقدة Gmail (إرسال / Trigger على إيميل جديد). الـ Credentials: Gmail OAuth2 في واجهة n8n.
**الـ ENV:** `TEAM_ALERT_EMAIL`، `AGENCY_EMAIL=internationalgroupads@gmail.com`.
**الـ Workflow:** 01، 02، 03، 04، 05، 06، 07.

## 11. WhatsApp Business

**بيعمل إيه للوكالة:** تنبيه فوري للفريق على واتساب لما ييجي ليد جديد — أسرع من الإيميل.
**اتصاله بـ n8n:** عقدة HTTP تنادي WhatsApp Business Cloud API. الـ Credentials: `WHATSAPP_API_TOKEN`، `WHATSAPP_PHONE_NUMBER_ID`.
**الـ ENV:** `WHATSAPP_TEAM_NUMBER` — رقم الفريق اللي بيستلم التنبيه.
**الـ Workflow:** 02 — أنشئ قالب `new_lead_alert` في Business Manager الأول.

## 12. n8n

**بيعمل إيه للوكالة:** هو محرك الأتمتة نفسه — بيربط كل الأدوات اللي فوق ببعض.
**اتصاله بـ n8n:** هو المنصة. بيشتغل على سيرفر الوكالة عبر `docker-compose.yml` (n8n + Postgres + Redis اختياري).
**الـ ENV:** `N8N_HOST`، `N8N_PORT`، `WEBHOOK_URL`، `GENERIC_TIMEZONE=Africa/Cairo`.
**الـ Workflow:** كل الـ Workflows. راجع [`docs/08-self-hosting.md`](08-self-hosting.md) و `self-hosting.md`.

## 13. OpenAI — أحدث موديل (من متغيّر بيئة)

**بيعمل إيه للوكالة:** كتابة ردود الليدز، ومسودات المحتوى، وملخصات التقارير اليومية.
**اتصاله بـ n8n:** عقدة OpenAI. الموديل **مش مثبّت في الكود** — بيتقرأ من `{{$env.OPENAI_MODEL}}`.
**الـ ENV:**
```
OPENAI_API_KEY=<redacted>   # مفتاحك — في .env بس
OPENAI_MODEL=              # حط أحدث موديل حسابك بيدعمه (اسأل لوحة حساب OpenAI عن أحدث موديل متاح ليك)
```
غيّر الموديل = غيّر سطر واحد في `.env`. متكتبش اسم موديل في أي Workflow.
**الـ Workflow:** 01، 04، 05، 07.
**قاعدة الفريق:** الذكاء الاصطناعي يجهّز مسودة، والإنسان يراجع وينشر. مفيش نشر تلقائي.

## 14. Canva

**بيعمل إيه للوكالة:** تصميم البوستات والإعلانات والهوية البصرية للعملاء.
**اتصاله بـ n8n:** يدوي — n8n يجهّز النص والهاشتاجات (Workflow 04)، والمصمّم يعمل التصميم في Canva وينشره.
**الـ Workflow:** 04 — النص الجاهز في Content Queue هو مدخل التصميم.

## 15. Meta Business Suite

**بيعمل إيه للوكالة:** إدارة صفحات فيسبوك وإنستجرام والرسائل والتعليقات من مكان واحد.
**اتصاله بـ n8n:** Graph API — نفس توكن Meta. ليدز الفورمات بتوصل Webhook لـ n8n.
**الـ ENV:** `META_PAGE_ACCESS_TOKEN`، `META_PAGE_ID`.
**الـ Workflow:** 02 (الليدز) و 04 (المحتوى بعد الموافقة يتنشر من هنا).

## 16. Facebook / Instagram

**بيعمل إيه للوكالة:** قنوات النشر والإعلانات الأساسية — صفحة الوكالة: https://www.facebook.com/InternationalAdsagency
**اتصاله بـ n8n:** Lead Ads Webhook (فيسبوك) + Graph API للنشر بعد الموافقة.
**الـ Workflow:** 02 (استقبال الليدز) و 04 (المحتوى يتنشر يدويًا بعد المراجعة — مفيش نشر تلقائي).

---

## Dr Mona Page Automation — أتمتة صفحة د. منى مبارك

**إيه اللي بتعمله:** Workflow 09 (`workflows/09-dr-mona-page-auto-reply.json`) بيتكلم مع عملاء صفحة د. منى مبارك على فيسبوك (https://www.facebook.com/100081085486547) ويوجّههم مباشرة لواتساب العيادة https://wa.me/353851796263 وإيميل drmubarak@paintreatment.ie.
**إزاي بتشتغل:** رسالة Messenger → فحص كلمات (سؤال طبي؟) → لو طبي: قالب تسليم ثابت لإنسان + تسجيل `NEEDS_HUMAN` في Sheets → لو عام: مسودة ذكاء اصطناعي بمعلومات العيادة العامة فقط (الخدمات، دبلن وجالواي، ساعات 9–5، الحجز واتساب/إيميل/تليفون) + روابط الحجز → تسجيل `AUTO_REPLY`.
**تقدر تعمل إيه:** ترد فورًا على الأسئلة العامة، وتوجّه للحجز، وتسجّل كل محادثة.
**مستحيل تعمل إيه:** تشخيص، علاج، جرعة، دواء، وعد بنتائج، أسعار مخترعة، أو حجز أونلاين (مفيش حجز أونلاين — الحجز عن طريق العيادة فقط).
**التفعيل يحتاج:** Page Access Token لصفحة د. منى + اشتراك Webhook في Meta App + إنسان من فريق العيادة يرد على `NEEDS_HUMAN`. دي حاجات لازم المستخدم يوفّرها — مش مخترعة هنا.

## ملاحظة عن أدوات جديدة

لو الوكالة ضافت أداة جديدة: ضيف صف ليها في الجدول فوق + قسم قصير بنفس النمط (بتعمل إيه / اتصالها بـ n8n / الـ ENV / الـ Workflow)، وحدّث `workflows/README.md` لو في Workflow بيستخدمها.

**International Advertising Agency — International Digital**
Facebook: https://www.facebook.com/InternationalAdsagency • Phone: +201010528200 • Email: internationalgroupads@gmail.com
Services: Google Ads • Meta Ads • TikTok • Snapchat • SEO • Web Design • Visual Identity • Online Strategy — Egypt • Gulf • Europe • Worldwide
