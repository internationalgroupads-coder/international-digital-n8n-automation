# Workflow Architecture — International Digital n8n Automation

> **Status: DESIGN / DOCUMENTATION — NOT production-ready.**
> Health score from the audit (`docs/AUDIT-REPORT-2026-12-06.md`): **48/100**.
> **0 of 9 workflows have ever been executed in n8n.** Docker is not installed
> on this VM, no live API has ever been contacted from this repo, and nothing
> here is deployed. This document describes what is **built in code**, what is
> **designed but not yet built**, and what is **blocked on credentials or
> clinic decisions**. It never claims a live, tested, or deployed system.
>
> **Branch:** `feature/tenant-separation-vip` — do not push to `main` without
> review, and do not deploy to production without explicit approval.
>
> **Conventions used in this document**
>
> | Marker | Meaning |
> |---|---|
> | `PENDING_CREDENTIAL` | Blocked until a real token / key / account is supplied. No value is invented here. |
> | `PENDING_CLINIC_APPROVAL` | Blocked until Dr Mona / the clinic confirms a fact or approves a change. |
> | `SPEC ONLY` | Designed on paper. No account, no code path, no live behaviour exists yet. |
> | `PLANNED` | Intended design, not yet implemented in this repo. |

---

## 1. Overview

This repository is the **n8n automation layer for the International Digital
Agency** (International Advertising Agency). It turns the n8n Mastery Map
(10 stages, 100 steps — see `ROADMAP.md`) into nine importable n8n workflows
that capture leads, reply with AI drafts, send daily reports, create content
with a human approval gate, and alert the team.

It is **not** a website, **not** a mobile app, and **not** a booking system.
It is the automation behind those surfaces: webhook intake, AI draft
generation, logging to Google Sheets, and team notifications.

### 1.1 What this repo contains

| Area | Contents |
|---|---|
| Workflows | 9 JSON files in `workflows/` (01–09), importable into n8n |
| Docs | Stage guides `docs/01`–`docs/10`, `docs/agency-tools.md`, `docs/04-integrations.md`, audit report, SEO prompts |
| Notebooks | `Meta_API_Tutorial.ipynb`, `notebooks/Meta_AI_Tutorial_International_Agency.ipynb` (tutorials, fictional data only) |
| Infra | `docker-compose.yml` (n8n 2.50.9 pinned + Postgres 16 + optional Redis), `.env.example` (placeholders only) |
| Validation | `scripts/validate-workflows.py` (static JSON / structure checks only — no live run) |

### 1.2 What this repo does NOT contain

- No mobile app code. No website code. No live WordPress edits.
- No real secrets: `.env` is git-ignored; `.env.example` holds placeholders
  (`REPLACE_ME`) only. OpenAI API keys live as n8n UI credentials, never in
  workflow JSON or in `docker-compose.yml`.
- No production hosting, no domain, no TLS termination configured here
  (see §13 and §14).

---

## 2. Repo / App Boundary — Read This First

The **Dr Mona Pain Care mobile app** lives in a **separate repository**
(`~/workspace/dr-mona-app`). It is a different codebase with its own
checkpoints, builds, and approval gates. **Nothing in this repo builds,
renders, or ships any app screen.**

| Master-brief item | Where it lives | Status in THIS repo |
|---|---|---|
| Home Dashboard | App repo | **In app repo** — not built here |
| Patient Dashboard | App repo | **In app repo** — not built here |
| Pain Journal | App repo | **In app repo** — not built here |
| Body Pain Map | App repo | **In app repo** — not built here |
| Booking screens | App repo | **In app repo** — not built here |
| AI assistant UI | App repo | **In app repo** — not built here |
| Messenger auto-reply (workflow 09) | **This repo** (`workflows/09-dr-mona-page-auto-reply.json`) | Built in code, never executed, `PENDING_CREDENTIAL` |
| Webhook intake (`dr-mona-messenger`) | **This repo** | Built in code, never executed, `PENDING_CREDENTIAL` |
| Conversation logging to Sheets | **This repo** | Built in code, `PENDING_CREDENTIAL` (clinic Sheet) |
| AI draft generation (general info only) | **This repo** | Built in code, `PENDING_CREDENTIAL` (OpenAI key) |
| WordPress content drafts | **This repo (docs only)** | Read-only audit done; changes are drafts only, `PENDING_CLINIC_APPROVAL` |

**Rule:** if a feature is a screen a patient taps, it belongs to the app repo.
If it is a webhook, a workflow, a log row, or an AI draft behind that screen,
it may belong here. This document never claims an app screen is built here,
and any master-brief item not listed above is **PENDING** — unmapped, not
assumed.

---

## 3. Tenant Model

Two tenants share **one** n8n instance and **one** Postgres database
(see §6). Separation is enforced **in code and credentials**, not by separate
infrastructure. That is a deliberate, documented limitation: DB-level
isolation (row-level security) is implemented in `n8n/POSTGRES_SCHEMA.sql`
(migration 001, §6.2) and verified on a throwaway local Postgres 16, but
not yet applied to any live or staging database.

| Tenant ID | Tenant | Contact / identity | Workflows |
|---|---|---|---|
| `international_agency` | International Digital Agency — International Advertising Agency | internationalgroupads@gmail.com, +201010528200, https://www.facebook.com/InternationalAdsagency | 01–08 |
| `dr_mona_mubarak` | Dr Mona Mubarak — Chronic Pain Consultant | drmonamubarak.com, WhatsApp https://wa.me/353851796263, email drmubarak@paintreatment.ie, Facebook Page https://www.facebook.com/100081085486547 | 09 only |

### 3.1 Separation rules (enforced in code — commit `a750f91`)

1. **Workflow 09 uses ONLY `DRMONA_*` env vars**
   (`DRMONA_META_PAGE_ACCESS_TOKEN`,
   `DRMONA_META_WEBHOOK_VERIFY_TOKEN`, `DRMONA_GOOGLE_SHEET_ID`) and a
   separate n8n credential named **"Google Sheets — Dr Mona"**.
2. **Workflow 09 never touches agency resources.** Its own description
   states it must never share the agency Sheet (`GOOGLE_SHEET_LEADS_ID`),
   the agency Meta token (`META_PAGE_ACCESS_TOKEN`), or the agency Google
   credential. The single occurrence of `GOOGLE_SHEET_LEADS_ID` inside
   workflow 09 is that "never share" warning in its description text — not
   a functional reference.
3. **Agency workflows (01–08) never touch Dr Mona resources.** They use
   `GOOGLE_SHEET_LEADS_ID` / `META_PAGE_ACCESS_TOKEN` and agency credentials
   only. No agency workflow reads a `DRMONA_*` variable.
4. **Shared, by design:** one Postgres DB, one n8n instance, and the
   `OPENAI_MODEL` name only (the model name is config, not a secret and not
   tenant data). The OpenAI API key itself is an n8n UI credential.
5. **No cross-tenant data flow exists:** no workflow reads another tenant's
   Sheet, token, or log. There is no shared inbox, no shared lead list, and
   no agency reply ever sent on the clinic's Page (or vice versa).

### 3.2 What tenant separation does NOT yet guarantee

- **No DB-level isolation in production yet.** Both tenants' n8n execution data lives in
  the same Postgres database. Row-level security is written in `n8n/POSTGRES_SCHEMA.sql`
  (migration 001, §6.2) and verified against a throwaway local Postgres 16, but the
  migration has NOT been applied to any live/staging database yet.
- **No per-tenant n8n users / permissions yet.** n8n access control is
  `SPEC ONLY` (§10).
- **No per-tenant audit trail in production yet.** Audit logging is
  designed for the Postgres schema (§6.2) and partially present as Sheets
  logs (§11); live monitoring is `PENDING` (§12).

---

## 4. System Components

```
                        ┌─────────────────────────────┐
                        │  Sources                    │
                        │  • Website forms (WP)       │
                        │  • Meta Lead Ads / Messenger│
                        │  • Gmail (lead emails)      │
                        │  • Schedules / manual forms │
                        └──────────────┬──────────────┘
                                       │ webhooks / triggers
                                       ▼
┌──────────────────────────────────────────────────────────────────┐
│  n8n 2.50.9 (single instance, docker-compose.yml)                │
│  • 9 workflows (01–09) — import from workflows/*.json            │
│  • Webhook triggers, Schedule triggers, Gmail trigger, Forms     │
│  • OpenAI nodes (drafts only) • IF routing • HTTP (Graph API)    │
│  • Google Sheets nodes (logging) • Gmail / Slack / Telegram      │
└──────┬───────────────────────┬───────────────────────┬───────────┘
       │                       │                       │
       ▼                       ▼                       ▼
┌─────────────┐        ┌──────────────┐        ┌──────────────┐
│ Postgres 16 │        │ Google Sheets│        │ External APIs│
│ (n8n's own  │        │ (per tenant) │        │ • Meta Graph │
│  execution  │        │ • Leads      │        │   API v21.0  │
│  store +    │        │ • Meta Leads │        │ • WhatsApp   │
│  planned    │        │ • Daily      │        │   Business   │
│  app tables │        │   Reports    │        │   Cloud API  │
│  §6         │        │ • Content    │        │ • OpenAI     │
│             │        │   Queue      │        │ • Slack /    │
│             │        │ • Dr Mona    │        │   Telegram   │
│             │        │   logs §11   │        │ • Gmail API  │
└─────────────┘        └──────────────┘        └──────────────┘
```

### 4.1 Component inventory

| Component | Technology / version | Role | Status |
|---|---|---|---|
| n8n | `n8nio/n8n:2.50.9` (pinned in `docker-compose.yml`) | Workflow engine, webhook receiver, AI orchestration | Code-ready; never run on this VM (no Docker) |
| Postgres | `postgres:16-alpine` | n8n execution store; planned app/audit tables (§6) | Defined in Compose; never started here |
| Redis | `redis:7-alpine`, profile `queue` | Optional queue mode for high volume | Disabled by default; `PLANNED` |
| Google Sheets | OAuth2 credentials in n8n UI | Lead / log / report store per tenant | `PENDING_CREDENTIAL` (Sheet IDs + OAuth) |
| Gmail | OAuth2 credential in n8n UI | Replies, alerts, daily reports | `PENDING_CREDENTIAL` |
| OpenAI | API key as n8n UI credential; model via `{{$env.OPENAI_MODEL}}` | Draft replies, summaries, content drafts | `PENDING_CREDENTIAL`; model never hardcoded |
| Meta Graph API | `https://graph.facebook.com/v21.0` | Lead retrieval, Messenger Send API, ad insights (optional) | `PENDING_CREDENTIAL` (Page tokens) |
| WhatsApp Business Cloud API | `graph.facebook.com/v21.0/<PHONE_NUMBER_ID>/messages` | Team alerts (02); clinic booking link in 09 is a `wa.me` URL, not an API send | `PENDING_CREDENTIAL` (02); template `new_lead_alert` must be pre-approved in Business Manager |
| Slack / Telegram | Webhook URL / bot token in `.env` | New-client alerts (06) | `PENDING_CREDENTIAL`; Telegram node optional |
| WordPress | drmonamubarak.com (REST API, read-only audit) | Lead-form source (01); content source (04, manual) | Read-only audit done; no live edits (§8) |
| YouTube | No workflow integration | Analytics / Shorts performance tracked manually (see §9) | No n8n node; manual only |

---

## 5. n8n Workflows (01–09)

All workflows are **inactive by default** (`active: false` or unset in JSON).
Import path: n8n → **Workflows → … → Import from File** → pick a file from
`workflows/` → connect credentials → test with **Execute Workflow** → set
**Active = ON** only after a successful test. Full per-workflow detail:
`workflows/README.md`. General post-import steps apply to every workflow.

| # | File | Tenant | Trigger | What it does | Key nodes |
|---|---|---|---|---|---|
| 01 | `01-lead-capture-auto-reply.json` | `international_agency` | Webhook `POST /webhook/new-lead` | Receives a website lead, normalises it, drafts an AI reply in the lead's language, emails it, saves to Sheets | Webhook → Edit Fields → OpenAI → Gmail → Google Sheets |
| 02 | `02-meta-lead-to-sheets-whatsapp.json` | `international_agency` | Webhook `POST` + `GET` `/webhook/meta-leads` | Fetches a new Meta Lead Ad lead via Graph API, saves to Sheets, WhatsApp-alerts the team, emails an alert | Webhook → IF → HTTP (Graph API) → Edit Fields → Sheets + HTTP (WhatsApp) → Gmail |
| 03 | `03-daily-report-to-email.json` | `international_agency` | Schedule, daily 09:00 Africa/Cairo | Reads yesterday's leads from Sheets, aggregates counts / phone+email coverage / service split, logs to `Daily Reports`, emails the team | Schedule → Sheets → Code → Edit Fields → Sheets → Gmail |
| 04 | `04-content-create-publish.json` | `international_agency` | Form (topic / platform / language / notes) | Drafts a post (caption + hashtags) with AI, queues it as `PENDING APPROVAL`, emails an approval request. **No automatic publishing — the workflow stops at Wait; a human reviews and publishes manually.** | Form → OpenAI → Sheets → Gmail → Wait |
| 05 | `05-auto-reply-leads-ai.json` | `international_agency` | Gmail Trigger (new email matching enquiry keywords) | Auto-replies to enquiry emails with an AI draft in the sender's language, logs the reply | Gmail Trigger → IF → OpenAI → Gmail → Sheets |
| 06 | `06-new-order-slack-alert.json` | `international_agency` | Form (new-client onboarding) | Saves a new client to Sheets, sends Slack + Telegram alerts, emails a welcome message | Form → Edit Fields → Sheets → HTTP (Slack) + HTTP (Telegram) → Gmail |
| 07 | `07-marketing-automation-hub.json` | `international_agency` | Schedule, daily 09:00 Africa/Cairo | Reads new leads, writes an AI daily marketing summary (count, top services, who needs follow-up), logs to `Marketing Digest`, emails the team | Schedule → Sheets → Edit Fields → OpenAI → Sheets → Gmail |
| 08 | `08-auto-reply-hub.json` | `international_agency` | Webhook `POST /webhook/incoming-message` | AI auto-reply hub for incoming WhatsApp / Messenger / website-form messages; logs the conversation. The send node is the real WhatsApp Business Cloud API; a Messenger variant (Send API) is documented as an alternative. **No medical advice in auto-replies — any medical question hands over to a human immediately.** | Webhook → IF (business hours — label only, does not block replies) → Edit Fields → OpenAI → HTTP (send) → Sheets |
| 09 | `09-dr-mona-page-auto-reply.json` | `dr_mona_mubarak` | Webhook `POST` + `GET` `/webhook/dr-mona-messenger` | Messenger auto-reply on Dr Mona's Facebook Page. Medical questions → fixed handover template + `NEEDS_HUMAN` log. General questions → OpenAI draft with general clinic info only + WhatsApp/email booking links + `AUTO_REPLY` log. **No medical advice, no diagnosis, no prescriptions, no outcome promises, no invented prices. Booking via the clinic only — no online booking exists.** | Webhook → Edit Fields → IF (medical question?) → Handover branch (template → HTTP Send → Sheets `NEEDS_HUMAN`) / General branch (OpenAI → HTTP Send → Sheets `AUTO_REPLY`) |

### 5.1 Workflow 09 detail (the only Dr Mona workflow)

- **Page:** https://www.facebook.com/100081085486547
- **Booking routes offered in replies:** WhatsApp https://wa.me/353851796263
  and email drmubarak@paintreatment.ie. Hours stated in replies: 9 AM–5 PM;
  locations Dublin (Affidea Tallaght) and Galway — both are **clinic-stated
  facts as written in the workflow description, not independently verified
  here**; hours are `PENDING_CLINIC_APPROVAL` for any change.
- **Medical-question detection:** keyword/regex check in the IF node
  (English + Arabic words for pain / diagnosis / treatment / dose /
  symptoms). Any match → handover branch only. This is a keyword heuristic,
  not a clinical classifier — a human must still review `NEEDS_HUMAN` rows.
- **Activation needs (all `PENDING_CREDENTIAL`):** Dr Mona Page Access Token,
  Meta app webhook subscription for her Page, and a clinic team member to
  answer `NEEDS_HUMAN` rows in Sheets. None of these values is invented in
  this repo.

### 5.2 Known workflow limitations (from the audit)

- Workflow 03's Meta Ads Insights node is **disabled by default**; enable only after Meta Ads env vars are supplied.
- Workflow 08's WhatsApp send requires the sender to have messaged the business first (24-hour customer-service window) unless an approved template is used.
- The audit (written when there were 8 workflows) found two workflows with placeholder endpoints that would fail on every run and one that could not physically receive Meta leads; the 5 P0 fixes in commit `f6d4418` addressed env injection, webhook verification, and real data sources — but **no workflow has been executed since, so none of this is verified by a live run**.

## 6. PostgreSQL

### 6.1 What Postgres does today (by design)

`docker-compose.yml` defines a single `postgres:16-alpine` service
(`n8n-postgres`, database `n8n` by default, volume `n8n-postgres-data`,
healthcheck `pg_isready`). n8n uses it as its **execution store**
(`DB_TYPE: postgresdb`). That is the only Postgres role that is configured
in code today.

### 6.2 App / audit schema — `n8n/POSTGRES_SCHEMA.sql` (migration 001, written on this branch)

> The schema file exists on branch `feature/tenant-separation-vip` as
> `n8n/POSTGRES_SCHEMA.sql` (migration 001, 12 tables + `schema_migrations`).
> It was verified against a throwaway local Postgres 16 instance (applied
> twice — idempotent — plus an RLS smoke test), and has **NOT** been applied
> to any live or staging database. Applying it is a deployment step that
> needs a Postgres host and owner approval.

Implemented design (`n8n/POSTGRES_SCHEMA.sql` — migration 001):

| Planned table / feature | Purpose |
|---|---|
| `tenant_id` column on every tenant-owned table | Every row belongs to exactly one tenant (`international_agency` or `dr_mona_mubarak`) |
| Row-level security (RLS) policies on `tenant_id` | A session / role can only read or write its own tenant's rows |
| Audit-log table | Append-only record of workflow actions, handover flags, and approvals |
| Conversation-log tables (mirror of Sheets logs) | Durable, queryable copy of `NEEDS_HUMAN` / `AUTO_REPLY` events |
| Content-queue / approval tables | Durable mirror of the `Content Queue` Sheets tab and its approval state |

Until that migration is reviewed and applied to a staging or production
database, **tenant isolation in production rests solely on §3.1 (separate
env vars, tokens, Sheets, and credentials)** — which is enforced in workflow
code, but is not database-enforced. That gap must be closed before any
production use involving patient or lead data.

### 6.3 Database rules

- One shared database; **no separate databases per tenant yet** (see §3.2).
- Credentials (`POSTGRES_PASSWORD`, `N8N_ENCRYPTION_KEY`, min 32 chars) come
  from `.env` only; Compose fails closed (`${VAR:?…}`) if they are missing.
- No database password, backup, or restore has been tested on this VM
  (Docker not installed) — backup/recovery is `PLANNED` (§13).

---

## 7. Webhook Architecture

Base URL is `WEBHOOK_URL` from `.env` (default `http://localhost:5678/` for
local use; production must be `https://<n8n-host>/`). n8n serves webhooks
under `/webhook/<path>`. All webhook paths below are verified against the
workflow JSON `parameters.path` / `httpMethod` fields.

| Path | Method | Workflow | Tenant | Purpose | Verification |
|---|---|---|---|---|---|
| `/webhook/new-lead` | POST | 01 | Agency | Website lead form → auto-reply + Sheets | None built in — source must be the agency's own form; add a shared secret / signature before exposing publicly (`PLANNED`) |
| `/webhook/meta-leads` | GET | 02 | Agency | Meta webhook verification (`hub.mode=subscribe`, `hub.verify_token`, `hub.challenge`) | Verify token `META_WEBHOOK_VERIFY_TOKEN` must match `.env` exactly; match → return `hub.challenge` as `text/plain`, HTTP 200; mismatch → 403 |
| `/webhook/meta-leads` | POST | 02 | Agency | Meta Lead Ads delivery | Lead payload → Graph API fetch with `META_PAGE_ACCESS_TOKEN`; signature verification via `X-Hub-Signature-256` is a **requirement, not yet implemented** — mark `PLANNED` |
| `/webhook/incoming-message` | POST | 08 | Agency | Incoming WhatsApp / Messenger / website-form message → AI draft reply | None built in — same hardening note as `new-lead` (`PLANNED`) |
| `/webhook/dr-mona-messenger` | GET | 09 | Dr Mona | Meta webhook verification, same pattern as 02 | Verify token `DRMONA_META_WEBHOOK_VERIFY_TOKEN`; match → `hub.challenge`, 200; mismatch → 403 |
| `/webhook/dr-mona-messenger` | POST | 09 | Dr Mona | Messenger message delivery from Dr Mona's Page | Page token `DRMONA_META_PAGE_ACCESS_TOKEN`; signature verification via `X-Hub-Signature-256` is a **requirement, not yet implemented** — mark `PLANNED` |

### 7.1 Verification test (before any real lead)

For each Meta path, the documented test (`TESTING.md`, `docs/04-integrations.md`):

```
GET …/webhook/meta-leads?hub.mode=subscribe&hub.verify_token=<TOKEN>&hub.challenge=TEST123
→ expect HTTP 200, body exactly TEST123
GET … (same URL, wrong token)
→ expect HTTP 403
```

Same test with `dr-mona-messenger` and `DRMONA_META_WEBHOOK_VERIFY_TOKEN`.
**This test has never been run** — no live n8n instance exists yet.

### 7.2 Webhook requirements not yet built (`PLANNED`)

- `X-Hub-Signature-256` payload signature verification on all Meta POST webhooks (both tenants).
- Idempotency: deduplicate repeated Meta deliveries before writing to Sheets or sending a reply.
- Retry / error queues: failed sends or Sheet writes must land in a visible retry queue instead of silently dropping (n8n execution logs alone are not a queue).
- Rate limiting / abuse protection on public webhook paths (`new-lead`, `incoming-message`).

---

## 8. Meta Integrations (per Tenant)

| Area | Agency (`international_agency`) | Dr Mona (`dr_mona_mubarak`) |
|---|---|---|
| Facebook Page | https://www.facebook.com/InternationalAdsagency | https://www.facebook.com/100081085486547 |
| Page Access Token | `META_PAGE_ACCESS_TOKEN` — `PENDING_CREDENTIAL` | `DRMONA_META_PAGE_ACCESS_TOKEN` — `PENDING_CREDENTIAL` |
| Webhook verify token | `META_WEBHOOK_VERIFY_TOKEN` — `PENDING_CREDENTIAL` | `DRMONA_META_WEBHOOK_VERIFY_TOKEN` — `PENDING_CREDENTIAL` |
| Ad account (insights, optional) | `META_AD_ACCOUNT_ID` — `PENDING_CREDENTIAL` | Not used — no ads workflow for this tenant |
| Webhook path | `/webhook/meta-leads` (02) | `/webhook/dr-mona-messenger` (09) |
| Graph API version | `v21.0` (both tenants) | `v21.0` |
| Lead Ads | Workflow 02 (fetch lead → Sheets → WhatsApp alert → email) | Not applicable |
| Messenger auto-reply | Workflow 08 (generic hub; Messenger variant documented) | Workflow 09 (clinic handover rules) |
| Meta app webhook subscription | Required for Lead Ads (`leadgen`) | Required for Page messages |

**Rules that apply to both tenants:** tokens come from env vars only, never
pasted into workflow JSON or the repo; the Callback URL in the Meta app must
be `https://<n8n-host>/webhook/<path>` with the verify token identical to
`.env`; the workflow must be Active before Meta's **Verify and Save** can
succeed. Common failure causes (documented in `docs/04-integrations.md`):
token mismatch between Meta and `.env`, inactive workflow, `http://` instead
of `https://` in production, forgetting to restart Compose after editing
`.env`.

**WhatsApp (agency, workflow 02):** WhatsApp Business Cloud API with
`WHATSAPP_API_TOKEN`, `WHATSAPP_PHONE_NUMBER_ID`, `WHATSAPP_TEAM_NUMBER`.
Template `new_lead_alert` must be created and approved in Business Manager
first. **WhatsApp (Dr Mona):** workflow 09 does **not** send via the
WhatsApp API — it only includes the `wa.me/353851796263` booking link in
Messenger replies. No WhatsApp template or token is needed for workflow 09.

---

## 9. WordPress Integration

- **Agency site / client sites:** WordPress is the lead-form source for
  workflow 01 (form POSTs to `/webhook/new-lead`) and a content source for
  workflow 04 (drafts prepared in n8n, published manually; Yoast SEO runs
  inside WordPress — n8n can read published posts via the REST API).
  Env: `WEBHOOK_URL` (public n8n URL). See `docs/agency-tools.md` §8.
- **Dr Mona site (drmonamubarak.com):** a **read-only audit** has been done
  (see `docs/AUDIT-REPORT-2026-12-06.md` and the SEO growth project docs
  where present). Findings include a misspelled brand name in a search
  result, an "online booking" promise with no online booking behind it, and
  stale / conflicting clinic listings — all recorded for the clinic, none
  fixed from this repo.
- **Hard rule:** **no live WordPress edits have been made from this repo and
  none are claimed.** Any change arising from the audit is a **draft only**
  and requires **clinician approval** (`PENDING_CLINIC_APPROVAL`) before
  publication. No prices, hours, services, or clinic details are invented
  in this repo.
- **YouTube integration:** there is **no YouTube node or workflow** in this
  repo. YouTube performance (Shorts views, retention, CTR) is tracked
  manually in the project's notes; any future YouTube automation (uploads,
  analytics pulls) is `PLANNED` and would need its own credentials and
  approval. Do not claim YouTube publishing is automated here.

---

## 10. Authentication & Permissions — SPEC ONLY

> **This entire section is a specification. No accounts have been created,
> no roles have been assigned in any live system, and no access has been
> granted.** The owner invitation target below is an **invitation only** —
> not a created or verified account.

### 10.1 Roles

| Role | Intended scope | Notes |
|---|---|---|
| Super Administrator | Full system: tenants, credentials, workflows, users | Smallest possible group; MFA mandatory |
| Agency Administrator | Agency tenant only (workflows 01–08, agency Sheets/tokens) | Cannot touch Dr Mona credentials, Sheet, or Page |
| Clinic Administrator | Dr Mona tenant only (workflow 09, clinic Sheet, Page token) | Cannot touch agency workflows or data |
| Clinic Staff | Read `NEEDS_HUMAN` rows, reply to patients, mark handled | No workflow editing, no credential access |
| Patient | App-repo surface only (booking enquiry via WhatsApp/email) | No access to n8n, Sheets, or this repo's systems |
| Read-only Analyst | Read reports / Sheets / execution summaries | No edits, no sends, no credential access |

### 10.2 Rules

- **Least privilege:** every role gets the minimum access its job needs;
  cross-tenant access is denied by default (§3).
- **MFA for admins:** mandatory for Super Administrator and Agency/Clinic
  Administrators (`SPEC ONLY` — not enforced anywhere yet).
- **Owner invitation:** the designated admin/owner account target is
  **the owner personal email (kept out of this public repo)** — this is an **invitation target only**,
  not a created, verified, or active account. Do not describe it as an
  existing user.
- **No hardcoded passwords or tokens:** secrets live in `.env` (git-ignored)
  or a secret manager / n8n credentials only. `.env.example` is placeholders.
- **No shared credentials across tenants:** see §3.1. A credential created
  for one tenant must never be reused for the other.
- **Approval gate:** workflow 04 (content) always stops for human approval
  before any publish; workflow 09 always hands medical questions to a
  human. No auto-publish and no auto-medical-advice path exists by design.

---

## 11. AI Services & Guardrails

### 11.1 Services

| Item | Rule |
|---|---|
| Provider | OpenAI, via the n8n OpenAI node; API key is an n8n UI credential (`PENDING_CREDENTIAL`) |
| Model | **Never hardcoded.** Read from `{{$env.OPENAI_MODEL}}`; change it by editing one line in `.env`. No model name is promised in this document — use whatever the account's dashboard lists as current. |
| Used by | Workflows 01, 04, 05, 07, 08, 09 (drafts / summaries only) |
| Input data | Lead / message text and approved clinic or agency info only. No patient health records are fed to AI from this repo. |

### 11.2 Guardrails (apply to every AI node)

1. **AI drafts; humans decide.** AI prepares a reply, summary, or content
   draft. Nothing publishes or sends medical content without a human in the
   loop (workflow 04 stops at Wait; workflow 09 hands over).
2. **No medical advice, ever, in any auto-reply.** No diagnosis, no
   treatment recommendation, no dose, no prescription, no outcome promise.
   Medical questions → fixed handover template + `NEEDS_HUMAN` (workflow
   09) or immediate human handover (workflow 08).
3. **No invented facts.** No invented prices, availability, results, clinic
   details, or credentials. AI drafts use approved content only; booking is
   always "via the clinic" (WhatsApp / email / phone).
4. **Language:** drafts are written in the sender's language (workflows 01,
   05, 08, 09).
5. **Logging:** every AI draft that is sent is logged with its flag
   (`AUTO_REPLY` / `NEEDS_HUMAN` in workflow 09; conversation log in 08;
   `Email Replies` tab in 01/05) so a human can audit what was said.
6. **No patient data in URLs:** booking links (`wa.me/...`) carry a generic
   enquiry greeting only — never health details.

---

## 12. Monitoring & Error Handling

### 12.1 What exists today (designed / partially present)

| Mechanism | Coverage | Status |
|---|---|---|
| n8n execution logs | Every workflow run, node by node, in the n8n UI (`Executions`) | Available once n8n runs — **never run yet** |
| Google Sheets logs | `Leads`, `Meta Leads`, `Email Replies`, `Clients`, `Daily Reports`, `Content Queue`, `Marketing Digest`, Dr Mona conversation log (`AUTO_REPLY` / `NEEDS_HUMAN`) | Schema defined in `workflows/README.md`; sheets themselves `PENDING_CREDENTIAL` |
| Audit logs (Postgres) | Append-only action / handover / approval record | Schema written (§6.2); not applied to a live DB yet |
| Static validation | `scripts/validate-workflows.py` (JSON validity, node/connection structure, credential/env inventory) | Present; static checks only, no live execution |
| Audit report | `docs/AUDIT-REPORT-2026-12-06.md` (health 48/100, P0–P2 register) | Done 2026-12-06; findings still open |

### 12.2 What is PENDING (live monitoring)

- **Live monitoring: `PENDING`.** No uptime check, no alerting, no dashboard exists for n8n, Postgres, or any workflow. n8n's `/healthz` is wired as a Docker healthcheck in Compose, but no external monitor watches it.
- **Error handling: designed, not proven.** Workflows have no dedicated error branches; failures surface only as failed n8n executions. Retry / error queues are a requirement (§7.2), not an implementation.
- **Human follow-up loop:** `NEEDS_HUMAN` rows in the Dr Mona Sheet are the de-facto alert for medical handovers — but nobody is assigned to watch them until the clinic confirms staffing (`PENDING_CLINIC_APPROVAL`).
- **Review cadence (intended):** check n8n `Executions` weekly after first activation; review Sheets logs daily while a workflow is new; re-run the audit after the first end-to-end test.

---

## 13. Backup & Recovery — PLANNED

| Item | Design | Status |
|---|---|---|
| Postgres volume | `n8n-postgres-data` (Docker volume) | Defined in Compose; never backed up or restore-tested |
| n8n data volume | `n8n-data` (`/home/node/.n8n` — workflows, credentials) | Defined in Compose; never backed up |
| Workflow JSON | Versioned in git (`workflows/*.json`) — re-importable | **This is the only backup that exists today** |
| `.env` / secrets | Must be backed up separately, encrypted, off-repo | `PLANNED` — never store in git |
| Google Sheets logs | Google's own version history | Relies on Google; no export routine defined |
| Restore test | Restore Postgres + n8n volumes on a staging host and re-import workflows | **Never tested** — Docker not installed on this VM |
| RPO / RTO | Not defined | `PENDING` — to be set with the agency before production |

**Rule:** no production deployment until a backup exists and a restore has
been demonstrated on staging (§14).

---

## 14. Deployment Readiness

### 14.1 Honest readiness statement

- **Health: 48/100 — NOT production-ready** (audit, 2026-12-06).
- **0 of 9 workflows ever executed in n8n.** No end-to-end test, no staging
  environment, no live API contact.
- **Docker not installed on this VM** — the documented `docker compose up`
  path has never been run here.
- **Staging first, always.** The first live run of any workflow happens on
  staging (or a local Docker host), with test data only, before anything
  touches a real Page, Sheet, or inbox.

### 14.2 Deployment sequence (required order)

1. **Branch discipline:** work on a feature branch (current:
   `feature/tenant-separation-vip`). No direct push to `main`; merge only
   after review. No commit in this task; no push performed here.
2. **Secrets:** create `.env` from `.env.example` on the target host only; fill real values; never commit `.env`. Create n8n credentials in the UI (Gmail, Sheets ×2 tenants, OpenAI). Record `N8N_ENCRYPTION_KEY` (≥32 chars) safely — it cannot be changed later without losing stored credentials.
3. **Staging up:** `docker compose up -d` on a staging host; confirm `http://<host>:5678/healthz` and the Postgres healthcheck pass.
4. **Import + test (one workflow at a time):** import, connect credentials, run **Execute Workflow** with test data, verify Sheets rows / emails / alerts, then run the Meta verification test (§7.1) for 02 and 09.
5. **Activate gradually:** workflow 02's GET verification before any real lead; workflow 09 only after the clinic confirms who answers `NEEDS_HUMAN` rows.
6. **Production deploy:** only with explicit approval, a named change list, a backup (§13), and a rollback plan (stop workflows, restore volumes / re-import prior JSON from git).
7. **Never in this repo's history:** no production deploy has happened, and
   none is claimed in this document.

### 14.3 What "done" looks like (acceptance checklist)

- [ ] Docker host running n8n 2.50.9 + Postgres 16, healthchecks green
- [ ] All 9 workflows imported, credentials connected, test executions green
- [ ] Meta verification tests pass for 02 and 09; signature verification implemented (§7.2)
- [x] `n8n/POSTGRES_SCHEMA.sql` written, RLS verified on throwaway Postgres 16; [ ] applied to a staging DB
- [ ] Backup taken and restore demonstrated on staging
- [ ] Clinic confirms `NEEDS_HUMAN` staffing and all clinic facts (hours, locations, booking routes)
- [ ] Monitoring / alerting live; weekly execution review scheduled
- [ ] Audit re-run; health score above the production threshold set by the agency

---

## 15. Open Blockers

| # | Blocker | Owner / status |
|---|---|---|
| B1 | No real credentials anywhere: Meta Page tokens (both tenants), webhook verify tokens, Google Sheets IDs + OAuth, OpenAI key, WhatsApp tokens, Slack/Telegram | `PENDING_CREDENTIAL` — user must supply; nothing invented |
| B2 | Migration 001 written and verified on throwaway Postgres 16, but NOT applied to any live/staging database yet | `PENDING` — needs a Postgres host + owner approval to apply |
| B3 | 0/9 workflows executed; no staging host; Docker not installed on this VM | `PENDING` — needs a Docker host + first end-to-end test |
| B4 | `X-Hub-Signature-256` verification, idempotency, retry/error queues not implemented | `PLANNED` (§7.2) |
| B5 | No live monitoring / alerting; no backup or restore test | `PENDING` (§12, §13) |
| B6 | Clinic confirmations outstanding: hours, locations, booking routes, who answers `NEEDS_HUMAN`, approval of any WordPress change | `PENDING_CLINIC_APPROVAL` |
| B7 | WordPress findings from the read-only audit unfixed (brand misspelling in search results, "online booking" promise, stale clinic listings) | `PENDING_CLINIC_APPROVAL` — drafts only, no live edits |
| B8 | No accounts / roles created; owner invitation to the owner personal email (kept out of this public repo) is an invitation only | `SPEC ONLY` (§10) |
| B9 | YouTube has no automation in this repo; performance tracking is manual | `PLANNED` — separate credentials + approval if ever built |
| B10 | Workflow 03's Meta Insights node disabled; TikTok / Snapchat / GA4 / Google Ads integrations are placeholders in docs only | `PENDING_CREDENTIAL` — fill only the accounts actually connected |

---

## Appendix A — File Map

| Path | What it is |
|---|---|
| `README.md` | Project overview, quick start, workflow table, safety rules |
| `ROADMAP.md` | n8n Mastery Map 1–100 checklist |
| `HOW-TO-USE.md` | Beginner guide (Arabic, step by step) |
| `TESTING.md` | Test procedures, incl. Meta verification test |
| `docker-compose.yml` | n8n 2.50.9 + Postgres 16 (+ optional Redis queue profile) |
| `.env.example` | Placeholder env vars for both tenants (never commit real `.env`) |
| `workflows/01`–`09*.json` | The nine workflows (see §5) |
| `workflows/README.md` | Per-workflow detail: triggers, nodes, setup, tests |
| `docs/01`–`10-*.md` | Stage guides for the Mastery Map |
| `docs/04-integrations.md` | Integrations + Meta webhook verification (workflow 02 pattern) |
| `docs/agency-tools.md` | Every agency tool, its n8n connection, and its workflows |
| `docs/11-automation-academy.md` | Team teaching guide |
| `docs/AUDIT-REPORT-2026-12-06.md` | Full audit: health 48/100, P0–P2 register |
| `docs/best-tools.md` | Best global tools incl. clinic use cases |
| `scripts/validate-workflows.py` | Static workflow validation (no live run) |
| `n8n/POSTGRES_SCHEMA.sql` | Migration 001 (12 tables + RLS), verified on throwaway Postgres 16, not applied to any live DB (§6.2) |
| `Meta_API_Tutorial.ipynb`, `notebooks/` | Meta API + Meta AI tutorials (fictional data only) |

## Appendix B — Environment Variable Reference

All values are placeholders in `.env.example`. Real values are
`PENDING_CREDENTIAL` unless stated.

| Variable | Tenant / use |
|---|---|
| `N8N_HOST`, `N8N_PORT`, `N8N_PROTOCOL`, `WEBHOOK_URL`, `GENERIC_TIMEZONE`, `TZ` | n8n core |
| `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB` | Postgres |
| `N8N_ENCRYPTION_KEY` | n8n credential encryption (≥32 chars) |
| `OPENAI_API_KEY`, `OPENAI_MODEL` | OpenAI (model via env, never hardcoded) |
| `GOOGLE_SHEET_LEADS_ID`, `GOOGLE_SHEET_REPORT_ID`, `GOOGLE_SHEET_CONTENT_ID` | Agency Sheets |
| `AGENCY_EMAIL`, `AGENCY_PHONE`, `TEAM_ALERT_EMAIL` | Agency contact |
| `META_WEBHOOK_VERIFY_TOKEN`, `META_PAGE_ACCESS_TOKEN`, `META_AD_ACCOUNT_ID` | Agency Meta |
| `DRMONA_META_PAGE_ACCESS_TOKEN`, `DRMONA_META_WEBHOOK_VERIFY_TOKEN`, `DRMONA_GOOGLE_SHEET_ID` | Dr Mona only — never reuse agency values |
| `WHATSAPP_API_TOKEN`, `WHATSAPP_PHONE_NUMBER_ID`, `WHATSAPP_TEAM_NUMBER` | Agency WhatsApp alerts (02) |
| `SLACK_WEBHOOK_URL`, `TELEGRAM_BOT_TOKEN`, `TELEGRAM_CHAT_ID` | Alerts (06) |
| `TIKTOK_ACCESS_TOKEN`, `TIKTOK_ADVERTISER_ID`, `SNAPCHAT_ACCESS_TOKEN`, `SNAPCHAT_AD_ACCOUNT_ID`, `GA4_PROPERTY_ID`, `GOOGLE_ADS_CUSTOMER_ID` | Optional, commented out in `.env.example` — fill only if connected |

---

*Document scope: this repo only. App screens live in `~/workspace/dr-mona-app`.
Nothing here is deployed, live, or tested against a real API. Health 48/100 —
see `docs/AUDIT-REPORT-2026-12-06.md`.*
