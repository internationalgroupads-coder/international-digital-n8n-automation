# المرحلة 5 — Workflows (بناء Workflows حقيقية) — الخطوات 41–50

**الهدف (GOAL): Build Real, Useful Workflows**

## خطوات التخطيط (Plan a Workflow)

1. **ما الذي يبدأ العمل؟** (Trigger: Webhook / Schedule / Email / Form)
2. **ما البيانات الداخلة؟** (الحقول المطلوبة)
3. **ما التحويل المطلوب؟** (تنظيف، شرط، تقسيم)
4. **ما النتيجة؟** (إيميل، صف في Sheets، تنبيه، محتوى)
5. **ماذا لو فشل؟** (Error Trigger + تنبيه)

## قواعد البناء

- **Multi-Step:** قسّم العمل الكبير إلى عقد صغيرة واضحة — عقدة واحدة = مهمة واحدة.
- **Branching:** استخدم IF / Switch للتفرع بدل تكرار Workflow كامل.
- **Reusable Sub-Workflows:** المنطق المكرر (مثل "احفظ الليد + أرسل تنبيه") يصبح Sub-Workflow يُستدعى بعقدة **Execute Workflow**.
- **Schedule:** التقارير الدورية بـ Schedule Trigger (Workflow 03: يوميًا 09:00).
- **Pass Data Between Nodes:** استخدم `{{ $json... }}` و `{{ $('Node Name').item.json... }}` للرجوع لعقدة سابقة.
- **Handle Large Data:** عالج على دفعات بـ Split in Batches، ولا تحمل آلاف الصفوف في عقدة واحدة.
- **Templates:** ابدأ من Workflow جاهز في هذا الريبو وعدّله بدل البناء من الصفر.

## Test & Debug

- شغّل **Execute Workflow** وشاهد البيانات الداخلة/الخارجة من كل عقدة.
- استخدم **Pin Data** لتثبيت بيانات اختبار وإعادة التشغيل بدون انتظار Trigger حقيقي.
- راجع **Executions** بعد أول تشغيل حقيقي — الأخطاء تظهر هناك أولًا.

---
**International Advertising Agency — International Digital** • Facebook: https://www.facebook.com/InternationalAdsagency • Phone: +201010528200 • Email: internationalgroupads@gmail.com
