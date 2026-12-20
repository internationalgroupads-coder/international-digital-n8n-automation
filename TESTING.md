# TESTING.md — How to prove the workflows work (manual test plan)

> **Honest status (2026-12-07): workflows have now executed on a local n8n 2.50.7
> test instance — see §5 and docs/RUNTIME-TEST-2026-12-07.md.** Workflow 02's
> Meta verification GET and POST header auth PASS; workflow 09's verification
> GET PASSES; the other workflows are PARTIAL — each stops at its first live-API
> call with dummy test credentials, as expected. The audit
> (docs/AUDIT-REPORT-2026-12-06.md) proved JSON validity, YAML validity,
> secret hygiene and connection integrity — nothing about runtime behaviour.
> The 5 P0 code fixes are now partly proven at runtime (02 verification +
> POST auth); the rest remain unproven until they run with real test
> credentials. Do not mark any workflow "tested" until its row in the test
> log (§5) says PASS with a date and a witness.

## 0. Prerequisites (do once)

1. Docker + Docker Compose installed on the VPS or your machine.
2. This repo cloned; `.env` created from `.env.example` and filled with **test**
   values first (test Google Sheet, test Gmail account, test Meta app — never
   production credentials for the first run).
3. Generate the encryption key: `openssl rand -hex 32` → `N8N_ENCRYPTION_KEY`.
4. Start the stack and prove the env vars reach n8n (P0-1 regression check):
   ```bash
   docker compose up -d
   docker compose exec n8n env | grep -E 'OPENAI_MODEL|GOOGLE_SHEET_LEADS_ID|META_WEBHOOK_VERIFY_TOKEN|WHATSAPP_API_TOKEN'
   curl -s http://localhost:5678/healthz   # expect: {"status":"ok"}
   ```
   If a variable is missing from the `env` output, stop — the compose
   `environment:` block is the problem, not the workflow.
5. Open n8n (`http://localhost:5678`), create the owner account, and create
   the credentials in the UI: Google Sheets OAuth2, Gmail OAuth2, OpenAI API key.

## 1. Import test (every workflow, one at a time)

For each `workflows/*.json`, in n8n: **Workflows → … → Import from File**,
then check:

- [ ] The workflow opens with **no red (unconnected-credential) nodes**.
- [ ] Every node shows its expected parameters (no "unknown parameter" warnings).
- [ ] **typeVersion check (P0-5):** most nodes declare `typeVersion: 1`.
  HTTP Request nodes are 4.5 and formTrigger nodes are 2 since PR #4 (Dec 2026) —
  bumped only after live-testing proof on n8n 2.50.7 (see
  docs/RUNTIME-TEST-2026-12-07.md: the v1 implementations ignore the v2+ parameter
  names the files use). n8n preserves the declared version on import — v1 nodes still run, but n8n
  may show an "update available" notice on a node. If it does, use n8n's own
  **Update node** button in the UI and re-test that workflow; **never**
  hand-edit `typeVersion` in the JSON without live proof on the test instance
  first. Verified from the live n8n source
  (master, n8n 2.50.7 era) the current default versions are: Webhook 2.3,
  Wait 1.2, IF 2.4, HTTP Request 4.5, Set (Edit Fields) 3.5 — but upgrading
  requires parameter restructuring (IF v2 uses a different conditions format,
  Set v3 uses `assignments` instead of `values`, Webhook v2 drops the
  `options.responseData` property these files use), so a blind version bump
  would break the workflows. Record here which nodes n8n flags, and what
  the UI migration did.
- [ ] Run **Execute Workflow** with the pinned test data in §2 and confirm
  the expected result in §3. Record PASS/FAIL in the test log (§5).

## 2. Pinned test data (use exactly this — never a real customer)

| Item | Value |
|---|---|
| Test lead | Name `Test Lead`, phone `+201000000000`, email `test@example.org`, service `Google Ads`, message `Hello, I would like a quote` |
| Test Meta lead | A test lead from a Meta **test** Lead Ad / the Meta webhook test tool (test ad account, test user) |
| Test email | From `test@example.org`, subject `I need help with Google Ads`, body `Hello, please send me prices` |
| Test message (08) | WhatsApp test message from your own test number: `Hello, what are your services?` |
| Test sheet | A dedicated test spreadsheet with tabs `Leads`, `Meta Leads`, `Email Replies`, `Clients`, `Daily Reports`, `Content Queue`, `Marketing Digest` |

## 3. Expected results per workflow

| # | Workflow | Run it by | Expected result (all must be true) |
|---|---|---|---|
| 01 | Lead Capture & Auto-Reply | POST test lead JSON to `/webhook/new-lead` | Test email received at `test@example.org`; one row in `Leads` with the test data; execution green |
| 02 | Meta Lead Ads | (a) GET `…/webhook/meta-leads?hub.mode=subscribe&hub.verify_token=<META_WEBHOOK_VERIFY_TOKEN>&hub.challenge=TEST123` → expect HTTP 200 with body `TEST123`. (b) Same GET with a **wrong** token → expect HTTP 403. (c) POST a Meta test lead event → row in `Meta Leads`, WhatsApp template message to the team number, Gmail alert | All three checks pass |
| 03 | Daily Business Report | Execute Workflow (or wait for 09:00) with ≥1 test lead dated yesterday in `Leads` | Gmail report lists the correct yesterday count (not 0 when a lead exists); one row in `Daily Reports`; the disabled Meta insights node stays disabled and unconnected |
| 04 | Content Create & Publish | Submit the form (Topic `Test topic`, Platform `LinkedIn`) | Draft row in `Content Queue` with status `PENDING APPROVAL`; approval email received; execution stops at Wait — **nothing is published** |
| 05 | AI Auto-Reply to Lead Emails | Send the test email to the test inbox | AI reply received (or draft created, if running draft-only); row in the log sheet; no reply to the agency's own address |
| 06 | New Client Onboarding Alert | Submit the form (Client `Test Client`) | Row in `Clients`; Slack message delivered; Telegram message delivered; welcome email received |
| 07 | Marketing Automation Hub | Execute Workflow with test leads in `Leads` | Exactly **one** digest email (not one per lead); lead count in the email matches the sheet; row in `Marketing Digest` |
| 08 | Auto-Reply Hub | POST the test WhatsApp message to `/webhook/incoming-message` | WhatsApp reply received on the test number; logged row contains the **AI draft text** in the `reply` column (not an API response); no medical advice in the reply |

## 4. Regression checks after any workflow edit

```bash
python3 scripts/validate-workflows.py   # must print VALIDATION PASSED
python3 -m json.tool workflows/<edited-file>.json > /dev/null
```

## 5. Test log (fill in — this table is the release gate)

Live-test instance: local n8n 2.50.7 via npm (no Docker on the test VM),
SQLite, throwaway test-only env values, no real credentials. Full evidence:
docs/RUNTIME-TEST-2026-12-07.md (summarises both test phases, bugs B1–B14,
and the PR #4 re-verification).

| Date | Workflow | Tester | Result | Notes |
|---|---|---|---|---|
| 2026-12-07 | 01 | live test | PARTIAL | Webhook auth 403/403/200 ✓; execution failed at OpenAI (300 s timeout, flaky `api.openai.com` from the test VM); Set/Gmail/Sheets never reached. |
| 2026-12-07 | 02 (verification GET) | live test | PASS | Correct token → 200 + `TEST123`; wrong/no token → 403. Re-tested on the PR #4 branch versions — still PASS. |
| 2026-12-07 | 02 (lead POST) | live test | PARTIAL | Header auth 403/403/200 ✓; B14 found here during PR #4 verification (boolean IF with only `value1` compares to default `value2: false` — real lead routed FALSE; masked in phase 1 by B10) — fixed with `value2: true`, isolation test PASS (real entry → TRUE, absent entry → FALSE). After the fix the execution reaches the Fetch node with the correct URL (`graph.facebook.com/v21.0/TESTLEAD1`, echo-proven) but the VM egress proxy stalls the Meta call (300 s timeout, "connection aborted") — environment blocker, not a repo bug; re-test on a host with normal Meta connectivity. 02 WhatsApp Notify nested template literal echo-proven (correct serialised body). |
| 2026-12-07 | 03 | live test | PARTIAL | Published OK; failed at Sheets Read Leads (RS256 dummy-key error, expected); Code aggregation isolation test PASS (4 rows → 1 item, exact expected output). |
| 2026-12-07 | 04 | live test | PARTIAL | Form GET 200 ✓, multipart POST 200 ✓; failed at OpenAI 401 (dummy key); B14 fix to the two approval IFs (`value2: true`) proven by isolation test (APPROVED → TRUE; PENDING/REJECTED → FALSE then TRUE of the second IF); post-OpenAI chain (Sheets queue, Gmail approval, 24 h Wait, approval re-read, log) still untested. |
| 2026-12-07 | 05 | live test | PARTIAL | Gmail trigger fails at the trigger itself (dummy OAuth creds cannot sign, expected); isolation test PASS both branches — lead sender → OpenAI reached (401 dummy key); internal sender → IF FALSE, execution SUCCESS, OpenAI never ran (anti-loop filter works). |
| 2026-12-07 | 06 | live test | PARTIAL | Form GET 200 ✓, multipart POST 200 ✓; failed at Sheets Save Client (RS256 dummy-key error, expected); Slack/Telegram/Gmail never reached. |
| 2026-12-07 | 07 | live test | PARTIAL | Published OK after the B8 fix; failed at Sheets Read New Leads (RS256 dummy-key error, expected); Code aggregation isolation test PASS (4 rows → 1 item, Cairo-date conversion correct). |
| 2026-12-07 | 08 | live test | PARTIAL | Webhook auth 403/403/200 ✓; IF Business Hours + Set OK (fields extracted from `$json.body`, B10 proven); failed at OpenAI 401 (dummy key); Code-built WhatsApp body echo-proven with a quoted AI draft (quotes correctly escaped); WhatsApp HTTP + Sheets never reached with a real call. |
| 2026-12-07 | 09 (verification GET) | live test | PASS | Correct token → 200 + `TEST123`; wrong/no token → 403 `Forbidden` (after the B6 fix). Re-tested on the PR #4 branch versions — still PASS. |
| 2026-12-07 | 09 (message POST) | live test | PARTIAL | Medical branch re-tested on the PR #4 branch copy: webhook → Set → IF TRUE → Handover HTTP ✓ (echo-proven, exact fixed template) → Sheets RS256 error (expected); non-medical branch: IF FALSE → OpenAI 401 (dummy key, expected). Messenger Code-built body echo-proven with a quoted AI draft. Sheets log nodes never reached with a successful upstream call. |
| — | 00 | — | NOT RUN | Error watchdog not exercised — no workflow failed in a way that triggers it. |

**Gate:** a workflow may be set Active only after its row says PASS. Workflows
03 and 08 were FAIL as written before the P0 fixes; their rows must be
re-tested from scratch after the fixes, not carried over from any earlier run.

**Execution-history hygiene:** stored execution data retains the
`x-webhook-secret` header value sent to a webhook (observed on the test
instance). In production the real `WEBHOOK_SECRET` would persist in execution
history — consider disabling execution-data retention or pruning it for
webhook workflows.

## 6. What is NOT tested here

- Live Meta/Google Ads spend or insights (the optional branch in 03 needs
  real Ads credentials and a test ad account first).
- WhatsApp template approval (`new_lead_alert` must exist in Business Manager).
- Load, uptime, backup restore, and the GitHub Actions CI run (see the audit
  §6.2 — markdownlint will likely fail on first run; fix the config then).
- Any workflow with real customer data — the pilot rules in the audit §10
  Phase 3 apply (one workflow at a time, draft-first, 1–2 weeks of review).
