# Runtime testing on live n8n — 2026-12-07

First time any workflow in this repo executed in real n8n. Two test phases,
both on a throwaway local instance: **n8n 2.50.7 via npm** (no Docker on the
test VM), SQLite, test-only env values, **no real credentials**. Server:
`http://localhost:5678`. Repo files were never edited during testing — all
fixes were proven on test copies first, then applied to the repo as PR #4.

## What passed

| Check | Result |
|---|---|
| Import all 10 workflows (one by one via CLI) | PASS — 10/10 |
| 02 GET verification: correct token | PASS — HTTP 200, body `TEST123` |
| 02 GET verification: wrong / no token | PASS — HTTP 403 `Verification failed` |
| 02 POST webhook: no / wrong header | PASS — HTTP 403 `Authorization data is wrong!` |
| 02 POST webhook: correct header | PASS — HTTP 200, execution reached the Meta Graph API call |
| 09 GET verification: correct token | PASS — HTTP 200, body `TEST123` (after the B6 fix) |
| 09 GET verification: wrong / no token | PASS — HTTP 403 `Forbidden` |
| 08 POST webhook auth (403/403/200) | PASS |
| 01 POST webhook auth (403/403/200) | PASS |
| 04 form GET 200 + multipart POST 200 | PASS |
| 06 form GET 200 + multipart POST 200 | PASS |
| 03 Code aggregation (isolation test) | PASS — 4 rows → 1 item, exact expected output |
| 07 Code aggregation (isolation test) | PASS — 4 rows → 1 item, Cairo-date conversion correct |
| 05 anti-loop filter (isolation test) | PASS — lead sender → OpenAI reached; internal sender → IF FALSE, execution SUCCESS, OpenAI never ran |
| 09 medical branch HTTP send (echo server) | PASS — POST + Bearer header + fully resolved body |
| 09 non-medical branch routing | PASS — IF FALSE, no regex crash, OpenAI reached |

Every other workflow is **PARTIAL**: it stops at its first live-API call with
dummy test credentials (OpenAI 401, Sheets RS256 dummy-key error, Gmail
"unable to sign without access token"). That is expected by design — those
calls cannot succeed without real test credentials. No workflow failed on a
repo-logic error except via the bugs below.

## Bugs found and fixed in PR #4 (B1–B14)

As written, the repo files **could not run on n8n 2.50.7**: workflows failed
activation validation or crashed at runtime. Root cause pattern: the JSONs
were written with v2 parameter names while declaring `typeVersion: 1`.

| Bug | Scope | Symptom | Fix |
|---|---|---|---|
| B1 | All 14 Sheets nodes | Publish fails: `Missing or invalid required parameters: sheetId` | `documentId` → `sheetId` (v1 param) |
| B2 | 5 webhook nodes + 2 formTrigger nodes | Webhooks 404 despite active workflow — n8n registers an unreachable namespaced path | Add UUID `webhookId` (09 GET keeps its existing id) |
| B3 | 02 verification IF | Crash: `compareOperationFunctions[compareData.operation] is not a function` | `equals` → `equal` (v1 op) |
| B4 | 02 Hub Challenge Respond | Crash: `options.responseHeaders.entries is not iterable` | `responseHeaders.parameters` → `entries` |
| B5 | docker-compose / .env | Every `$env` read fails: `access to env vars denied` ($env is blocked by default in 2.50.7) | Add `N8N_BLOCK_ENV_ACCESS_IN_NODE=false` |
| B6 | 09 verification IF | v2 conditions format with typeVersion 1 → always TRUE → `hub.challenge` returned to anyone (verification bypass, security) | Rewrite in v1 string-conditions format with `equal` |
| B7 | All 14 Sheets nodes | Credential type `googleSheetsOAuth2` does not exist in 2.50.7; v1 node needs `googleApi` (service account) | Credential key → `googleApi`, name hint says "service account". Minimal v1 fix by decision — nodes NOT upgraded to v2 |
| B8 | All 6 OpenAI nodes | Publish fails: `Missing or invalid required parameters: modelId` | `model` → `modelId {mode: id, value: $env.OPENAI_MODEL}` + `resource: text` + `operation: message` |
| B9 | All 9 HTTP nodes | v1 ignores the v2+ param names the files use — requests went out as GET with no headers/body | typeVersion 1 → 4.5; `sendBody: true` (08, 09 ×2); `specifyBody: keypair` (02 WhatsApp Notify); 09 Handover `jsonBody` rewritten to template form (proven via echo server); 08 WhatsApp and 09 Messenger build the body in a new upstream Code node and send `jsonBody = $json.body` (object passthrough, so a `"` inside an AI draft can never break JSON parsing) |
| B10 | First node after each webhook (01, 02, 08, 09) | Webhook payload nests under `$json.body`, so `$json.name` etc. resolved `undefined` and fields were silently emptied | Prefix `$json.body` (GET verification branches using `$json.query` untouched; form/Gmail triggers untouched) |
| B11 | FormTrigger nodes (04, 06) | Publish fails: `Missing or invalid required parameters: path` | Add `path` (`new-content-request` / `new-client-onboarding`) |
| B12 | FormTrigger nodes (04, 06) | v1 cannot serve production forms on 2.50.7 (GET `/form/...` → 404) | typeVersion 1 → 2 (+ `path` + `webhookId`) |
| B13 | 09 Medical Question? IF | Crash on every message: `(?i)` is invalid in JavaScript RegExp | Remove `(?i)`; value1 is now `$json.message.toLowerCase()` (the upstream Set guarantees a string via `''` fallback) |
| B14 | 02 Real Lead? IF + 04 Approved? / Still Pending or Rejected? IFs | **Found during PR #4 verification, not in phases 1/2.** A v1 boolean IF condition with only `value1` compares against the default `value2: false`, so a TRUE expression routes FALSE — the IF is inverted. In phase 1 it was masked by B10 (`$json.entry` was always `undefined`, so the condition was always FALSE == FALSE == TRUE). After the B10 fix, a real lead routed FALSE and the 02 execution stopped at the IF. 04's two IFs had the same shape (an APPROVED row would have routed "not approved"). | Add `"value2": true` to all three boolean conditions — the pattern 08 "IF — Business Hours?" already used correctly. Proven by an isolation test (exact IF copies): APPROVED → TRUE, PENDING/REJECTED → FALSE→TRUE of the second IF; real lead entry → TRUE, absent entry → FALSE |

## PR #4 verification (2026-12-07, branch files re-imported and re-tested)

The branch versions of 01, 02, 04, 08, 09 were imported onto the test
instance (credential IDs injected in test copies only — repo files keep
`id: null`) and **all 5 published with no validation errors** — the B1/B8/B11
activation gates pass on the branch files.

| Check | Result |
|---|---|
| 02 GET verification (correct / wrong token) | PASS — 200 + `TEST123` / 403, re-tested after the B14 fix |
| 09 GET verification (correct / wrong token) | PASS — 200 + `TEST123` / 403, re-tested on the fresh server after the B14 fix |
| 02 POST header auth (no / wrong / correct) | PASS — 403 / 403 / 200 |
| 01 POST header auth + 08 POST header auth | PASS — 403 / 200; Sets extracted fields from `$json.body` correctly (B10 proven in the live flow: 01 Set output has name/email/phone/service/message; 08 Set output has sender/channel/message, `business_hours: false` at 21:16 Cairo) |
| 04 form GET + multipart POST | PASS — GET 200, POST 200 `{"status":200}`; execution reached OpenAI (401 dummy key) |
| 02 IF routing (B14) | PASS — isolation test with the exact branch IF copy: real entry → TRUE, absent entry → FALSE |
| 04 IF routing (B14) | PASS — isolation test with the exact branch IF copies: APPROVED → TRUE; PENDING/REJECTED → FALSE then TRUE of the second IF |
| 02 Fetch URL resolution (B10) | PASS — echo-server test with the exact branch Fetch node and the expression URL: request hit `/echo/TESTLEAD1` with the Bearer header — `leadgen_id` resolves, not empty |
| 02 WhatsApp Notify nested template literal | PASS — echo-server test with the exact branch node: body `{"messaging_product":"whatsapp","to":"<TEAM_NUMBER>","type":"template","template":{"name":"new_lead_alert","language":{"code":"en"},"components":[]}}` — the nested object literal serialises correctly; no Code-built body needed |
| 08 Code-built WhatsApp body | PASS — echo-server test with the exact branch Code + HTTP nodes and a fake AI draft containing `"quotes"`: body `{"messaging_product":"whatsapp","recipient_type":"individual","to":"TESTSENDER08","type":"text","text":{"preview_url":false,"body":"Hello! Thanks for messaging. Our \"Google Ads\" service starts soon — ask us anything."}}` — quotes correctly escaped |
| 09 Messenger Code-built body | PASS — echo-server test with the exact branch Code + HTTP nodes and a fake AI draft containing `"quotes"`: body `{"recipient":{"id":"TESTSENDER456"},"message":{"text":"Our clinic hours are 9 AM–5 PM. We offer \"chronic pain\" care in Dublin and Galway.\n\nBook via WhatsApp: https://wa.me/353851796263 • Email: drmubarak@paintreatment.ie"}}` — quotes correctly escaped, booking footer appended |
| 09 medical branch (B9 + B13, branch copy) | PASS — POST "What is the treatment for back pain?" → Handover HTTP hit the echo server with the exact fixed template (recipient TESTSENDER456, WhatsApp + email + hours); execution then failed at Sheets Log Handover (RS256 dummy-key error, expected) |
| 09 non-medical branch | PARTIAL — IF FALSE → OpenAI 401 (dummy key, expected) |

**Environment blocker (not a repo bug):** the final hop from n8n's HTTP
client to `graph.facebook.com` stalls on this test VM. Three executions of
the exact branch Fetch node (02 POST flow, isolated Fetch throwaway, static-URL
throwaway) each ran 300 s and failed `NodeApiError: The connection was
aborted, perhaps the server is offline` — the request URI was correct
(`https://graph.facebook.com/v21.0/TESTLEAD1`, Bearer header set). Direct
`curl` from the same VM reaches Meta in ~0.5 s (HTTP 400 for the fake token),
and n8n's OpenAI calls work fine from the same server, so the stall is
specific to the VM egress-proxy path to `graph.facebook.com` from n8n's HTTP
client (it worked in phase 1, earlier the same day, and broke ~19:18 EET).
The node, URL, header and routing are all proven above; only the network
path to Meta is unproven in this environment. Re-test the 02 POST flow on a
host with normal Meta connectivity before calling it PASS end-to-end.

**Correction to phase 1:** the phase-1 note "Meta 400 for fake lead/token" was
wrong. The webhook output nests the payload under `$json.body`, so
`$json.entry[0]...` resolved empty and the Graph call went out with an empty
`leadgen_id` — the 400 was for an empty `leadgen_id`, caused by B10. The
webhook/auth proof from phase 1 still stands.

**02 WhatsApp Notify nested literal — VERIFIED in PR #4 verification:** its
`template` body value is a nested object literal (`={{ {name:
'new_lead_alert', language: {code: 'en'}, components: []} }}`). An
echo-server test with the exact branch node returned the correctly serialised
body (`template: {"name":"new_lead_alert","language":{"code":"en"},
"components":[]}`) — no Code-built body needed. Note the template has
`components: []` (no variables); whether the approved `new_lead_alert`
template in Business Manager expects variables is still unverified until a
live send.

## Still unverified (blocked by dummy credentials, as expected)

- Any Sheets / Gmail / OpenAI execution with real credentials; WhatsApp,
  Slack, Telegram, Messenger sends with real tokens.
- 02 POST flow end-to-end to Meta: the Fetch node, URL, header and IF routing
  are all proven (see verification section), but the VM egress proxy stalls
  the call to `graph.facebook.com` from n8n's HTTP client (300 s timeout) —
  re-test on a host with normal Meta connectivity.
- 04 post-OpenAI chain (Sheets queue, Gmail approval, 24 h Wait, approval
  re-read, IFs, log). 06 Slack/Telegram/Gmail branches. 09 Sheets log nodes.
  08 WhatsApp HTTP + Sheets. 00 error watchdog (never triggered).
- OpenAI output fallback chain (`output` / `text` / `message.content` /
  `choices[0].message.content`) — never reached a real response.
- First GitHub Actions run; DB migration 001 on any live/staging DB;
  `config/dr_mona_site_registry.json` still missing.
- Workflow 09 go-live blockers (unchanged): Dr Mona Page Access Token, Meta
  app webhook subscription for her Page, clinic human for `NEEDS_HUMAN` rows.

## Test-instance notes (do not copy to production)

- Batch CLI import (`--separate`) fails with
  `SQLITE_CONSTRAINT: UNIQUE constraint failed: tag_entity.name` when several
  workflows share the tag `International Digital` (n8n CLI race, not a repo
  bug) — import one file at a time.
- CLI `publish:workflow` activates; `update:workflow` is deprecated.
- Imported workflows do NOT link credentials by name — nodes keep `id: null`
  until the credential ID is written into the node (link in the n8n UI).
- Stored execution data retains the `x-webhook-secret` header value (test
  secret on the test instance; in production the real `WEBHOOK_SECRET` would
  persist in execution history — consider disabling execution-data retention
  or pruning it for webhook workflows).

Health score stays **48/100**: the first real runtime proof now exists (02 +
09 verification, POST auth), but most workflows remain unexecuted end-to-end
until real test credentials exist.
