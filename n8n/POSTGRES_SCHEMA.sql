-- ============================================================================
-- POSTGRES_SCHEMA.sql — International Digital n8n automation
-- Migration 001 — Multi-tenant application schema
-- ============================================================================
--
-- PURPOSE
--   Application tables for the International Digital n8n automation repo,
--   shared by two tenants on ONE shared PostgreSQL instance:
--     1. 'international_agency' — International Digital Agency (agency)
--     2. 'dr_mona_mubarak'      — Dr Mona Mubarak, Chronic Pain Consultant
--   The database in docker-compose.yml is `n8n` (Postgres 16-alpine,
--   single shared instance, n8n 2.50.7). This schema is the APPLICATION
--   layer (tenants, users, enquiries, booking REQUESTS, audit logs, ...).
--   It is NOT the n8n internal database schema — n8n manages its own
--   tables itself. Do not point n8n at these tables and do not edit n8n's
--   own tables.
--
-- VERSION
--   Migration 001. Applied versions are recorded in `schema_migrations`.
--   Future migrations MUST be new files (002, 003, ...) — never edit this
--   file in place after it has been applied anywhere.
--
-- HOW TO APPLY
--   From the repo root, against the `n8n` database from docker-compose.yml:
--
--       psql -d n8n -f n8n/POSTGRES_SCHEMA.sql
--
--   Or inside the running container:
--
--       docker compose exec postgres psql -U n8n -d n8n \
--           -f /path/to/POSTGRES_SCHEMA.sql
--
--   Run as a database user with CREATE privileges on the `n8n` database.
--   Review the file before applying; it creates tables, indexes, triggers
--   and Row-Level Security policies.
--
-- IDEMPOTENCY
--   This file is safe to run more than once (repeatable migration):
--     - CREATE TABLE IF NOT EXISTS / CREATE INDEX IF NOT EXISTS
--     - CREATE EXTENSION IF NOT EXISTS
--     - Triggers are dropped with DROP TRIGGER IF EXISTS, then recreated
--     - RLS policies are created inside DO blocks that check pg_policies
--       first (CREATE POLICY has no IF NOT EXISTS in PostgreSQL 16)
--     - Seed rows use INSERT ... ON CONFLICT DO NOTHING
--     - The migration records itself in `schema_migrations` with
--       INSERT ... ON CONFLICT DO NOTHING
--
-- STATUS — READ THIS
--   *** THIS FILE HAS NOT BEEN APPLIED TO ANY LIVE DATABASE. ***
--   It was written and syntax-checked locally only. It must be reviewed
--   and applied deliberately by the owner (first apply against a staging /
--   throwaway copy of the database, then production). No live database,
--   no live API and no live n8n instance was contacted while writing it.
--
-- TENANT ISOLATION MODEL
--   - Every tenant-scoped table carries `tenant_id UUID NOT NULL
--     REFERENCES tenants(id)` and has Row-Level Security enabled.
--   - The application MUST run `SET LOCAL app.current_tenant_id = '<uuid>'`
--     (or SET app.current_tenant_id) at the start of every request /
--     transaction, before any query. Policies compare `tenant_id` to
--     `current_setting('app.current_tenant_id', true)::uuid`.
--   - The table OWNER bypasses RLS by default in PostgreSQL. The
--     application must therefore connect as a NON-OWNER role that owns no
--     tables, so RLS actually applies. Never run application queries as
--     the table owner / superuser.
--   - Super-admin access must go through a SEPARATE, AUDITED bypass
--     (e.g. a dedicated role + an explicit audit-log entry per access),
--     NEVER by silently disabling RLS (no `ALTER TABLE ... DISABLE ROW
--     LEVEL SECURITY` in application code, no `SET row_security = off`).
--
-- HEALTH DATA — EXCLUDED BY DESIGN
--   See the prominent block at the end of this file ("HEALTH DATA —
--   EXCLUDED"). No Pain Journal, Body Pain Map, symptom, diagnosis or
--   other health-data tables are created here. Those features live in the
--   separate Dr Mona app repo, not in this n8n automation repo, and may
--   only be added here after a documented privacy/security assessment
--   (DPIA — currently UNSIGNED).
--
-- NO SECRETS IN THIS FILE
--   This file contains NO passwords, tokens, API keys or secret values.
--   Tokens/keys live in n8n Credentials or a secret manager; this schema
--   stores only a `credential_ref` (the NAME/reference of the credential).
--   If you ever find a real secret in a migration file, rotate it
--   immediately and remove it from version history.
--
-- ============================================================================

BEGIN;

-- ---------------------------------------------------------------------------
-- Extensions
-- ---------------------------------------------------------------------------
-- pgcrypto provides gen_random_uuid(), used as the default for every id.
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- ---------------------------------------------------------------------------
-- Migration bookkeeping
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS schema_migrations (
    version     TEXT PRIMARY KEY,
    description TEXT NOT NULL,
    applied_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------------------
-- Helper: keep updated_at current
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$;

-- ============================================================================
-- 1. tenants
-- ============================================================================
CREATE TABLE IF NOT EXISTS tenants (
    id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    slug          TEXT NOT NULL UNIQUE,
    brand_name    TEXT NOT NULL,
    contact_email TEXT,
    contact_phone TEXT,
    website       TEXT,
    timezone      TEXT NOT NULL DEFAULT 'UTC',
    locale        TEXT NOT NULL DEFAULT 'en',
    status        TEXT NOT NULL DEFAULT 'ACTIVE'
                  CHECK (status IN ('ACTIVE', 'SUSPENDED', 'ARCHIVED')),
    metadata      JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE tenants IS
    'One row per tenant sharing this single Postgres instance. '
    'Tenant ids below are stable seed identifiers so application code and '
    'docs can reference them deterministically; they are not secrets.';

-- Seed the two verified tenants. Facts only — no secrets.
-- Agency: International Digital Agency, internationalgroupads@gmail.com,
-- +201010528200, timezone Africa/Cairo.
-- Clinic: Dr Mona Mubarak — Chronic Pain Consultant,
-- drmubarak@paintreatment.ie, +353851796263,
-- https://www.drmonamubarak.com/, timezone Europe/Dublin.
INSERT INTO tenants
    (id, slug, brand_name, contact_email, contact_phone, website, timezone, locale, status)
VALUES
    ('4dfd4b8f-eacd-44b3-9b80-b91c2fb5abbe',
     'international_agency',
     'International Digital Agency',
     'internationalgroupads@gmail.com',
     '+201010528200',
     NULL,
     'Africa/Cairo', 'en', 'ACTIVE'),
    ('9c15d9b9-90ab-40ee-aa51-381b874d6535',
     'dr_mona_mubarak',
     'Dr Mona Mubarak — Chronic Pain Consultant',
     'drmubarak@paintreatment.ie',
     '+353851796263',
     'https://www.drmonamubarak.com/',
     'Europe/Dublin', 'en', 'ACTIVE')
ON CONFLICT (slug) DO NOTHING;

-- ============================================================================
-- 2. users
-- ============================================================================
-- Roles (enforced by CHECK below):
--   super_admin, agency_admin, clinic_admin, clinic_staff, patient,
--   read_only_analyst
CREATE TABLE IF NOT EXISTS users (
    id                    UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id             UUID REFERENCES tenants(id),
    -- tenant_id is NULLABLE on purpose: only a super_admin has no tenant.
    -- Every other role MUST have a tenant_id (enforced by the application;
    -- see the CHECK-compatible note below and the RLS policy).
    email                 TEXT NOT NULL UNIQUE,
    display_name          TEXT,
    role                  TEXT NOT NULL DEFAULT 'read_only_analyst'
                          CHECK (role IN ('super_admin', 'agency_admin',
                                         'clinic_admin', 'clinic_staff',
                                         'patient', 'read_only_analyst')),
    password_hash         TEXT,
    -- password_hash is NULLABLE: accounts are created by INVITATION ONLY.
    -- No password is ever set or stored by this schema file.
    email_verified_at     TIMESTAMPTZ,
    mfa_enabled           BOOLEAN NOT NULL DEFAULT false,
    mfa_secret_encrypted  TEXT,
    -- mfa_secret_encrypted: stored encrypted, never in this file.
    -- The plaintext TOTP secret must never be written to the database,
    -- to logs, or to any migration/seed file.
    status                TEXT NOT NULL DEFAULT 'ACTIVE'
                          CHECK (status IN ('ACTIVE', 'SUSPENDED', 'DEACTIVATED')),
    last_login_at         TIMESTAMPTZ,
    created_at            TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at            TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON COLUMN users.tenant_id IS
    'NULL only for super_admin. All other roles must belong to a tenant; '
    'enforce in application code (a CHECK cannot reference another column '
    'value conditionally across roles without blocking legitimate NULLs).';
COMMENT ON COLUMN users.mfa_secret_encrypted IS
    'Stored encrypted, never in this file. Plaintext MFA secrets must never '
    'be persisted, logged, or committed.';
COMMENT ON COLUMN users.password_hash IS
    'Nullable: accounts are invitation-only. No password values in this file.';

-- ============================================================================
-- 3. invitations
-- ============================================================================
CREATE TABLE IF NOT EXISTS invitations (
    id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id    UUID NOT NULL REFERENCES tenants(id),
    email        TEXT NOT NULL,
    role         TEXT NOT NULL
                 CHECK (role IN ('super_admin', 'agency_admin',
                                'clinic_admin', 'clinic_staff',
                                'patient', 'read_only_analyst')),
    token_hash   TEXT NOT NULL,
    -- token_hash: HASH ONLY, never the raw token. The raw invitation token
    -- is delivered to the invitee out of band (email) and is never stored.
    invited_by   UUID REFERENCES users(id),
    expires_at   TIMESTAMPTZ NOT NULL,
    accepted_at  TIMESTAMPTZ,
    status       TEXT NOT NULL DEFAULT 'PENDING'
                 CHECK (status IN ('PENDING', 'ACCEPTED', 'EXPIRED', 'REVOKED')),
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE invitations IS
    'Invitation-only account creation. NOTE: the owner invitation target '
    'the owner personal email (kept out of this public repo) is an invitation ONLY — this schema '
    'creates no account for that address and claims no verification of it. '
    'A row for that (or any) address is created ONLY when the owner sends '
    'an invitation through the app. No user row is seeded by this file.';
COMMENT ON COLUMN invitations.token_hash IS
    'Store the hash of the invitation token only. Never store, log or '
    'commit the raw token.';

-- One pending invitation per (email, tenant). A new invitation after the
-- previous one was accepted/expired/revoked is allowed.
CREATE UNIQUE INDEX IF NOT EXISTS invitations_email_tenant_pending_uidx
    ON invitations (email, tenant_id)
    WHERE status = 'PENDING';

-- ============================================================================
-- 4. audit_logs (append-only)
-- ============================================================================
CREATE TABLE IF NOT EXISTS audit_logs (
    id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id     UUID NOT NULL REFERENCES tenants(id),
    actor_user_id UUID REFERENCES users(id),
    -- actor_user_id is NULLABLE: system/automation actions have no user.
    action        TEXT NOT NULL,
    entity_type   TEXT NOT NULL,
    entity_id     UUID,
    ip_address    INET,
    user_agent    TEXT,
    details       JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
    -- created_at ONLY: audit rows are never updated (no updated_at).
);

COMMENT ON TABLE audit_logs IS
    'Append-only audit trail. Application roles must have INSERT and SELECT '
    'only — UPDATE and DELETE must be revoked (see the commented REVOKE '
    'statements at the end of this file; apply them for the real app role '
    'once it exists). Never edit or delete audit rows to hide activity.';
-- Retention: audit_logs are retained per clinic policy. No fixed retention
-- period is invented here — the exact period is TO BE CONFIRMED by the
-- owner. Do not delete audit rows until the owner confirms the policy.

-- ============================================================================
-- 5. workflow_executions
-- ============================================================================
CREATE TABLE IF NOT EXISTS workflow_executions (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       UUID NOT NULL REFERENCES tenants(id),
    workflow_name   TEXT NOT NULL,
    workflow_id     TEXT,
    status          TEXT NOT NULL DEFAULT 'RUNNING'
                    CHECK (status IN ('RUNNING', 'SUCCESS', 'FAILED', 'CANCELLED')),
    started_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    finished_at     TIMESTAMPTZ,
    error_message   TEXT,
    payload_summary JSONB NOT NULL DEFAULT '{}'::jsonb,
    -- payload_summary: counts / short summaries ONLY. Never full patient
    -- data, never message bodies, never credentials.
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON COLUMN workflow_executions.payload_summary IS
    'Summary metadata only (e.g. counts, channel, outcome). Never full '
    'patient data, message text, or secret values.';

-- ============================================================================
-- 6. contact_enquiries
-- ============================================================================
CREATE TABLE IF NOT EXISTS contact_enquiries (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       UUID NOT NULL REFERENCES tenants(id),
    channel         TEXT NOT NULL
                    CHECK (channel IN ('messenger', 'whatsapp', 'email', 'web')),
    sender_ref      TEXT,
    -- sender_ref: an OPAQUE sender id (e.g. a Messenger PSID or an
    -- internal reference). Never a phone number in plain text unless the
    -- sender has consented to that storage.
    message_summary TEXT,
    flag            TEXT NOT NULL DEFAULT 'NEEDS_HUMAN'
                    CHECK (flag IN ('AUTO_REPLY', 'NEEDS_HUMAN')),
    status          TEXT NOT NULL DEFAULT 'OPEN'
                    CHECK (status IN ('OPEN', 'IN_PROGRESS', 'RESOLVED', 'CLOSED')),
    assigned_to     UUID REFERENCES users(id),
    responded_at    TIMESTAMPTZ,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON COLUMN contact_enquiries.sender_ref IS
    'Opaque sender identifier only. Do not store a phone number in plain '
    'text here unless the sender has consented.';
-- Retention: retention period for contact_enquiries is TO BE CONFIRMED by
-- the owner. No health data is retained in this table.

-- ============================================================================
-- 7. booking_requests — consultation REQUESTS, NOT confirmed appointments
-- ============================================================================
CREATE TABLE IF NOT EXISTS booking_requests (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id           UUID NOT NULL REFERENCES tenants(id),
    reference           TEXT NOT NULL UNIQUE,
    -- reference: e.g. 'DM-2026-000001'. Format shown as an example only;
    -- the value is generated by APPLICATION CODE, not in SQL.
    requester_name      TEXT,
    contact_channel     TEXT
                        CHECK (contact_channel IS NULL
                               OR contact_channel IN ('messenger', 'whatsapp',
                                                      'email', 'phone', 'web')),
    contact_ref         TEXT,
    preferred_clinic    TEXT,
    status              TEXT NOT NULL DEFAULT 'REQUESTED'
                        CHECK (status IN ('REQUESTED',
                                         'PENDING_CLINIC_APPROVAL',
                                         'CONFIRMED',
                                         'DECLINED',
                                         'CANCELLED')),
    clinic_approved_by  UUID REFERENCES users(id),
    clinic_approved_at  TIMESTAMPTZ,
    notes               TEXT,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE booking_requests IS
    'Consultation REQUESTS only — NOT confirmed appointments. No confirmed '
    'appointment is created without clinic approval (status moves to '
    'CONFIRMED only via clinic_approved_by / clinic_approved_at). '
    'No symptoms, diagnoses, or any health information in this table.';
-- Retention: retention period for booking_requests is TO BE CONFIRMED by
-- the owner. No health data is retained in this table.

-- ============================================================================
-- 8. appointment_statuses (lookup / history for booking_requests)
-- ============================================================================
CREATE TABLE IF NOT EXISTS appointment_statuses (
    id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    booking_request_id UUID NOT NULL REFERENCES booking_requests(id) ON DELETE CASCADE,
    status            TEXT NOT NULL
                      CHECK (status IN ('REQUESTED',
                                       'PENDING_CLINIC_APPROVAL',
                                       'CONFIRMED',
                                       'DECLINED',
                                       'CANCELLED')),
    changed_by        UUID REFERENCES users(id),
    changed_at        TIMESTAMPTZ NOT NULL DEFAULT now(),
    note              TEXT,
    created_at        TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at        TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE appointment_statuses IS
    'Status-change history for a booking_request. Tenant isolation is '
    'enforced through the parent booking_requests row (see its RLS '
    'policy); this table carries no tenant_id of its own.';
-- NOTE: appointment_statuses intentionally has NO tenant_id column; its
-- RLS policy checks the tenant of the parent booking_requests row.

-- ============================================================================
-- 9. knowledge_base_entries
-- ============================================================================
CREATE TABLE IF NOT EXISTS knowledge_base_entries (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       UUID NOT NULL REFERENCES tenants(id),
    title           TEXT NOT NULL,
    body            TEXT NOT NULL,
    source          TEXT,
    approval_status TEXT NOT NULL DEFAULT 'PENDING_APPROVAL'
                    CHECK (approval_status IN ('VERIFIED', 'PROVISIONAL',
                                              'PENDING_APPROVAL', 'MISSING',
                                              'ARCHIVED')),
    created_by      UUID REFERENCES users(id),
    approved_by     UUID REFERENCES users(id),
    reviewed_at     TIMESTAMPTZ,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON COLUMN knowledge_base_entries.approval_status IS
    'VERIFIED = clinician-approved content only. Anything not VERIFIED must '
    'not be presented to patients as approved medical information.';

-- ============================================================================
-- 10. integration_configs
-- ============================================================================
CREATE TABLE IF NOT EXISTS integration_configs (
    id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id      UUID NOT NULL REFERENCES tenants(id),
    provider       TEXT NOT NULL
                   CHECK (provider IN ('meta', 'whatsapp', 'google_sheets',
                                      'wordpress', 'youtube')),
    config         JSONB NOT NULL DEFAULT '{}'::jsonb,
    -- config: NON-SECRET configuration ONLY (e.g. page id, sheet id,
    -- webhook URLs that are not secret). Never a token or key.
    credential_ref TEXT,
    -- credential_ref: the NAME/reference of the secret in n8n Credentials
    -- or the secret manager (e.g. 'DRMONA_META_PAGE_ACCESS_TOKEN').
    -- NEVER the secret value itself. Token values are never stored here.
    status         TEXT NOT NULL DEFAULT 'PENDING_CREDENTIAL'
                   CHECK (status IN ('ACTIVE', 'PENDING_CREDENTIAL', 'DISABLED')),
    created_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at     TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON COLUMN integration_configs.credential_ref IS
    'Reference/name of the credential in n8n Credentials or the secret '
    'manager. NEVER the secret value. Token values are never stored here.';
COMMENT ON COLUMN integration_configs.config IS
    'Non-secret configuration only. No tokens, keys, passwords or secrets.';

-- One config row per (tenant, provider). A tenant connects each provider
-- at most once; additional connections need a new design, not a duplicate.
CREATE UNIQUE INDEX IF NOT EXISTS integration_configs_tenant_provider_uidx
    ON integration_configs (tenant_id, provider);

-- ============================================================================
-- 11. notification_preferences
-- ============================================================================
CREATE TABLE IF NOT EXISTS notification_preferences (
    id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id          UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    tenant_id        UUID NOT NULL REFERENCES tenants(id),
    channel          TEXT NOT NULL
                     CHECK (channel IN ('email', 'whatsapp', 'sms', 'push', 'in_app')),
    enabled          BOOLEAN NOT NULL DEFAULT true,
    consent_given_at TIMESTAMPTZ,
    consent_source   TEXT,
    created_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at       TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX IF NOT EXISTS notification_preferences_user_tenant_channel_uidx
    ON notification_preferences (user_id, tenant_id, channel);

-- ============================================================================
-- Indexes — tenant_id on every tenant-scoped table, (tenant_id, created_at),
-- and status indexes
-- ============================================================================
CREATE INDEX IF NOT EXISTS users_tenant_id_idx
    ON users (tenant_id);
CREATE INDEX IF NOT EXISTS users_tenant_id_created_at_idx
    ON users (tenant_id, created_at);
CREATE INDEX IF NOT EXISTS users_status_idx
    ON users (status);

CREATE INDEX IF NOT EXISTS invitations_tenant_id_idx
    ON invitations (tenant_id);
CREATE INDEX IF NOT EXISTS invitations_tenant_id_created_at_idx
    ON invitations (tenant_id, created_at);
CREATE INDEX IF NOT EXISTS invitations_status_idx
    ON invitations (status);

CREATE INDEX IF NOT EXISTS audit_logs_tenant_id_idx
    ON audit_logs (tenant_id);
CREATE INDEX IF NOT EXISTS audit_logs_tenant_id_created_at_idx
    ON audit_logs (tenant_id, created_at);
CREATE INDEX IF NOT EXISTS audit_logs_actor_user_id_idx
    ON audit_logs (actor_user_id);

CREATE INDEX IF NOT EXISTS workflow_executions_tenant_id_idx
    ON workflow_executions (tenant_id);
CREATE INDEX IF NOT EXISTS workflow_executions_tenant_id_created_at_idx
    ON workflow_executions (tenant_id, created_at);
CREATE INDEX IF NOT EXISTS workflow_executions_status_idx
    ON workflow_executions (status);
CREATE INDEX IF NOT EXISTS workflow_executions_workflow_name_idx
    ON workflow_executions (workflow_name);

CREATE INDEX IF NOT EXISTS contact_enquiries_tenant_id_idx
    ON contact_enquiries (tenant_id);
CREATE INDEX IF NOT EXISTS contact_enquiries_tenant_id_created_at_idx
    ON contact_enquiries (tenant_id, created_at);
CREATE INDEX IF NOT EXISTS contact_enquiries_status_idx
    ON contact_enquiries (status);
CREATE INDEX IF NOT EXISTS contact_enquiries_flag_idx
    ON contact_enquiries (flag);

CREATE INDEX IF NOT EXISTS booking_requests_tenant_id_idx
    ON booking_requests (tenant_id);
CREATE INDEX IF NOT EXISTS booking_requests_tenant_id_created_at_idx
    ON booking_requests (tenant_id, created_at);
CREATE INDEX IF NOT EXISTS booking_requests_status_idx
    ON booking_requests (status);

CREATE INDEX IF NOT EXISTS appointment_statuses_booking_request_id_idx
    ON appointment_statuses (booking_request_id);
CREATE INDEX IF NOT EXISTS appointment_statuses_status_idx
    ON appointment_statuses (status);

CREATE INDEX IF NOT EXISTS knowledge_base_entries_tenant_id_idx
    ON knowledge_base_entries (tenant_id);
CREATE INDEX IF NOT EXISTS knowledge_base_entries_tenant_id_created_at_idx
    ON knowledge_base_entries (tenant_id, created_at);
CREATE INDEX IF NOT EXISTS knowledge_base_entries_approval_status_idx
    ON knowledge_base_entries (approval_status);

CREATE INDEX IF NOT EXISTS integration_configs_tenant_id_idx
    ON integration_configs (tenant_id);
CREATE INDEX IF NOT EXISTS integration_configs_tenant_id_created_at_idx
    ON integration_configs (tenant_id, created_at);
CREATE INDEX IF NOT EXISTS integration_configs_status_idx
    ON integration_configs (status);

CREATE INDEX IF NOT EXISTS notification_preferences_tenant_id_idx
    ON notification_preferences (tenant_id);
CREATE INDEX IF NOT EXISTS notification_preferences_tenant_id_created_at_idx
    ON notification_preferences (tenant_id, created_at);
CREATE INDEX IF NOT EXISTS notification_preferences_user_id_idx
    ON notification_preferences (user_id);

-- ============================================================================
-- updated_at triggers (repeatable: DROP IF EXISTS, then CREATE)
-- ============================================================================
DROP TRIGGER IF EXISTS tenants_set_updated_at ON tenants;
CREATE TRIGGER tenants_set_updated_at
    BEFORE UPDATE ON tenants
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

DROP TRIGGER IF EXISTS users_set_updated_at ON users;
CREATE TRIGGER users_set_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

DROP TRIGGER IF EXISTS invitations_set_updated_at ON invitations;
CREATE TRIGGER invitations_set_updated_at
    BEFORE UPDATE ON invitations
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- audit_logs has no updated_at (append-only): no trigger.

DROP TRIGGER IF EXISTS workflow_executions_set_updated_at ON workflow_executions;
CREATE TRIGGER workflow_executions_set_updated_at
    BEFORE UPDATE ON workflow_executions
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

DROP TRIGGER IF EXISTS contact_enquiries_set_updated_at ON contact_enquiries;
CREATE TRIGGER contact_enquiries_set_updated_at
    BEFORE UPDATE ON contact_enquiries
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

DROP TRIGGER IF EXISTS booking_requests_set_updated_at ON booking_requests;
CREATE TRIGGER booking_requests_set_updated_at
    BEFORE UPDATE ON booking_requests
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

DROP TRIGGER IF EXISTS appointment_statuses_set_updated_at ON appointment_statuses;
CREATE TRIGGER appointment_statuses_set_updated_at
    BEFORE UPDATE ON appointment_statuses
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

DROP TRIGGER IF EXISTS knowledge_base_entries_set_updated_at ON knowledge_base_entries;
CREATE TRIGGER knowledge_base_entries_set_updated_at
    BEFORE UPDATE ON knowledge_base_entries
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

DROP TRIGGER IF EXISTS integration_configs_set_updated_at ON integration_configs;
CREATE TRIGGER integration_configs_set_updated_at
    BEFORE UPDATE ON integration_configs
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

DROP TRIGGER IF EXISTS notification_preferences_set_updated_at ON notification_preferences;
CREATE TRIGGER notification_preferences_set_updated_at
    BEFORE UPDATE ON notification_preferences
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- ============================================================================
-- Row-Level Security
-- ============================================================================
-- The application MUST SET app.current_tenant_id per request/transaction
-- (SET LOCAL app.current_tenant_id = '<tenant uuid>') before querying.
-- If it is not set, current_setting(..., true) returns '' and the
-- ::uuid cast yields NULL, so the policy matches NO rows (fail closed).
-- Policies below are created idempotently via DO blocks because
-- CREATE POLICY has no IF NOT EXISTS in PostgreSQL 16.
--
-- Super-admin access must go through a SEPARATE, AUDITED bypass, NOT by
-- disabling RLS silently. In particular: never run
-- `ALTER TABLE ... DISABLE ROW LEVEL SECURITY` or `SET row_security = off`
-- in application code. The table owner bypasses RLS by default, so the
-- application must connect as a non-owner role.

ALTER TABLE tenants                      ENABLE ROW LEVEL SECURITY;
ALTER TABLE users                        ENABLE ROW LEVEL SECURITY;
ALTER TABLE invitations                  ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_logs                   ENABLE ROW LEVEL SECURITY;
ALTER TABLE workflow_executions          ENABLE ROW LEVEL SECURITY;
ALTER TABLE contact_enquiries            ENABLE ROW LEVEL SECURITY;
ALTER TABLE booking_requests             ENABLE ROW LEVEL SECURITY;
ALTER TABLE appointment_statuses         ENABLE ROW LEVEL SECURITY;
ALTER TABLE knowledge_base_entries       ENABLE ROW LEVEL SECURITY;
ALTER TABLE integration_configs          ENABLE ROW LEVEL SECURITY;
ALTER TABLE notification_preferences     ENABLE ROW LEVEL SECURITY;

-- tenants: a session sees only its own tenant row.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_policies
        WHERE schemaname = 'public'
          AND tablename = 'tenants'
          AND policyname = 'tenant_isolation'
    ) THEN
        CREATE POLICY tenant_isolation ON tenants
            USING (id = current_setting('app.current_tenant_id', true)::uuid)
            WITH CHECK (id = current_setting('app.current_tenant_id', true)::uuid);
    END IF;
END $$;

-- users: rows of the current tenant only. Super-admin rows (tenant_id IS
-- NULL) are NOT visible through this policy — super-admin access must use
-- the separate audited bypass, not this tenant-scoped path.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_policies
        WHERE schemaname = 'public'
          AND tablename = 'users'
          AND policyname = 'tenant_isolation'
    ) THEN
        CREATE POLICY tenant_isolation ON users
            USING (tenant_id = current_setting('app.current_tenant_id', true)::uuid)
            WITH CHECK (tenant_id = current_setting('app.current_tenant_id', true)::uuid);
    END IF;
END $$;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_policies
        WHERE schemaname = 'public'
          AND tablename = 'invitations'
          AND policyname = 'tenant_isolation'
    ) THEN
        CREATE POLICY tenant_isolation ON invitations
            USING (tenant_id = current_setting('app.current_tenant_id', true)::uuid)
            WITH CHECK (tenant_id = current_setting('app.current_tenant_id', true)::uuid);
    END IF;
END $$;

-- audit_logs: tenant-scoped reads/writes. APPEND-ONLY: the application role
-- must only ever INSERT/SELECT here. UPDATE/DELETE are revoked for the app
-- role (see the commented REVOKE block at the end of this file).
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_policies
        WHERE schemaname = 'public'
          AND tablename = 'audit_logs'
          AND policyname = 'tenant_isolation'
    ) THEN
        CREATE POLICY tenant_isolation ON audit_logs
            USING (tenant_id = current_setting('app.current_tenant_id', true)::uuid)
            WITH CHECK (tenant_id = current_setting('app.current_tenant_id', true)::uuid);
    END IF;
END $$;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_policies
        WHERE schemaname = 'public'
          AND tablename = 'workflow_executions'
          AND policyname = 'tenant_isolation'
    ) THEN
        CREATE POLICY tenant_isolation ON workflow_executions
            USING (tenant_id = current_setting('app.current_tenant_id', true)::uuid)
            WITH CHECK (tenant_id = current_setting('app.current_tenant_id', true)::uuid);
    END IF;
END $$;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_policies
        WHERE schemaname = 'public'
          AND tablename = 'contact_enquiries'
          AND policyname = 'tenant_isolation'
    ) THEN
        CREATE POLICY tenant_isolation ON contact_enquiries
            USING (tenant_id = current_setting('app.current_tenant_id', true)::uuid)
            WITH CHECK (tenant_id = current_setting('app.current_tenant_id', true)::uuid);
    END IF;
END $$;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_policies
        WHERE schemaname = 'public'
          AND tablename = 'booking_requests'
          AND policyname = 'tenant_isolation'
    ) THEN
        CREATE POLICY tenant_isolation ON booking_requests
            USING (tenant_id = current_setting('app.current_tenant_id', true)::uuid)
            WITH CHECK (tenant_id = current_setting('app.current_tenant_id', true)::uuid);
    END IF;
END $$;

-- appointment_statuses: no tenant_id of its own — isolation is enforced
-- through the parent booking_requests row.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_policies
        WHERE schemaname = 'public'
          AND tablename = 'appointment_statuses'
          AND policyname = 'tenant_isolation_via_booking_request'
    ) THEN
        CREATE POLICY tenant_isolation_via_booking_request ON appointment_statuses
            USING (EXISTS (
                SELECT 1 FROM booking_requests br
                WHERE br.id = appointment_statuses.booking_request_id
                  AND br.tenant_id = current_setting('app.current_tenant_id', true)::uuid
            ))
            WITH CHECK (EXISTS (
                SELECT 1 FROM booking_requests br
                WHERE br.id = appointment_statuses.booking_request_id
                  AND br.tenant_id = current_setting('app.current_tenant_id', true)::uuid
            ));
    END IF;
END $$;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_policies
        WHERE schemaname = 'public'
          AND tablename = 'knowledge_base_entries'
          AND policyname = 'tenant_isolation'
    ) THEN
        CREATE POLICY tenant_isolation ON knowledge_base_entries
            USING (tenant_id = current_setting('app.current_tenant_id', true)::uuid)
            WITH CHECK (tenant_id = current_setting('app.current_tenant_id', true)::uuid);
    END IF;
END $$;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_policies
        WHERE schemaname = 'public'
          AND tablename = 'integration_configs'
          AND policyname = 'tenant_isolation'
    ) THEN
        CREATE POLICY tenant_isolation ON integration_configs
            USING (tenant_id = current_setting('app.current_tenant_id', true)::uuid)
            WITH CHECK (tenant_id = current_setting('app.current_tenant_id', true)::uuid);
    END IF;
END $$;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_policies
        WHERE schemaname = 'public'
          AND tablename = 'notification_preferences'
          AND policyname = 'tenant_isolation'
    ) THEN
        CREATE POLICY tenant_isolation ON notification_preferences
            USING (tenant_id = current_setting('app.current_tenant_id', true)::uuid)
            WITH CHECK (tenant_id = current_setting('app.current_tenant_id', true)::uuid);
    END IF;
END $$;

-- ============================================================================
-- HEALTH DATA — EXCLUDED (DO NOT ADD HEALTH TABLES HERE)
-- ============================================================================
-- Health-data storage is EXCLUDED from this schema pending a documented
-- privacy/security assessment (the DPIA is currently UNSIGNED).
--
-- EXPLICITLY NOT CREATED here:
--   - Pain Journal tables (pain entries, scores, notes)
--   - Body Pain Map tables (pain locations, body-map data)
--   - Any table holding symptoms, diagnoses, medications, treatment
--     history, or other health information about any person.
--
-- Those features live in the SEPARATE Dr Mona app repo, not in this n8n
-- automation repo. Do not add them to this file or to this database until:
--   1. the DPIA is signed,
--   2. the privacy policy covering health data is approved, and
--   3. the storage design (encryption, access control, retention) is
--      documented and reviewed.
-- Until then: booking_requests and contact_enquiries hold administrative
-- data only — NO health data, NO symptoms, NO diagnoses.
-- ============================================================================

-- ============================================================================
-- Retention notes (summary — see the per-table comments above)
-- ============================================================================
--   audit_logs:             retained per clinic policy — exact period
--                           TO BE CONFIRMED by the owner. Do not delete
--                           audit rows until confirmed.
--   contact_enquiries:      retention TO BE CONFIRMED by the owner.
--   booking_requests:       retention TO BE CONFIRMED by the owner.
--   All other tables:       no fixed retention period is set by this
--                           migration; confirm with the owner before
--                           adding any automated deletion.
--   Health data:            NO health data is retained by this schema
--                           (see the exclusion block above).
-- ============================================================================

-- ---------------------------------------------------------------------------
-- Append-only enforcement for audit_logs (APPLY MANUALLY — commented out)
-- ---------------------------------------------------------------------------
-- The application role must only INSERT and SELECT audit_logs. Once the real
-- application role exists, run (as the table owner / admin, with the real
-- role name substituted for <app_role>):
--
--   REVOKE UPDATE, DELETE ON audit_logs FROM <app_role>;
--   REVOKE UPDATE, DELETE ON audit_logs FROM PUBLIC;
--
-- It is commented out here because the application role does not exist yet
-- and this file must not invent a role name. Do NOT skip this step when the
-- application role is created.
-- ---------------------------------------------------------------------------

-- Record this migration (idempotent).
INSERT INTO schema_migrations (version, description)
VALUES ('001', 'Multi-tenant application schema: tenants, users, invitations, audit_logs, workflow_executions, contact_enquiries, booking_requests, appointment_statuses, knowledge_base_entries, integration_configs, notification_preferences; RLS tenant isolation; no health-data tables.')
ON CONFLICT (version) DO NOTHING;

COMMIT;

-- End of Migration 001.
-- Reminder: THIS FILE HAS NOT BEEN APPLIED TO ANY LIVE DATABASE.
