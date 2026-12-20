# المرحلة 3 — Data & Logic (البيانات والمنطق) — الخطوات 21–30

**الهدف (GOAL): Control, Transform & Route Data**

## التعبيرات (Expressions) — أهم مهارة في n8n

تُكتب داخل `{{ }}` وتقرأ بيانات العقد السابقة:

| التعبير | ماذا يفعل |
|---|---|
| `{{ $json.name }}` | حقل `name` من البيانات الحالية |
| `{{ $json.email }}` | حقل `email` من البيانات الحالية |
| `{{ $now }}` | التاريخ والوقت الحالي |
| `{{ $now.toISO() }}` | الوقت بصيغة ISO (يُستخدم في كل Workflows هنا) |
| `{{ $now.minus({days: 1}).toFormat('yyyy-MM-dd') }}` | تاريخ الأمس (Workflow 03) |
| `{{ $env.GOOGLE_SHEET_LEADS_ID }}` | قيمة من متغيرات البيئة (env) |
| `{{ $('Edit Fields — Normalize Lead').item.json.email }}` | حقل من عقدة سابقة بالاسم |

## Useful Expressions (من الخريطة)

- `{{ $json }}` — كل البيانات الحالية.
- `{{ $json['field name'] }}` — الوصول لحقل معين (عندما يكون الاسم فيه مسافات).
- `{{ $now }}` — التاريخ والوقت الحالي.

## إنشاء معرّف فريد (Create a unique ID)

- استخدم **Code node**: `crypto.randomUUID()`.
- أو في عقدة **Crypto**: Generate UUID.
- ملاحظة: لا تتوفر هذه الدالة في Code nodes قبل الإصدار 2.0.x — استخدم Environment Variables عند الحاجة، مثال: `{{ $env.MY_VAR }}`.

## عقد تحويل البيانات

| العقدة | الاستخدام |
|---|---|
| **Split Out** | فصل قائمة (مثل `field_data` من Meta) إلى عناصر |
| **Aggregate** | دمج عناصر في عنصر واحد (مثل تجميع ليدز اليوم في تقرير واحد) |
| **Sort** | ترتيب حسب التاريخ/القيمة |
| **Limit** | الاحتفاظ بأول N عناصر فقط |
| **Remove Duplicates** | منع تكرار الليد نفسه مرتين |
| **Date & Time** | تحويل صيغ التواريخ |
| **Summarize** | إحصاءات (عدد الليدز، المجموع…) |
| **Filter** | استبعاد عناصر لا تطابق شرطًا |
| **Code** | JavaScript مخصص عند الحاجة |

## قاعدة ذهبية

نظّف البيانات مبكرًا بعقدة **Edit Fields** واحدة — كل العقد بعدها تصبح أبسط وأقل أخطاءً.

---
**International Advertising Agency — International Digital** • Facebook: https://www.facebook.com/InternationalAdsagency • Phone: +201010528200 • Email: internationalgroupads@gmail.com
