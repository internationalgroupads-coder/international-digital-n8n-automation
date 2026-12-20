# قاعدة المعرفة VIP — نموذج تغذية تدريجي

استخدم هذا الملف كبداية، ثم أضف البيانات الجديدة تدريجيًا. لا تضع كلمات مرور أو Page Access Tokens أو بيانات مرضى هنا.

## قواعد عامة
- لكل معلومة حالة: `VERIFIED` أو `PROVISIONAL` أو `MISSING` أو `EXPIRED`.
- أضف مصدر المعلومة وتاريخ آخر مراجعة واسم الشخص الذي اعتمدها.
- لا تستخدم معلومة `PROVISIONAL` أو `MISSING` في منشور حي أو رد آلي أو إعلان محلي.

---

# A) الوكالة الدولية — international_agency

| الحقل | القيمة الحالية | الحالة |
|---|---|---|
| الاسم التجاري النهائي | International Digital Agency / International Group Ads | يحتاج تأكيد |
| الموقع الرسمي | — | مفقود |
| الهاتف | +20 101 052 8200 | مبدئي — أكد قبل النشر |
| البريد | internationalgroupads@gmail.com | مبدئي — أكد قبل النشر |
| الخدمات | — | مفقود |
| الدول المستهدفة | — | مفقود |
| العملاء المستهدفون | — | مفقود |
| Facebook Page ID | — | مفقود |
| Instagram Business ID | — | مفقود |
| YouTube Channel ID | — | مفقود |
| Meta App ID | — | يوضع في Secret Manager فقط |
| مالك الموافقة على النشر | — | مفقود |
| ساعات العمل / SLA | — | مفقود |
| الأسعار والعروض | — | مفقود |

## نبرة الوكالة
أضف: رسمي / مبتكر / فاخر / مباشر، الكلمات التي يجب استخدامها أو تجنبها، والهوية البصرية والشعار المعتمد.

---

# B) الدكتورة منى مبارك — dr_mona_mubarak

| الحقل | القيمة الحالية | الحالة |
|---|---|---|
| الاسم | Dr. Mona Mubarak | مبدئي — اعتماد نهائي |
| المسمى | Chronic Pain Consultant | ظاهر بالموقع |
| الموقع | https://drmonamubarak.com/ | ظاهر بالموقع |
| الهاتف الرئيسي | +353 85 179 6263 | ظاهر بالموقع؛ يحتاج تأكيد جهة الحجز |
| البريد | drmubarak@paintreatment.ie | ظاهر بصفحة التواصل؛ يحتاج تأكيد |
| بريد Galway | mona.mubarak@galwayclinic.com | ظاهر بصفحة العيادات؛ يحتاج تأكيد |
| Instagram | @dr.monamubarak | يحتاج تأكيد الحساب الرسمي |
| YouTube | @MonaMubarakDublin | يحتاج تأكيد ملكية القناة |
| Galway Clinic | Suite 8, Doughiska, Co. Galway, H91 HHT0 | يحتاج تأكيد تفاصيل الوصول والاستقبال |
| Affidea Tallaght | Unit D1, Tallaght Cross East, Tallaght, Dublin, D24 P2TY | الهاتف المنشور مختلف؛ يحتاج تأكيد |
| DF Medical Center, Lucan | Ardfield House, Lucan Village, Dublin, K78 V8W6 (homepage) | الصفحة الرئيسية تسرده؛ حالة التشغيل الحالية تحتاج تأكيد |
| Sligo | لا يوجد عنوان مؤكد | مفقود — لا تنشئ listing |

## الخدمات التي تظهر على الموقع / المواد المقدمة
- Musculoskeletal pain
- Pelvic pain
- Post-surgery pain
- Post-shingles pain
- Burns clinic pain
- Headaches and post-stroke pain syndrome
- PRP information and selected musculoskeletal topics
- PRP hair-loss content: تحقق من استمرار الخدمة قبل الإعلان عنها.

## تفاصيل طبية تحتاج اعتمادًا من الدكتورة
- المؤهلات والتسجيل المهني والعضويات التي يسمح بنشرها.
- أسماء العلاجات المتاحة حاليًا في كل عيادة.
- معايير أهلية PRP والقيود والمخاطر والصياغة المعتمدة.
- الأسئلة الشائعة والإجابات الطبية المعتمدة.
- تعليمات الحالات العاجلة والتصعيد البشري.
- سياسة الخصوصية والاحتفاظ بالبيانات.

## تشغيل العيادات
- جدول كل عيادة: —
- رابط الحجز لكل عيادة: —
- رقم الاتصال الذي يرد عليه فريق الحجز: —
- الشخص المسؤول عن صفوف `NEEDS_HUMAN`: —
- مهلة الرد المعتمدة: —
- وقت التغطية وخارج الدوام: —

---

# C) إعداد VIP

| الحقل | القيمة |
|---|---|
| اسم مسؤول VIP | — |
| البريد المعتمد للتقارير | — |
| وسيلة التنبيه | — |
| أنواع التقارير | يومي / أسبوعي / شهري |
| مستوى الوصول | قراءة / مسودات / تنفيذ بعد الموافقة |
| من يعتمد النشر | — |
| من يعتمد الردود الطبية | الدكتورة أو مفوض طبي محدد |
| من يستلم NEEDS_HUMAN | — |

## أسرار لا تُكتب في هذا الملف
- Meta App Secret
- Page Access Token
- Webhook Verify Token
- WordPress Application Password
- YouTube OAuth Refresh Token
- مفاتيح API أو مفاتيح التشفير

توضع هذه القيم في n8n Credentials أو Secret Manager فقط، وتُمنح بأقل صلاحية لازمة.
