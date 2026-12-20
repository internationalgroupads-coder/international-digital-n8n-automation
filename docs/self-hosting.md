# Self-Hosting n8n — International Digital

> دليل عملي: VPS + Docker + HTTPS. التفاصيل التعليمية في [`08-self-hosting.md`](08-self-hosting.md).

## 1) المتطلبات

- VPS (مثال: 2 vCPU / 4 GB RAM) بنظام Ubuntu 22.04/24.04.
- دومين فرعي مثل `n8n.yourdomain.com` يشير (A record) إلى IP السيرفر.
- Docker + Docker Compose مثبّتة على السيرفر.

```bash
# على السيرفر
sudo apt update && sudo apt install -y docker.io docker-compose-plugin
sudo systemctl enable --now docker
```

## 2) التشغيل

```bash
git clone https://github.com/<USERNAME>/international-digital-n8n-automation.git
cd international-digital-n8n-automation
cp .env.example .env
nano .env   # املأ: POSTGRES_PASSWORD + N8N_ENCRYPTION_KEY (openssl rand -hex 32) + WEBHOOK_URL=https://n8n.yourdomain.com/
docker compose up -d
docker compose logs -f n8n
```

افتح `https://n8n.yourdomain.com` (بعد إعداد الـ Reverse Proxy أدناه) وأنشئ حساب المالك (Owner account) — أول حساب يُنشأ هو الأدمن.

## 3) Reverse Proxy (HTTPS) — Nginx + Let's Encrypt

```nginx
# /etc/nginx/sites-available/n8n
server {
    listen 80;
    server_name n8n.yourdomain.com;
    location / {
        proxy_pass http://127.0.0.1:5678;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
    }
}
```

```bash
sudo ln -s /etc/nginx/sites-available/n8n /etc/nginx/sites-enabled/
sudo apt install -y certbot python3-certbot-nginx
sudo certbot --nginx -d n8n.yourdomain.com
sudo nginx -t && sudo systemctl reload nginx
```

وتأكد أن `.env` فيه: `N8N_PROTOCOL=https` و `WEBHOOK_URL=https://n8n.yourdomain.com/` — وإلا ستفشل الـ Webhooks.

## 4) النسخ الاحتياطي (Backup)

أسماء الخدمات والـ Volumes الحقيقية من `docker-compose.yml`: الخدمة `postgres` (الحاوية `n8n-postgres`، الـ Volume `n8n-postgres-data`)، والخدمة `n8n` (الحاوية `n8n`، الـ Volume `n8n-data` لمجلد `/home/node/.n8n`). لاحظ أن اسم الـ Volume الفعلي في Docker يكون مسبوقًا باسم المشروع (مثال: `international-digital-n8n-automation_n8n-data`) — الأوامر أدناه تتجنب ذلك باستخدام اسم الحاوية الثابت.

```bash
# نسخة يومية من بيانات n8n + قاعدة البيانات
# 1) قاعدة البيانات — pg_dump من داخل حاوية postgres نفسها،
#    باستخدام متغيراتها هي (POSTGRES_USER / POSTGRES_DB من docker-compose.yml،
#    افتراضيًا n8n / n8n) — لا تكتب اسم المستخدم/قاعدة البيانات يدويًا.
docker compose exec postgres sh -c 'pg_dump -U "$POSTGRES_USER" -d "$POSTGRES_DB"' > backup-$(date +%F).sql

# 2) مجلد بيانات n8n (الإعدادات + الـ Workflows المحفوظة) —
#    أوقف n8n أولًا لنسخة متسقة، ثم انسخ الـ Volume عبر حاوية مؤقتة.
docker compose stop n8n
docker run --rm --volumes-from n8n -v "$PWD:/out" alpine tar czf "/out/n8n-data-$(date +%F).tar.gz" -C /home/node/.n8n .
docker compose start n8n
```

- احتفظ بنسخة خارج السيرفر (S3 / Google Drive / سيرفر آخر).
- **لا تفقد `N8N_ENCRYPTION_KEY` أبدًا** — بدونه لا يمكن فك تشفير الـ Credentials المخزنة.
- اختبر الاستعادة مرة واحدة على الأقل قبل الاعتماد عليها (انظر أدناه).

### اختبار النسخة الاحتياطية (Backup/Restore Test)

> ⚠️ **لم يُختبر بعد (NOT YET TESTED)** — الخطوات أدناه مقترحة ولم تُنفَّذ على أي سيرفر؛ نفّذها أول مرة على جهاز تجريبي، وليس على الإنتاج.

1. استعد ملف `n8n-data-YYYY-MM-DD.tar.gz` في Volume مؤقت منفصل (لا تلمس `n8n-data` الإنتاجي):
   ```bash
   docker volume create n8n-restore-test
   docker run --rm -v n8n-restore-test:/home/node/.n8n -v "$PWD:/in" alpine sh -c 'tar xzf /in/n8n-data-YYYY-MM-DD.tar.gz -C /home/node/.n8n'
   ```
2. شغّل حاوية n8n مؤقتة على هذا الـ Volume فقط (نفس إصدار الصورة المثبّت في `docker-compose.yml`، على منفذ مختلف، وبدون Postgres — n8n يستخدم SQLite افتراضيًا عند غياب `DB_TYPE`):
   ```bash
   docker run --rm -d --name n8n-restore-test -p 127.0.0.1:5679:5678 -v n8n-restore-test:/home/node/.n8n n8nio/n8n:2.50.7
   ```
3. افتح `http://localhost:5679` وتأكد أن واجهة n8n تفتح وأن قائمة الـ Workflows تظهر كما في النسخة.
4. امسح حاوية و Volume الاختبار بعدها:
   ```bash
   docker stop n8n-restore-test
   docker volume rm n8n-restore-test
   ```
5. كرر هذا الاختبار بعد كل تغيير كبير (تحديث n8n، تغيير سيرفر) — نسخة لم تُختبر استعادتها لا تُحسب نسخة.

## 5) التحديث (Update)

```bash
cd international-digital-n8n-automation
docker compose pull n8n
docker compose up -d
docker compose logs -f n8n   # تأكد أنه يعمل، ثم اختبر Webhook واحد
```

حدّث في وقت هادئ، وخذ نسخة احتياطية قبل التحديث دائمًا. لا تُحدّث تلقائيًا دون اختبار.

## 6) الأمان

- لا تفتح منفذ 5678 للإنترنت مباشرة — فقط عبر الـ Reverse Proxy بـ HTTPS.
- فعّل 2FA لحساب n8n Owner إن كان متاحًا، وكلمات سر قوية.
- قيّد الوصول للوحة التحكم بـ IP إن أمكن، وراجع الـ Executions دوريًا.
- لا تضع أي secret في الريبو — فقط في `.env` (غير مرفوع) أو GitHub Secrets.

---
**International Advertising Agency — International Digital** • Facebook: https://www.facebook.com/InternationalAdsagency • Phone: +201010528200 • Email: internationalgroupads@gmail.com
