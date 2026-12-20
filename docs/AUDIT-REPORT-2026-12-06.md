# Technical Audit Report — International Digital n8n Automation

**Repository:** `ahmedtaha2025/international-digital-n8n-automation` (public)
**Audit date:** 2026-12-06
**Audited copy:** local checkout at `~/workspace/github/international-digital-n8n-automation/` (35 files, git clean, HEAD `44eb7d1`)
**Auditor:** MOUSA AI — full technical audit (read-only; no files deleted, no workflows rewritten, nothing deployed, no live API contacted)
**Scope:** every file in the repo — all 8 workflow JSONs, `docker-compose.yml`, `.env.example`, `.gitignore`, `Meta_API_Tutorial.ipynb`, all 14 `docs/*.md`, `README.md`, `HOW-TO-USE.md`, `ROADMAP.md`, `SETUP-GITHUB.md`, `workflows/README.md`, all `.github/*` files.

---

## P0 fixes applied — 2026-12-06 (addendum — the audit below is unchanged)

The user approved "fix the 5 P0s first". All five were fixed in the local repo
(commit `Fix 5 P0 blockers — env vars into Docker, Meta webhook verification, real data sources for 03/08, workflow validation script`).
**Nothing was pushed, deployed, or executed in n8n — the health score stays 48/100
until the Phase-1 live tests in `TESTING.md` pass.** The fixes remove the code
blockers; they do not prove runtime behaviour.

| # | Fix (file + change) | Verified how |
|---|---|---|
| P0-1 | `docker-compose.yml` — n8n image pinned to `n8nio/n8n:2.50.7` (version verified via `npm view n8n version`); new `environment:` block passes 14 workflow vars into the n8n container (`OPENAI_MODEL`, `GOOGLE_SHEET_LEADS_ID`, `GOOGLE_SHEET_REPORT_ID`, `GOOGLE_SHEET_CONTENT_ID`, `TEAM_ALERT_EMAIL`, `META_PAGE_ACCESS_TOKEN`, `META_AD_ACCOUNT_ID`, `META_WEBHOOK_VERIFY_TOKEN`, `WHATSAPP_API_TOKEN`, `WHATSAPP_PHONE_NUMBER_ID`, `WHATSAPP_TEAM_NUMBER`, `SLACK_WEBHOOK_URL`, `TELEGRAM_BOT_TOKEN`, `TELEGRAM_CHAT_ID`); n8n `healthcheck` added (`wget …/healthz`); restart `unless-stopped` was already set. No `.env.example` change was needed — every variable used was already declared there. Note: the audit task named `WHATSAPP_TOKEN`, `GOOGLE_SHEET_CLIENTS_ID` and `META_PAGE_ID` — none of those exist in the repo (workflows use `WHATSAPP_API_TOKEN`; workflow 06 uses `GOOGLE_SHEET_LEADS_ID` for the Clients tab; no node uses `META_PAGE_ID`), so no such variables were invented. | `yaml.safe_load` parse OK; env keys listed from the parsed compose file; `docker compose config` **NOT RUN** — Docker is not installed on this VM (verified: `docker: command not found`). Verify on the VPS with `docker compose exec n8n env` (see `TESTING.md` §0). |
| P0-2 | `workflows/02-meta-lead-to-sheets-whatsapp.json` — webhook changed GET → **POST**; added a GET verification branch on the same path: `Webhook — Meta Verification (GET)` → `IF — Meta Verification?` (checks `hub.mode == subscribe` AND `hub.verify_token == $env.META_WEBHOOK_VERIFY_TOKEN`) → `Respond to Webhook — Hub Challenge` (HTTP 200, body = `hub.challenge`) or `Respond to Webhook — Forbidden` (403). Existing lead flow (IF → Graph API → Sheets → WhatsApp → Gmail) untouched. Documented in `workflows/README.md` (§02) and `docs/04-integrations.md` (new Meta verification section). | `scripts/validate-workflows.py` PASS (0 failures); JSON valid; (path, method) uniqueness check passes — GET and POST share the path by design. Live Meta verification **NOT** run — needs a Meta app + public URL (see `TESTING.md` §3, workflow 02). |
| P0-3 | `workflows/03-daily-report-to-email.json` — the `example.com` HTTP node is **gone**. New chain: Schedule → `Google Sheets — Read Leads` (reads the real `Leads` sheet, `GOOGLE_SHEET_LEADS_ID`) → `Code — Aggregate Daily Leads` (one summary item: yesterday's count, with phone/email, by service) → Edit Fields → Sheets log → Gmail with real counts. New disabled-by-default node `HTTP — Meta Ads Insights (Optional — Disabled)` reads yesterday's spend/impressions/clicks/reach from `act_<META_AD_ACCOUNT_ID>/insights` — enable + connect only after Meta Ads credentials exist. Description + `workflows/README.md` (§03) updated honestly. | `json.tool` OK; validator PASS; Code node JS syntax checked with `node --check` **OK** and its logic dry-run in Node with 3 test rows → correct aggregate (total 3, yesterday 2, with_phone 2, with_email 1, Google Ads 2). Real Sheets read **NOT** run — needs Google credentials + a sheet. |
| P0-4 | `workflows/08-auto-reply-hub.json` — the `example.com` node is **gone**. `HTTP — Send WhatsApp Reply` now calls the real WhatsApp Cloud API: `POST graph.facebook.com/v21.0/{{ $env.WHATSAPP_PHONE_NUMBER_ID }}/messages`, `Authorization: Bearer {{ $env.WHATSAPP_API_TOKEN }}`, JSON body `{messaging_product, recipient_type, to: <sender>, type: text, text: {preview_url: false, body: <AI draft>}}`. Messenger Send API fallback documented with the exact endpoint + fields in `workflows/README.md` (§08). Also fixed as a direct consequence: the Sheets log now records the **AI draft** from the OpenAI node (audit F-18), not the HTTP response. Guardrails (no medical advice, human handover) unchanged. | `json.tool` OK; validator PASS; `grep example.com workflows/` = **0**. Live WhatsApp send **NOT** run — needs a WhatsApp Business number + token + a test recipient. |
| P0-5 | (a) **typeVersion: left at 1 for all nodes — deliberately.** Verified against the live n8n source (master, n8n 2.50.7 era): current defaults are Webhook 2.3, Wait 1.2, IF 2.4, HTTP Request 4.5, Set 3.5 — but a blind bump would **break** the workflows: IF v2 uses a different conditions format, Set v3 uses `assignments` instead of `values`, and Webhook v2 drops the `options.responseData` property these files use. Upgrading must happen inside n8n's UI during the import test, never by hand-editing JSON. (b) New `scripts/validate-workflows.py` (stdlib only) checks JSON validity, node/connection integrity, no `example.com`, every `$env.*` declared in `.env.example`, valid webhook methods, unique (path, method), no secret patterns, credentials objects present, no unconnected non-disabled nodes — **run: VALIDATION PASSED, 0 failures, 51 warnings (all typeVersion-1 notices)**. (c) New `TESTING.md`: full manual test plan — import steps, pinned test data, expected results per workflow, typeVersion confirmation step, and a test log that is the release gate. | Validator output above; Code dry-run above. **Still NOT tested: n8n import, any workflow execution, Docker run, live Meta/WhatsApp.** |

**Still open after the P0 fixes (do not mistake the fixes for production readiness):**
all 12 P1s and 8 P2s from §9 (notably: 06 invalid alert payloads, 07 aggregation flaw,
01/05 auto-send with no human review, unauthenticated webhooks, no error handling,
CI markdownlint likely failing, stale docs); the live-test gate in `TESTING.md` §5
(every row still NOT RUN); Docker run + `docker compose config` on a machine with
Docker; Meta webhook verification with a real app; WhatsApp template approval.

> **How to read this report:** findings are graded **P0** (blocks production), **P1** (fix before real use), **P2** (nice-to-have). Every finding cites the exact file and node/line. Nothing in this report claims a test passed unless the test was actually executed — see §7 for the executed-test log.

---

## 1. Executive summary — التقرير التنفيذي

**Verdict: NOT production-ready. Do not activate the workflows for real customers yet.**

The project is a well-organised, well-documented learning and starter kit with a clean security posture (no real secrets in the repo) and valid JSON throughout. But it is not a tested production system: **0 of 8 workflows have ever been executed in n8n**, two workflows contain placeholder endpoints that will fail on every run, one workflow cannot physically receive Meta leads, and the documented Docker setup does not inject any workflow environment variable into the n8n container — so **every workflow that reads `$env.*` will fail on the documented install path**.

### Overall health score: **48 / 100** — Fair, not production-ready

The score is the mean of six scored dimensions (rubric below, so the number is traceable, not invented):

| Dimension | Score | Basis |
|---|---|---|
| Security | 9 / 10 | No real secrets anywhere; `.env` git-ignored and untracked; all secret-named values in `.env.example` are `REPLACE_ME` placeholders. −1: all three public webhooks are unauthenticated. |
| Workflow correctness | 6 / 10 | 8/8 JSON valid; all connections resolve to existing nodes; triggers are sensible. −4: 02 cannot receive Meta POSTs; 03 and 08 are placeholders; 06 alert payloads are invalid JSON; 07 aggregation logic is wrong; 08 logs the wrong data. |
| Configuration & deployment | 4 / 10 | Compose parses; Postgres has a healthcheck and a volume; restart policies set. −6: `$env.*` vars are never passed to the n8n container; `n8n:latest` unpinned; no n8n healthcheck; port 5678 published on all interfaces; no TLS in the compose file. |
| Documentation | 7 / 10 | Broad, bilingual, genuinely beginner-friendly. −3: stale counts ("6 workflows"), roadmap checkmarks claim unimplemented steps, several wrong `$env` claims, missing sheet tabs. |
| Testing | 1 / 10 | Static checks only (JSON, YAML, notebook). 0 workflows executed in n8n; no end-to-end test; no staging. |
| Operations & monitoring | 2 / 10 | Backup/update docs exist. No error-trigger workflow, no failure alerting, no monitoring, no staging, no rollback procedure for workflows, no cost estimate. |
| **Overall (mean)** | **48 / 100** | |

### What is good (keep it)

- **Security hygiene is genuinely good.** Grep over all 35 files found zero real API keys, tokens, passwords, or private keys. `.env` is git-ignored and not tracked. `.env.example` uses placeholders throughout.
- **All 8 workflow JSONs parse** and every connection references a node that exists.
- **Human-approval design in workflow 04 is correct** and is the right pattern — it should be generalised, not removed.
- **Documentation breadth is real:** 1,351 lines of Markdown, Arabic-first, covering the full 1–100 mastery map, agency tools, best global tools, self-hosting, and an automation academy.

### What must happen before production (P0 summary — 5 items)

| # | Finding | File(s) |
|---|---|---|
| P0-1 | Docker Compose never passes workflow env vars (`$env.*`) into the n8n container | `docker-compose.yml`, `.env.example` |
| P0-2 | Workflow 02 webhook is GET-only; Meta sends lead events by POST and requires a `hub.challenge` verification response | `workflows/02-meta-lead-to-sheets-whatsapp.json` |
| P0-3 | Workflow 03 calls `https://example.com/api/ads/daily-summary` with `responseFormat: json` — fails on every daily run | `workflows/03-daily-report-to-email.json` |
| P0-4 | Workflow 08 "Send Reply" posts to `https://example.com/api/send-reply` — the auto-reply hub can never reply | `workflows/08-auto-reply-hub.json` |
| P0-5 | Zero end-to-end tests: 0/8 workflows ever executed in n8n; all nodes declare `typeVersion: 1` with some v2+-style parameter schemas — import behaviour is unverified | all `workflows/*.json` |

---

## 2. Project architecture overview

### 2.1 File tree (35 files, ~169 KB total, git clean at `44eb7d1`)

```text
international-digital-n8n-automation/
├── README.md                    (7,966 B)   # Arabic-first overview, quick start
├── HOW-TO-USE.md                (4,436 B)   # Beginner step-by-step (Arabic)
├── ROADMAP.md                   (5,368 B)   # n8n Mastery Map 1–100 checklist
├── SETUP-GITHUB.md              (6,505 B)   # GitHub account/repo/branch-protection guide
├── docker-compose.yml           (2,275 B)   # n8n + Postgres + optional Redis
├── .env.example                 (2,987 B)   # 27 variables, all placeholders
├── .gitignore                   (323 B)     # .env, .n8n/, *.log, backups/
├── Meta_API_Tutorial.ipynb      (16,142 B)  # 18 cells, Meta Graph + Marketing API
├── docs/ (14 files)
│   ├── 01-fundamentals.md … 10-power-user.md   # one lesson per mastery stage
│   ├── 11-automation-academy.md                # team teaching guide + 4-week plan
│   ├── agency-tools.md                         # 16 agency tools
│   ├── best-tools.md                           # best global tools, incl. clinic use cases
│   └── self-hosting.md                         # VPS + Docker + Nginx + backup/update
├── workflows/ (8 JSON + README)
│   ├── 01-lead-capture-auto-reply.json         # Webhook → Set → OpenAI → Gmail → Sheets
│   ├── 02-meta-lead-to-sheets-whatsapp.json    # Meta Lead Ads → Sheets + WhatsApp + Gmail
│   ├── 03-daily-report-to-email.json           # Schedule → HTTP(placeholder) → Sheets → Gmail
│   ├── 04-content-create-publish.json          # Form → OpenAI → Sheets queue → Gmail → Wait
│   ├── 05-auto-reply-leads-ai.json             # Gmail trigger → IF → OpenAI → Gmail → Sheets
│   ├── 06-new-order-slack-alert.json           # Form → Set → Sheets → Slack + Telegram → Gmail
│   ├── 07-marketing-automation-hub.json        # Schedule → Sheets read → OpenAI → Sheets → Gmail
│   ├── 08-auto-reply-hub.json                  # Webhook → IF → Set → OpenAI → HTTP(placeholder) → Sheets
│   └── README.md
└── .github/
    ├── pull_request_template.md
    ├── ISSUE_TEMPLATE/bug_report.md + feature_request.md
    └── workflows/ci.yml                        # JSON + YAML + secret-grep + markdownlint
```

### 2.2 Runtime architecture (as designed)

```mermaid
flowchart LR
    subgraph Sources
        WEB[Website form]
        META[Meta Lead Ads]
        GMAIL[Gmail inbox]
        FORM[n8n forms]
        CRON[Schedule 09:00 Africa/Cairo]
    end
    subgraph n8n["n8n (Docker: n8n + Postgres 16)"]
        W01[01 Lead capture]
        W02[02 Meta leads]
        W03[03 Daily report]
        W04[04 Content + approval]
        W05[05 Email auto-reply]
        W06[06 Onboarding alerts]
        W07[07 Marketing digest]
        W08[08 Auto-reply hub]
    end
    subgraph AI
        OPENAI[OpenAI via $env.OPENAI_MODEL]
    end
    subgraph Outputs
        OUT1[Gmail]
        OUT2[Google Sheets]
        OUT3[WhatsApp Cloud API]
        OUT4[Slack / Telegram]
    end
    WEB --> W01
    META --> W02
    GMAIL --> W05
    FORM --> W04
    FORM --> W06
    CRON --> W03
    CRON --> W07
    WEB --> W08
    W01 & W04 & W05 & W07 & W08 --> OPENAI
    W01 & W02 & W03 & W04 & W05 & W06 & W07 & W08 --> OUT1
    W01 & W02 & W03 & W04 & W05 & W06 & W07 & W08 --> OUT2
    W02 --> OUT3
    W06 --> OUT4
```

### 2.3 Data flow and storage

- **Lead data** flows: webhook/form/Gmail → n8n → Google Sheets (tabs: `Leads`, `Meta Leads`, `Email Replies`, `Clients`, `Daily Reports`, `Content Queue`, `Marketing Digest`). Sheets is the de-facto CRM — append-only, no dedup, no update path.
- **Credentials** live in n8n (OAuth2 for Gmail/Sheets, OpenAI API key) and in `.env` (tokens/IDs). Postgres stores n8n's own state; the encryption key `N8N_ENCRYPTION_KEY` protects stored credentials — losing it loses all credentials (docs state this correctly).
- **No data leaves the repo** — there is no real customer data in the repository. The only personal data in the repo is the agency's own public contact details (phone `+201010528200`, email `internationalgroupads@gmail.com`, Facebook page) and one fake example ID (`act_1234567890` in the notebook).

---

## 3. Security assessment — تقييم الأمان

**Verdict: GOOD — no exposed secrets. Two weaknesses to fix before production: unauthenticated webhooks and tokens in URLs.**

### 3.1 Secret scan (executed)

Grep over all 35 files (excluding `.git/`) for `sk-`, `EAA`, `EAAC`, `ghp_`, `github_pat_`, `AKIA`, private-key blocks, `password:`, `api_key`, `access_token`, `Bearer` values, and real account IDs:

| Pattern | Hits | Assessment |
|---|---|---|
| `sk-…` (OpenAI-style key) | 0 | Clean |
| `EAA…` / `EAAC…` (Meta token) | 0 | Clean |
| `ghp_` / `github_pat_` | 0 | Clean |
| `AKIA…` (AWS) | 0 | Clean |
| Private key blocks | 0 | Clean |
| Real passwords | 0 | Clean |
| `access_token` | 3, all non-secret | `workflows/02-…json` uses `?access_token={{ $env.META_PAGE_ACCESS_TOKEN }}` (env var, not a value); notebook uses `params["access_token"] = TOKEN` where `TOKEN` comes from the environment |
| `Bearer {{ $env.WHATSAPP_API_TOKEN }}` | 1 | Env var, not a value — fine |
| Real emails / phones | Only the agency's own public contacts | `internationalgroupads@gmail.com`, `+201010528200` — intended public contact details |
| Real ad-account / page IDs | 0 | Only the fake example `act_1234567890` in the notebook (clearly an example) |

**`.env.example` value audit (values never printed, only shape-checked):** all 27 variables are either real config values (`localhost`, `Africa/Cairo`, the agency's public email/phone) or `REPLACE_ME…` placeholders. Zero values match a real-token pattern (`sk-…`, `EAA…`, `ghp_…`). **`.env` itself is not tracked** (`git ls-files` confirms) and `.gitignore` covers `.env`, `.env.local`, `.env.*.local`, `.n8n/`, `*.log`, `backups/`, `*.sql`, `*.dump`, `node_modules/`, `.vscode/`, `.idea/`.

### 3.2 Weaknesses

| # | Issue | Severity | Evidence | Fix |
|---|---|---|---|---|
| S-1 | **All three public webhooks are unauthenticated.** Anyone who guesses the webhook URL can inject fake leads, trigger AI replies (OpenAI cost), and spam the team. | P1 | `01` webhook `POST /webhook/new-lead`, `02` webhook `GET /webhook/meta-leads`, `08` webhook `POST /webhook/incoming-message` — no header-auth, no signature verification on any webhook node | Enable header auth on every webhook node (n8n webhook "Header Auth"), and for Meta verify the `X-Hub-Signature-256` HMAC; rotate the path if it was ever shared |
| S-2 | **Tokens sent in URL query strings get logged.** Meta page token in `02` (`?access_token={{ $env… }}`) and the Telegram bot token in the URL path in `06` will appear in n8n execution logs, proxy logs, and HTTP logs. | P2 | `workflows/02-…json` — HTTP node URL; `workflows/06-…json` — `https://api.telegram.org/bot{{ $env.TELEGRAM_BOT_TOKEN }}/sendMessage` | Prefer `Authorization: Bearer …` headers (as `02`'s WhatsApp node already does); for Telegram the token-in-URL is API-mandated, so minimise log retention instead |
| S-3 | **No secret rotation or leak-response procedure.** Docs say "never commit secrets" but never say what to do if one leaks (revoke, rotate, check executions). | P2 | `docs/09-best-practices.md`, `README.md` security section | Add a 5-line incident procedure to `docs/09-best-practices.md` |
| S-4 | **Public repo, no LICENSE file.** A public repository without a licence is "all rights reserved" by default — others cannot legally reuse it, and the agency's own reuse position is unclear. | P2 | No `LICENSE*` in the repo | Add `LICENSE` (MIT or Apache-2.0, owner's choice) or make the repo private until decided |

### 3.3 What is NOT a security problem (checked, do not "fix")

- The `<redacted>` fragments that appear when printing workflow 02's URL are an artefact of output redaction, not a secret in the file. The URL is structurally valid: `=https://graph.facebook.com/v21.0/{{ $json.entry[0].changes[0].value.leadgen_id }}?access_token={{ $env.META_PAGE_ACCESS_TOKEN }}` (braces balanced 2/2).
- `POSTGRES_PASSWORD`, `OPENAI_API_KEY`, `META_PAGE_ACCESS_TOKEN`, `WHATSAPP_API_TOKEN`, `TELEGRAM_BOT_TOKEN`, `META_WEBHOOK_VERIFY_TOKEN` in `.env.example` are all `REPLACE_ME…` placeholders — verified by shape-check, not by printing values.

---

## 4. Workflow validation — التحقق من الـ Workflows

**Method (executed):** `python3 -m json.tool` on each file; structural walk of `nodes` + `connections` (every connection source/target checked against the node list); credential references checked; env-var and URL inventory; branch analysis for every IF node. **n8n itself is not installed on this VM and Docker is not available, so no workflow was imported or executed — see §7.**

### 4.1 Summary table

| # | Workflow | Nodes | Trigger | JSON | Connections | Verdict |
|---|---|---|---|---|---|---|
| 01 | Lead Capture & Auto-Reply | 5 | Webhook POST `/webhook/new-lead` | ✅ PASS | All resolve | ⚠️ PASS with P1s — works only if `$env` is fixed (P0-1) and auto-send is accepted |
| 02 | Meta Lead Ads → Sheets + WhatsApp | 7 | Webhook **GET** `/webhook/meta-leads` | ✅ PASS | All resolve; IF false branch empty (by design) | ❌ **FAIL — cannot receive real Meta leads (P0-2)** |
| 03 | Daily Business Report | 5 | Schedule daily 09:00 Africa/Cairo | ✅ PASS | All resolve | ❌ **FAIL — placeholder endpoint (P0-3)** |
| 04 | Content Create & Publish | 5 | Form trigger | ✅ PASS | All resolve | ✅ **PASS — best workflow in the repo** (human-approval gate works as designed) |
| 05 | AI Auto-Reply to Lead Emails | 5 | Gmail trigger (every minute) | ✅ PASS | All resolve; IF false branch empty (by design) | ⚠️ PASS with P1s — auto-sends AI email, not a draft |
| 06 | New Client Onboarding Alert | 6 | Form trigger | ✅ PASS | All resolve | ❌ **FAIL — Slack + Telegram payloads are invalid JSON (P1)** |
| 07 | Marketing Automation Hub | 6 | Schedule daily 09:00 Africa/Cairo | ✅ PASS | All resolve | ⚠️ PASS with P1 — aggregation logic wrong (lead count always 0, one digest per row) |
| 08 | Auto-Reply Hub | 6 | Webhook POST `/webhook/incoming-message` | ✅ PASS | All resolve; IF both branches → same node | ❌ **FAIL — placeholder send endpoint (P0-4) + logs wrong data** |

**Totals:** 8/8 JSON valid · 49 nodes · 0 dangling connections · 0 isolated nodes · 3 workflows FAIL as written · 3 PASS with P1s · 1 clean PASS (04) · 1 PASS with a P1 (07).

**Common to all workflows:** `active: false` in 01–06 (correct for import — they must be activated deliberately); 07–08 omit the top-level keys `active`/`settings`/`tags`/`meta` entirely (inconsistent export, importable but sloppy); **every one of the 49 nodes declares `typeVersion: 1`** (see F-12); **no workflow has any error handling** — no `continueOnFail`, no `onError`, no Error Trigger workflow (docs describe one, none exists — see F-11).

### 4.2 Per-workflow findings

#### 01 — Lead Capture & Auto-Reply (5 nodes) — ⚠️ PASS with P1s
- Chain is correct: Webhook → Edit Fields → OpenAI → Gmail → Sheets. All `$('Edit Fields — Normalize Lead')` references resolve.
- OpenAI model is `={{ $env.OPENAI_MODEL }}` — good, no hardcoded model.
- **F-01 (P1): AI email is sent directly, with no human review.** The Gmail node sends `{{ $json.output || $json.message.content }}` straight to the lead. The system prompt forbids invented prices, but a model can still hallucinate, mistranslate, or reply inappropriately to an abusive/off-topic lead. Recommend the draft-only mode that `workflows/README.md` itself suggests for 05.
- **F-02 (P1): OpenAI output field is an untested assumption.** The email body uses `$json.output || $json.message.content`. If the LangChain OpenAI node returns a different field (e.g. `text`), the fallback sends the lead's own original message back to them. Unverified without an n8n run.
- **F-03 (P2):** Webhook responds with the lead JSON (`responseMode: onReceived`, `responseData: firstEntryJson`) — a website form caller receives raw lead data back. Prefer an empty 200 or a custom success message.

#### 02 — Meta Lead Ads → Sheets + WhatsApp (7 nodes) — ❌ FAIL (P0-2)
- **F-04 (P0): the webhook node is `httpMethod: GET`.** Meta delivers lead events by **POST** and performs webhook verification by **GET with `hub.mode` / `hub.verify_token` / `hub.challenge`**. A GET-only n8n webhook will reject every real lead POST (405), and the workflow contains no `hub.challenge` response at all — so Meta webhook verification itself will fail. This workflow **cannot receive a single real Meta lead as written**. Fix: separate verification handling (a webhook that answers `hub.challenge` when `hub.mode=subscribe`, or use n8n's Meta Lead Ads trigger / a small verification branch) and accept POST for events.
- **F-05 (P1):** the `IF — Real Lead?` condition (`$json.entry ? true : false`) treats any payload with an `entry` array as a real lead — including Meta's test/verification pings. The false branch is empty, so verification requests end silently (compounds F-04).
- **F-06 (P1):** the WhatsApp node sets `authentication: genericCredentialType` but carries **no `credentials` object** — n8n will demand a credential that does not exist, while the node also sends the token manually in an `Authorization` header. One mechanism or the other; as written it is contradictory.
- **F-07 (P2):** the WhatsApp template object is `{name: 'new_lead_alert', language: {code: 'en'}}` with **no `components`/parameters** — if the approved template contains variables (`{{1}}`…), the call fails. Untested.
- Correct: `Edit Fields` fans out to Sheets **and** WhatsApp in parallel; Gmail alert runs after Sheets. `META_WEBHOOK_VERIFY_TOKEN` is documented in `.env.example` and `workflows/README.md` but **is not referenced by any node** in this workflow (dead config — see §5).

#### 03 — Daily Business Report (5 nodes) — ❌ FAIL (P0-3)
- **F-08 (P0): the data source is a placeholder.** The HTTP node calls `https://example.com/api/ads/daily-summary` with `responseFormat: json`. example.com returns HTML, so the JSON parse fails and the workflow errors **every day at 09:00** — no report is ever produced, and with no error handling nothing alerts the team. The workflow's own description admits it is a placeholder. Fix: replace with a real Meta Marketing API insights call and/or Google Ads API call, or deactivate the workflow until then.
- The Schedule node (`0 9 * * *`, `Africa/Cairo`) and the Sheets/Gmail tail are structurally fine.

#### 04 — Content Create & Publish (5 nodes) — ✅ PASS (cleanest workflow)
- Human-approval gate is real: draft → Sheets queue with status `PENDING APPROVAL` → Gmail approval request → **Wait 24h** node that stops the execution. No auto-post exists anywhere. This is the pattern the other AI workflows should copy.
- **F-09 (P2): the Wait node is a dead end, not a gate.** After 24 hours the execution simply ends — there is no publish step and no second workflow that reads `APPROVED` rows. Approval currently means "a human publishes manually", which the README states honestly. If automatic publishing after approval is ever wanted, a second workflow is a missing feature (§5).
- Form field references (`$json.Topic`, `$json.Platform`…) assume the form trigger outputs keys matching the field labels — untested, verify on first import.

#### 05 — AI Auto-Reply to Lead Emails (5 nodes) — ⚠️ PASS with P1s
- **F-10 (P1): "Draft Reply" is a misnomer — the workflow SENDS.** The OpenAI node is named "Draft Reply" but the next node is Gmail **send**. Every matching inbox email gets an AI-written reply with no human in the loop. `workflows/README.md` itself advises running this in draft-only mode first. Either rename it honestly or (recommended) replace Send with a Gmail Draft node until the team trusts the replies.
- **F-11 (P1): the Gmail "reply" is not a threaded reply.** The send uses `subject: "Re: …"` and no `threadId`. Gmail will deliver it as a new message, not in the original thread — confusing for the lead and for the team.
- The IF guard (ignore the agency's own address) is correct in intent; its false branch is intentionally empty.
- Gmail trigger polls `everyMinute` with a keyword filter (English + Arabic terms) — reasonable, but note the cost/latency trade-off vs. a push mechanism.

#### 06 — New Client Onboarding Alert (6 nodes) — ❌ FAIL (P1)
- **F-12 (P1): both alert payloads are invalid JSON.** Slack node `jsonBody` is the plain string `=New client onboarded: {{ $json.client_name }} …` and Telegram node `jsonBody` is the plain string `=New client: …`. With `specifyBody: json`, n8n expects a JSON object; a bare string fails to parse. Slack incoming webhooks require `{"text": "…"}`; Telegram `sendMessage` requires `{"chat_id": "…", "text": "…"}`. **Neither alert will ever be delivered as written.**
- **F-13 (P1): `TELEGRAM_CHAT_ID` is never used.** It is listed in `.env.example` and in `workflows/README.md` as required, but no node references it — only the workflow *description* mentions it. The Telegram node therefore has no destination chat even if the payload were fixed.
- **F-14 (P2):** failure coupling — Gmail welcome email runs only after the Slack node. If Slack fails, the client gets no welcome email either. Alerts and the welcome email should be parallel branches, not chained.
- Correct: form fields, Edit Fields mapping, Sheets `Clients` tab.

#### 07 — Marketing Automation Hub (6 nodes) — ⚠️ PASS with P1
- **F-15 (P1): aggregation logic is wrong.** The Sheets "read" returns one item per row; the Set node then runs **per row**, so `lead_count` (`{{ $json.length || 0 }}` — `$json` is a single row object, `.length` is `undefined`) is always `0`, and the OpenAI + Gmail steps run **once per lead row** — the team gets N digests instead of one, each claiming 0 leads. Fix: add an Aggregate/Code node to combine rows into one item (the technique `docs/03-data-logic.md` itself teaches) before the OpenAI node.
- **F-16 (P2):** the Sheets "read" has no date filter and no Limit — it reads the entire `Leads` tab every morning, so the digest grows unbounded and the OpenAI prompt grows with it (cost + context-limit risk).
- Otherwise the chain (Schedule → read → summarise → log → email) is the right shape, and the model is correctly env-driven.

#### 08 — Auto-Reply Hub (6 nodes) — ❌ FAIL (P0-4 + P1s)
- **F-17 (P0): the send step is a placeholder.** `HTTP — Send Reply (Placeholder)` posts to `https://example.com/api/send-reply`. No customer ever receives a reply. The workflow's entire purpose is unfulfilled until this is replaced with WhatsApp Business Cloud API or Messenger Send API.
- **F-18 (P1): the Sheets log records the wrong data.** After the HTTP node, `$json` is the HTTP response, so the `reply` column (`{{ $json.output || $json.message.content }}`) logs the placeholder's response — not the AI draft. The reply must be captured from the OpenAI node (`{{ $('OpenAI — Draft Reply').item.json… }}`) before the HTTP node.
- **F-19 (P1): the "Business Hours?" IF node is dead logic.** It only checks that `message` is not empty, and **both** branches connect to the same next node. It never checks the time. Either implement real business-hours logic or delete the node — as written it misleads the reader.
- **F-20 (P2):** the log writes WhatsApp/Messenger conversations into a sheet tab named **`Email Replies`** — a copy-paste error; the tab name should be `Conversations` (and `HOW-TO-USE.md`'s tab list does not include it).
- Correct: the OpenAI system prompt's guardrails are good (no medical advice; treatment/appointment/price questions escalate to a human).

### 4.3 Cross-workflow defects

| # | Issue | Severity | Evidence |
|---|---|---|---|
| F-21 | **All 49 nodes declare `typeVersion: 1`.** A real n8n export has mixed, current versions (Sheets v4, Gmail v2, HTTP v4, Set v3, IF v2, Webhook v2…). Some parameter schemas in the files are v2+-style (e.g. Sheets `columns.mappingMode: defineBelow`), which does not match a v1 declaration. These files look hand-written, not exported from n8n. Import may auto-migrate, reject, or silently misinterpret nodes — **unverified**. | P1 | `typeVersion` inventory (§7, test 8): 11 distinct node types, every one version 1 |
| F-22 | **No error handling anywhere.** No `continueOnFail`, no `onError`, no Error Trigger workflow, no failure alert. A failed execution is silent unless someone opens Executions. Docs (02, 05, 09) describe an Error Trigger workflow as if it existed. | P1 | `grep` for `continueOnFail\|onError\|errorTrigger` in `workflows/`: 0 hits |
| F-23 | **Inconsistent export metadata.** 01–06 carry `active: false`, `settings: {executionOrder: v1}`, `tags`, `pinData: {}`, `versionId: 1` (an integer — real n8n exports use a UUID string); 07–08 omit all of these keys. | P2 | §7, test output |
| F-24 | **Duplicate schedule.** Workflows 03 and 07 both run daily at 09:00 Africa/Cairo and both email the team — two "daily report" emails every morning, one of which (03) always fails. | P2 | `03` + `07` Schedule nodes |
| F-25 | **Webhook paths are unique and forms are distinct** — no collisions. | ✅ OK | Paths: `new-lead`, `meta-leads`, `incoming-message`; form titles distinct |

---

## 5. Missing integrations, broken connections & configuration errors

### 5.1 Broken connections / config errors (the P0/P1 core)

| # | Error | Where | Severity |
|---|---|---|---|
| C-1 | **Docker Compose does not pass workflow env vars into n8n.** `docker-compose.yml` `environment:` lists only DB vars, `N8N_HOST/PORT/PROTOCOL`, `WEBHOOK_URL`, timezones, `N8N_ENCRYPTION_KEY`. None of `OPENAI_MODEL`, `GOOGLE_SHEET_*_ID`, `TEAM_ALERT_EMAIL`, `META_*`, `WHATSAPP_*`, `SLACK_WEBHOOK_URL`, `TELEGRAM_*` is passed — so `$env.*` is undefined inside the container and every workflow that reads it fails. `.env` is only used by Compose for `${…}` substitution in the compose file itself. `HOW-TO-USE.md` and `workflows/README.md` both tell the user to "put the Sheet ID in `.env` and restart compose" — that cannot work as written. | `docker-compose.yml`, `HOW-TO-USE.md`, `workflows/README.md` | **P0** |
| C-2 | Meta webhook: GET-only + no `hub.challenge` handling (F-04) | `workflows/02-…json` | **P0** |
| C-3 | Placeholder endpoints in 03 and 08 (F-08, F-17) | `workflows/03-…json`, `workflows/08-…json` | **P0** |
| C-4 | Invalid JSON alert payloads in 06 (F-12) | `workflows/06-…json` | P1 |
| C-5 | `TELEGRAM_CHAT_ID` and `META_WEBHOOK_VERIFY_TOKEN` are defined in `.env.example` and documented as required, but **no node uses them** (dead config) | `.env.example`, `workflows/02-…json`, `workflows/06-…json` | P1 |
| C-6 | `OPENAI_API_KEY` in `.env.example` is **not consumed by anything**: Compose does not pass it to n8n, and n8n OpenAI credentials are created in the UI. `docs/07-ai-workflows.md` rule 4 ("المفتاح في `{{$env.OPENAI_API_KEY}}`") is wrong. | `.env.example`, `docker-compose.yml`, `docs/07-ai-workflows.md` | P1 |
| C-7 | `n8n:latest` is unpinned — every `docker compose pull` can silently change the n8n version (and break typeVersion-1 nodes) | `docker-compose.yml` | P1 |
| C-8 | No healthcheck on the `n8n` service (only Postgres/Redis have one); `depends_on` has no Redis condition, and the Redis `queue` profile does nothing without `EXECUTIONS_MODE: queue` + `QUEUE_BULL_REDIS_*` (all commented out) — "scaling ready" is overstated | `docker-compose.yml`, `docs/08-self-hosting.md` | P1 |
| C-9 | Port `5678` is published on all interfaces (`${N8N_PORT:-5678}:5678`) while `docs/self-hosting.md` §6 says "do not open port 5678 to the internet directly — only via reverse proxy". The compose file contradicts its own security doc. No TLS in compose (relies on an external Nginx that is not in the repo). | `docker-compose.yml`, `docs/self-hosting.md` | P1 |
| C-10 | GitHub Secrets listed in `SETUP-GITHUB.md` §5 (17 secrets) are **not consumed by anything** — there is no deploy workflow, so the secrets would sit unused. Secrets are only useful once a CD pipeline exists. | `SETUP-GITHUB.md` | P2 |

### 5.2 Missing integrations (nothing here is wired up)

| Integration | Status | Note |
|---|---|---|
| Notion, Airtable, Shopify | Documented only | `docs/04-integrations.md` and `ROADMAP.md` list them as done; no node in any workflow uses them |
| TikTok Ads, Snapchat Ads, Google Ads, GA4 | Documented only | `.env.example` has commented placeholders; no workflow calls them. Workflow 03's placeholder was supposed to be Meta/Google Ads |
| Meta Marketing API (insights/spend) | Placeholder | Only in the notebook (`Meta_API_Tutorial.ipynb` §5) and as a TODO in 03 |
| n8n API (workflow management, multi-client rollout) | Mentioned only | `docs/10-power-user.md` |
| CRM (HubSpot/Salesforce) | Mentioned only | `docs/best-tools.md`; Sheets is the only actual store |
| Monitoring / uptime (e.g. Uptime Kuma) | Missing entirely | No health endpoint monitoring, no execution-failure alerting |
| Staging environment | Missing entirely | One compose file, one environment; no staging/prod split |
| Automated backup | Documented, not automated | `docs/self-hosting.md` §4 gives manual commands; no script, no schedule, no tested restore |
| Error Trigger workflow | Documented, not built | Described in docs 02/05/09; does not exist |
| Post-approval publish workflow (for 04) | Missing | 04's Wait node is a dead end (§4.2, F-09) |
| Lead qualification / scoring | Proposed only | `docs/07-ai-workflows.md` "next step"; not implemented |
| MOUSA AI central agent | Proposed only | See §8 — not built |

### 5.3 Documentation contradictions (found by cross-reading)

1. **"6 workflows" vs 8.** `README.md` (English table), `docs/10-power-user.md` ("الـ Workflows الستة"), `SETUP-GITHUB.md` ("أضف بطاقة لكل Workflow من الستة", commit message "6 workflows") — all stale; the repo has 8.
2. **ROADMAP checkmarks over-claim.** Stages 1–6 are all `[x]` ("ready / applied"), but Switch, Merge, Loop Over Items, Error Trigger, Split Out, Aggregate, Limit, Remove Duplicates, Code Node, Notion, Airtable, Shopify, Sub-Workflows, "Handle Large Data", Social Media Posting and E-Commerce are **not implemented in any workflow** (zero such nodes in the repo). Conversely Stage 7 is marked `[ ]` (not done) while workflows 01/04/05/07/08 already implement steps 61–65 and 68–70, and Stage 8 is `[ ]` while `docker-compose.yml` + `docs/self-hosting.md` + backup/update docs exist.
3. **SETUP-GITHUB is entirely stale.** It asks for three decisions that are already made (GitHub username `ahmedtaha2025`, public repo, repo already created 2026-12-04), recommends starting Private (the repo is already Public), and its branch-protection step names the status check `validate` while the CI job's display name is "Validate JSON + YAML + Markdown".
4. **Sheet tabs list is incomplete.** `HOW-TO-USE.md` and `workflows/README.md` list 6 tabs (`Leads`, `Meta Leads`, `Email Replies`, `Clients`, `Daily Reports`, `Content Queue`) but workflow 07 needs `Marketing Digest`, and workflow 08 writes to `Email Replies` for WhatsApp conversations (wrong name, F-20).
5. **`docs/04-integrations.md` credentials table covers only workflows 01–06** — 07 and 08 are missing.
6. **`docs/10-power-user.md` says "open this repo Public when ready"** — the repo is already public.
7. **Self-hosting backup command is not runnable as written:** `tar czf n8n-data-$(date +%F).tar.gz -C /var/lib/docker/volumes <volume-name>` uses a literal `<volume-name>` placeholder, and `pg_dump -U n8n n8n` hardcodes a user/database that may differ from `.env`.
8. **`open http://localhost:5678`** in `README.md` Quick Start is macOS-only; it fails on Linux/Windows.

---

## 6. Dependencies & installation assessment

### 6.1 What the install path actually requires

| Dependency | Declared where | Status on this VM / in the repo |
|---|---|---|
| Docker + Docker Compose | `README.md`, `docs/self-hosting.md` | **Not installed on this VM** — `docker compose config` could not be run (see §7). The compose file itself parses as YAML (tested). |
| n8n | `docker-compose.yml` (`n8nio/n8n:latest`) | **Not installed on this VM** (`which n8n` → nothing; global npm list empty). No version is pinned anywhere in the repo. |
| Node.js | — | Present (`/usr/bin/node`) but unused by the project. |
| Python 3 (notebook + CI) | `Meta_API_Tutorial.ipynb`, `.github/workflows/ci.yml` | Python 3.12.3 present; `nbformat` validation passed (§7). The notebook needs only `requests` + `os`. |
| Google account (Gmail + Sheets OAuth2) | `HOW-TO-USE.md` | Must be created by the user in the n8n UI — correctly documented. |
| OpenAI API key + model | `.env.example` (`OPENAI_API_KEY`, `OPENAI_MODEL`) | Key must be created in the n8n UI as an OpenAI credential; the model name comes from `$env.OPENAI_MODEL` — which Compose does not inject (P0-1). |
| Meta app + WhatsApp Business | `workflows/README.md` (02) | App, webhook URL, verify token, `new_lead_alert` template must all be created by the user first. Template creation is mentioned; verification handling is missing (P0-2). |
| Slack webhook, Telegram bot | `workflows/README.md` (06) | User-created; payloads broken (F-12). |

### 6.2 CI assessment (`.github/workflows/ci.yml`)

What it actually does: JSON-syntax check on `workflows/*.json`; YAML parse of `docker-compose.yml`; a check that `.env` is not tracked plus a grep for `sk-…`/`REPLACE_ME` in workflow JSONs; markdownlint on all `**/*.md`.

What it does **not** do: import workflows into n8n; validate node types, connections, or credentials; check `.env.example` completeness; validate the notebook; check internal links.

**Likely-failing step — markdownlint.** The workflow runs `DavidAnson/markdownlint-cli2-action@v16` on all Markdown with **no `.markdownlint.json` config in the repo**, so default rules apply — including MD013 (line length ≤ 80). Measured: `README.md` has 40/144 lines over 80 chars, `docs/best-tools.md` 102/198, `docs/agency-tools.md` 80/151, `docs/11-automation-academy.md` 47/137 — nearly every Markdown file violates MD013. **The CI `validate` job will very likely fail on the current docs.** (Not executed here — GitHub Actions cannot run on this VM; this is a static prediction with the counts above as evidence.) Fix: add `.markdownlint.json` disabling or relaxing MD013 for this bilingual repo, or reflow the lines — and then watch the first real Actions run.

Other CI notes: the YAML-parse step uses `python3 -c "import yaml …"` without installing PyYAML — it works on `ubuntu-latest` runners only because PyYAML happens to be preinstalled there; pin it explicitly (`pip install pyyaml`) to be safe. The secret-grep step was simulated locally and passes (no `sk-…`/`REPLACE_ME` in workflow JSONs).

### 6.3 Environment-variable coverage (executed check)

Every `$env.*` variable used by the workflows exists in `.env.example` — **except that two variables in `.env.example` are dead** (`META_WEBHOOK_VERIFY_TOKEN`, `TELEGRAM_CHAT_ID` — defined but used by no node) and **none of the workflow variables is passed into the n8n container by Compose** (P0-1). Full inventory:

| Variable | Used by | In `.env.example` | Passed to n8n container |
|---|---|---|---|
| `OPENAI_MODEL` | 01, 04, 05, 07, 08 | ✅ | ❌ |
| `GOOGLE_SHEET_LEADS_ID` | 01, 02, 05, 06, 07, 08 | ✅ | ❌ |
| `GOOGLE_SHEET_REPORT_ID` | 03, 07 | ✅ | ❌ |
| `GOOGLE_SHEET_CONTENT_ID` | 04 | ✅ | ❌ |
| `TEAM_ALERT_EMAIL` | 02, 03, 04, 07 | ✅ | ❌ |
| `META_PAGE_ACCESS_TOKEN` | 02 | ✅ | ❌ |
| `WHATSAPP_API_TOKEN` / `WHATSAPP_PHONE_NUMBER_ID` / `WHATSAPP_TEAM_NUMBER` | 02 (08 documents but does not use them) | ✅ | ❌ |
| `SLACK_WEBHOOK_URL` / `TELEGRAM_BOT_TOKEN` | 06 | ✅ | ❌ |
| `META_WEBHOOK_VERIFY_TOKEN` | nothing | ✅ | ❌ (dead) |
| `TELEGRAM_CHAT_ID` | nothing (description only) | ✅ | ❌ (dead) |
| `OPENAI_API_KEY` | n8n credential (UI), not `$env` | ✅ | ❌ (by design — but docs imply otherwise, C-6) |
| `POSTGRES_*`, `N8N_*`, `WEBHOOK_URL`, timezones | Compose | ✅ | ✅ |

---

## 7. Test results — only tests actually executed

**No live API was contacted. No workflow was executed. No customer was messaged. Docker and n8n are not available on this VM, so every test that needs them is recorded as NOT RUN, not passed.**

| # | Test (command) | Result |
|---|---|---|
| T-1 | `python3 -m json.tool` on all 8 `workflows/*.json` | ✅ **PASS 8/8** |
| T-2 | `python3 -c "import yaml; yaml.safe_load(open('docker-compose.yml'))"` | ✅ **PASS** — parses; services: `postgres`, `redis`, `n8n` |
| T-3 | `docker compose config` | ❌ **NOT RUN** — `docker: command not found` on this VM |
| T-4 | `nbformat.read` + `nbformat.validate` on `Meta_API_Tutorial.ipynb` | ✅ **PASS** — 18 cells (11 markdown, 7 code) |
| T-5 | `ast.parse` on all 7 notebook code cells | ✅ **PASS 7/7** |
| T-6 | Notebook code executed with a real token | ❌ **NOT RUN** — no token, and none should be created for an audit |
| T-7 | CI secret-grep simulation: `grep -rInE 'sk-[A-Za-z0-9]{20,}\|REPLACE_ME' --include='*.json' workflows/` | ✅ **PASS** — no match |
| T-8 | `.env` tracked? `git ls-files \| grep -x '\.env'` | ✅ **PASS** — not tracked |
| T-9 | Connection integrity: every `connections` entry resolves to an existing node (scripted walk) | ✅ **PASS** — 0 dangling, 0 isolated nodes |
| T-10 | Node-type inventory: 11 distinct types, all `typeVersion: 1` (49 nodes) | ⚠️ **FLAG** — see F-21; import behaviour unverified |
| T-11 | n8n import (`Import from File`) of any workflow | ❌ **NOT RUN** — n8n not installed |
| T-12 | `Execute Workflow` / end-to-end run of any workflow | ❌ **NOT RUN** — 0/8 executed |
| T-13 | Meta webhook verification / lead POST | ❌ **NOT RUN** — would require a Meta app and a public URL |
| T-14 | GitHub Actions CI run | ❌ **NOT RUN** — cannot run here; markdownlint failure predicted from line-length counts (§6.2) |
| T-15 | `git clone` / API check of the GitHub remote from this VM | ❌ **INCONCLUSIVE** — `git clone` fails with "could not read Username" and the API is rate-limited from this VM's IP; remote parity was verified earlier only by the device browser that uploaded the files. **This audit covers the local copy, which is the content that was uploaded.** |

**Honest summary of testing:** the only things proven by execution are JSON validity, YAML validity, notebook validity, secret hygiene, and connection integrity. Everything about runtime behaviour (imports, node versions, output fields, API calls, email delivery) is **unproven** and must be tested in a real n8n instance before any production claim is made.

---

## 8. MOUSA AI integration proposals — مقترحات دمج MOUSA AI

Proposals only — **nothing here is built yet**. Each proposal states where it fits, what it needs, and what it must never do. The governing rules for all of them: **no medical advice, no auto-posting without human approval, no customer contact without authorisation, no spend, secrets only via env/credentials, everything logged.**

| # | Proposal | Where it fits | Needs | Must NOT do |
|---|---|---|---|---|
| M-1 | **MOUSA Router / Orchestrator** — one entry webhook that classifies every incoming message/lead (lead / support / medical question / spam / price question) and routes it to the right existing workflow (01, 02, 05, 08) instead of each workflow guessing | New workflow `09-mousa-router.json`, in front of 01/02/05/08 | `OPENAI_MODEL`, a routing prompt, a Sheets log of routing decisions | Never answer a medical question; never route a medical question to an auto-reply — always to a human |
| M-2 | **Lead qualification & scoring** — OpenAI scores each lead hot/warm/cold, extracts service + budget + market, writes the score to Sheets; hot leads go to WhatsApp immediately | New OpenAI step inside 01 and 02 (after Edit Fields), or a sub-workflow | `OPENAI_MODEL`, a scoring rubric in the prompt | Never invent budget/service; score "unknown" when data is missing |
| M-3 | **Memory / context layer** — a per-sender conversation history (Sheets or Postgres table) looked up before drafting any reply, so MOUSA does not repeat questions or contradict earlier replies | New lookup step in 01, 05, 08; new sheet tab `Conversations` | Read access to the history store; a retention rule (e.g. 90 days) | Never store patient/health data; never store anything beyond name/contact/message needed for the reply |
| M-4 | **Universal human-approval gate** — generalise workflow 04's proven pattern: every AI outbound (email, WhatsApp, post) goes to a `PENDING APPROVAL` queue first; a second workflow sends only `APPROVED` rows | New workflow `10-approval-sender.json` + a `PENDING APPROVAL` status column; replaces direct-send in 01, 05, 08 | Sheets queue, a human reviewer, an approval SLA | Never auto-send anything classified as medical, pricing, or a promise |
| M-5 | **Daily digest with anomaly flags** — extend workflow 07: MOUSA summarises leads and flags anomalies (zero-lead day, sudden spike, a lead waiting >24h) instead of only counting | Workflow 07 (after fixing F-15/F-16) | `OPENAI_MODEL`, read-only Sheets access | Never take spend or campaign actions from a digest |
| M-6 | **Tool-using FAQ agent** — an n8n AI Agent node with read-only tools (Sheets lookup, Gmail search, Meta insights read) answering FAQs about agency services | New workflow `11-mousa-faq-agent.json` | Agent node + tool definitions, a service-knowledge source | No write tools in v1; no campaign creation, no spend, no customer data writes |
| M-7 | **Ops watchdog** — the missing Error Trigger workflow, with MOUSA triaging failed executions and posting a likely cause + suggested fix to Slack | New workflow `00-error-watchdog.json` (Error Trigger) | Error Trigger node, Slack webhook | Never auto-retry a payment/spend action; never expose credentials in the alert |
| M-8 | **Compliance check for content** — a pre-approval check node in workflow 04 (and any future publisher) that rejects cure/guarantee claims, invented prices, and patient names before the draft reaches the queue | New step in 04 between OpenAI and Sheets | A compliance checklist in the prompt + a blocklist | Never publish a rejected draft; always log the rejection reason |

**Recommended order:** M-4 first (it makes 01/05/08 safe), then M-1 + M-2 (routing + scoring), then M-7 (ops safety), then M-3/M-5, then M-6/M-8. Do not build M-6 before M-4 exists.

---

## 9. Prioritised findings — الأولويات

### P0 — Blocks production (fix before any real use)

| # | Finding | File(s) | Fix |
|---|---|---|---|
| P0-1 | Compose never passes `$env.*` vars to n8n (C-1) | `docker-compose.yml` | Add an `environment:` block (or `env_file: [.env]`) passing `OPENAI_MODEL`, `GOOGLE_SHEET_*_ID`, `TEAM_ALERT_EMAIL`, `META_*`, `WHATSAPP_*`, `SLACK_WEBHOOK_URL`, `TELEGRAM_*` into the n8n service; verify with `docker compose exec n8n env` |
| P0-2 | Workflow 02 webhook is GET-only, no `hub.challenge` (F-04) | `workflows/02-…json` | Accept POST; answer `hub.challenge` on verification GETs; test with Meta's webhook test tool |
| P0-3 | Workflow 03 placeholder endpoint (F-08) | `workflows/03-…json` | Replace with a real Meta/Google Ads insights call, or deactivate the workflow and remove it from the "daily report" promise |
| P0-4 | Workflow 08 placeholder send endpoint (F-17) | `workflows/08-…json` | Replace with WhatsApp Cloud API / Messenger Send API, or deactivate |
| P0-5 | Zero end-to-end tests; `typeVersion: 1` everywhere (F-21) | all `workflows/*.json` | Import every workflow into a real n8n, run with pinned test data, fix version/schema mismatches; record results before claiming anything works |

### P1 — Fix before real use

| # | Finding | File(s) |
|---|---|---|
| P1-1 | 06 Slack/Telegram payloads are invalid JSON; `TELEGRAM_CHAT_ID` unused (F-12, F-13) | `workflows/06-…json` |
| P1-2 | 07 aggregation wrong: lead count always 0, one digest per row (F-15); no date filter/Limit (F-16) | `workflows/07-…json` |
| P1-3 | 08 logs the HTTP response instead of the AI draft; wrong sheet tab name (F-18, F-20) | `workflows/08-…json` |
| P1-4 | 08 "Business Hours?" IF is dead logic (F-19) | `workflows/08-…json` |
| P1-5 | 01 and 05 auto-send AI email with no human review; 05's "reply" is not threaded (F-01, F-10, F-11) | `workflows/01-…json`, `workflows/05-…json` |
| P1-6 | 02 WhatsApp node: `genericCredentialType` with no credentials object (F-06) | `workflows/02-…json` |
| P1-7 | Webhooks unauthenticated (S-1) | `workflows/01-…json`, `02-…json`, `08-…json` |
| P1-8 | No error handling anywhere (F-22) | all workflows |
| P1-9 | `n8n:latest` unpinned; no n8n healthcheck; port 5678 exposed (C-7, C-8, C-9) | `docker-compose.yml` |
| P1-10 | CI markdownlint will likely fail; CI validates syntax only ( §6.2) | `.github/workflows/ci.yml` |
| P1-11 | Docs over-claim and are stale: ROADMAP `[x]` for unimplemented steps; "6 workflows" in 3 files; SETUP-GITHUB decisions already made; wrong `$env.OPENAI_API_KEY` claim; credentials table missing 07–08; missing `Marketing Digest` tab (§5.3) | `ROADMAP.md`, `README.md`, `SETUP-GITHUB.md`, `docs/04-…md`, `docs/07-…md`, `docs/10-…md`, `HOW-TO-USE.md`, `workflows/README.md` |
| P1-12 | OpenAI output-field assumption (`$json.output || $json.message.content`) unverified in 01/04/05/07/08 (F-02) | `workflows/01,04,05,07,08-…json` |

### P2 — Nice-to-have

| # | Finding | File(s) |
|---|---|---|
| P2-1 | 04 Wait node is a dead end; no post-approval publish workflow (F-09) | `workflows/04-…json` |
| P2-2 | 06 welcome email chained behind Slack — should be parallel (F-14) | `workflows/06-…json` |
| P2-3 | 03 and 07 both email a daily report at 09:00 (F-24) | `workflows/03-…json`, `07-…json` |
| P2-4 | Tokens in URLs (S-2); no leak-response procedure (S-3); no LICENSE (S-4) | `workflows/02-…json`, `06-…json`, `docs/09-…md` |
| P2-5 | Dead config: `META_WEBHOOK_VERIFY_TOKEN`, `TELEGRAM_CHAT_ID` (C-5); unused GitHub Secrets list (C-10) | `.env.example`, `SETUP-GITHUB.md` |
| P2-6 | Backup command not runnable as written; no automated backup/restore test | `docs/self-hosting.md` |
| P2-7 | No staging, no monitoring, no cost estimate, no rollback procedure for workflows | (missing) |
| P2-8 | Small doc fixes: `open` is macOS-only; 02 template lacks `components`; 05 every-minute polling trade-off | `README.md`, `workflows/02-…json`, `workflows/05-…json` |

**Counts: 5 × P0 · 12 × P1 · 8 × P2 = 25 findings.**

---

## 10. Production deployment plan — خطة النشر للإنتاج

Do this in order. Do not skip Phase 1 — it is the gate that turns "looks right" into "proven to work".

### Phase 0 — Freeze and fix P0 (before anything is activated)
1. Fix `docker-compose.yml`: pass all workflow env vars into the n8n service (P0-1); pin `n8nio/n8n:<exact-version>` (record the version); add an n8n healthcheck; bind the port to localhost (`127.0.0.1:5678:5678`) until the reverse proxy is ready.
2. Fix workflow 02: POST webhook + `hub.challenge` verification (P0-2). Verify with Meta's webhook test tool.
3. Fix or deactivate workflows 03 and 08 (P0-3, P0-4) — a placeholder must never be Active.
4. Fix workflow 06 payloads (P1-1) and workflow 07 aggregation (P1-2) while you are in the files.
5. Add webhook header auth (P1-7) and an Error Trigger workflow (P1-8) before any public webhook goes live.

### Phase 1 — Prove it works (the release gate)
1. Install Docker + n8n (locally or on the VPS) and import **each** workflow one at a time.
2. For each workflow: connect real credentials, run **Execute Workflow** with pinned test data, and record the result (email received? Sheets row written? alert delivered?). Fix every `typeVersion`/schema mismatch (P0-5, F-21) and every output-field assumption (P1-12) found.
3. Test the Meta webhook end-to-end with a test lead (test ad account, test user) — never a real customer.
4. Run the CI workflow on GitHub and fix the markdownlint failures (add `.markdownlint.json` or reflow lines).
5. **Gate:** no workflow is marked Active until its Phase-1 test is recorded as passed. Keep the test log in the repo (e.g. `docs/TEST-LOG.md`).

### Phase 2 — Staging (VPS + HTTPS)
1. Provision the VPS (Ubuntu 22.04/24.04, 2 vCPU / 4 GB RAM), point `n8n.yourdomain.com` at it, install Docker.
2. `git clone` the repo, copy `.env.example` → `.env`, fill in **real** values, generate `N8N_ENCRYPTION_KEY` (`openssl rand -hex 32`), set `N8N_PROTOCOL=https` and `WEBHOOK_URL=https://n8n.yourdomain.com/`.
3. Set up Nginx + Let's Encrypt exactly as in `docs/self-hosting.md` §3; confirm port 5678 is **not** reachable directly.
4. Create the n8n owner account, enable every available protection, and take a backup **before** importing anything; test a restore once.

### Phase 3 — Pilot (one workflow, human in the loop)
1. Activate **workflow 01 only**, in draft mode first (replace Send with a Gmail Draft node, or route replies through the approval queue in proposal M-4).
2. Run it for 1–2 weeks on real leads; review every AI reply; keep a log of bad replies and fix the prompt.
3. Only then activate 05 (same draft-first rule), then 02, 06, 07 — one at a time, each with a week of observation.

### Phase 4 — Full activation + operations
1. Activate the remaining fixed workflows; deactivate 03/08 until their placeholders are replaced.
2. Set up monitoring: check the n8n health endpoint / Executions daily at first, then weekly; set up the Error Trigger alerts from Phase 0.
3. Schedule backups (daily Postgres dump + `n8n-data` volume, stored off-server, encrypted) and test a restore quarterly.
4. Update the stale docs found in §5.3 and correct the ROADMAP checkmarks to match reality.

### Pre-flight checklist (run before every activation)
- [ ] `.env` filled, `.env` **not** in `git status`
- [ ] Workflow imported, no red (unconnected-credential) nodes
- [ ] Test execution passed with pinned test data, result verified in Gmail/Sheets
- [ ] Env vars visible inside the container (`docker compose exec n8n env | grep …`)
- [ ] Webhook URL tested from outside (POST for 01/08, Meta verification for 02)
- [ ] Human-approval path confirmed for any AI outbound
- [ ] Backup taken; `N8N_ENCRYPTION_KEY` stored outside the server
- [ ] Team knows who watches Executions and what to do on failure

### Rollback plan
1. **Deactivate** the workflow in n8n (Active = OFF) — this stops all new executions immediately; it is always step one.
2. **Restore the previous workflow JSON** from git (`git log` / `git show <commit>:workflows/…json` → re-import).
3. **Restore data if needed:** re-import the last Postgres dump / `n8n-data` volume backup; re-create credentials if the encryption key changed (it must not change).
4. **Rotate any secret that may have leaked** (OpenAI key, Meta token, WhatsApp token, Postgres password) and update `.env` + n8n credentials.
5. **Communicate:** tell the team which workflow is off, what customers may have received, and what the manual fallback is (reply from Gmail, log in Sheets by hand) until it is fixed.

### What still needs the user (credentials / authorisation — never invented)
- A VPS + domain (or an n8n Cloud account) and the decision to self-host vs. cloud.
- Real credentials, created by the owner: Google OAuth2 (Gmail/Sheets), OpenAI API key, Meta app + page token + webhook verify token, WhatsApp Business (phone number ID + token + approved `new_lead_alert` template), Slack webhook, Telegram bot token + chat ID.
- Google Sheet IDs for all tabs, including the missing `Marketing Digest` tab.
- Authorisation to: activate each workflow for real customers (one at a time), send AI-written email/WhatsApp, and create the Meta webhook subscription.
- A decision on the LICENSE for the public repo, and on whether the repo stays Public.
- Approval to build the MOUSA AI proposals in §8 (recommended order: M-4, M-1, M-2, M-7 first).

---

## Appendix — audit method & limits

- **Files read:** all 35 (1,351 lines of Markdown, 8 JSON workflows, compose, env example, notebook, CI, templates).
- **Commands executed (all local, read-only):** `python3 -m json.tool` (8×), `yaml.safe_load` (compose), `nbformat.read/validate` + `ast.parse` (notebook), scripted node/connection/credential/env inventories, secret-pattern grep, `.env.example` shape-check (values never printed), `git ls-files` / `git log` / `git status`.
- **Not executed / not claimed:** n8n import, any workflow execution, any live API call, Docker, GitHub Actions, Meta verification.
- **Remote parity caveat:** this VM cannot reliably reach GitHub (git clone fails, API rate-limited from this IP). This audit covers the local copy, which is the content uploaded to the public repo; the upload itself was verified earlier by the device browser that performed it.
- **No existing file was modified for this audit.** The only new file is this report (`docs/AUDIT-REPORT-2026-12-06.md`).

*— End of report —*
