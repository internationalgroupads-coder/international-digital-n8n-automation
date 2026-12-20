# المرحلة 8 — Self-Hosting — الخطوات 71–80 📚 مسار تعلّم

**الهدف (GOAL): Run n8n on Your Own Server**

## لماذا Self-Host؟

تحكم كامل في البيانات، تكلفة ثابتة، ولا حدود على عدد الـ Executions — مناسب لوكالة تتعامل مع بيانات عملاء.

## الخطوات

1. **Set Up a VPS (Recommended):** سيرفر Ubuntu (2 vCPU / 4 GB RAM كحد أدنى).
2. **Using Docker (Recommended):** هذا المشروع جاهز — `docker-compose.yml` يشغّل n8n + Postgres.
3. **Environment Variables:** كل الإعدادات في `.env` (انسخ من `.env.example`) — وأهمها `N8N_ENCRYPTION_KEY` (احفظه، فقدانه = فقدان الـ Credentials).
4. **Reverse Proxy & Custom Domain:** Nginx + Let's Encrypt (HTTPS) — التفاصيل في `docs/self-hosting.md`.
5. **Backups & Updates:** نسخة يومية من Postgres + مجلد n8n-data؛ حدّث بـ `docker compose pull` بعد نسخة احتياطية.
6. **Security & Access Control:** لا تفتح منفذ 5678 للإنترنت؛ HTTPS فقط؛ كلمات سر قوية.
7. **Custom Domains & SSL:** دومين فرعي مثل `n8n.yourdomain.com` + شهادة مجانية من Let's Encrypt.
8. **Scaling for Higher Volume:** فعّل وضع Queue مع Redis (موجود في `docker-compose.yml` كـ profile اختياري `queue`).
9. **Self-Host Checklist:** نسخة احتياطية تعمل + استعادة مجرّبة + HTTPS + تحديث دوري + مراقبة Executions.

## البدء السريع

```bash
cp .env.example .env   # املأ القيم
docker compose up -d
# افتح http://localhost:5678 (محليًا) أو دومينك (إنتاج)
```

---
**International Advertising Agency — International Digital** • Facebook: https://www.facebook.com/InternationalAdsagency • Phone: +201010528200 • Email: internationalgroupads@gmail.com
