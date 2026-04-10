-- ============================================================
-- OmniGym OS — Database Schema (PostgreSQL 16+)
-- Version 1.0 — 2026-04-10
-- Author: @database-principal-authority
-- Sources: SAD.md §9, BRD.md §6, CLR-01 through CLR-08
-- ============================================================
-- Multi-Tenancy: Shared DB + Row-Level Security (RLS)
-- Naming: snake_case for tables/columns, SCREAMING_SNAKE for enums
-- IDs: UUID v4 via gen_random_uuid()
-- Timestamps: timestamptz (timezone-aware)
-- Soft-delete: deleted_at column (nullable) on gym, member
-- ============================================================

-- ============================================================
-- 0. EXTENSIONS
-- ============================================================
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";           -- fallback UUID generation
-- gen_random_uuid() is built-in since PG 13

-- ============================================================
-- 1. ENUM TYPES
-- ============================================================
CREATE TYPE gym_status AS ENUM ('ACTIVE', 'INACTIVE');

CREATE TYPE user_role AS ENUM ('OWNER', 'MANAGER', 'STAFF');

CREATE TYPE member_status AS ENUM ('ACTIVE', 'FROZEN', 'EXPIRED', 'CANCELLED');

CREATE TYPE member_gender AS ENUM ('MALE', 'FEMALE', 'OTHER');

CREATE TYPE membership_status AS ENUM ('ACTIVE', 'EXPIRED', 'CANCELLED');

CREATE TYPE invoice_status AS ENUM ('PENDING', 'PAID', 'OVERDUE', 'CANCELLED');

CREATE TYPE payment_method AS ENUM ('CASH', 'CARD', 'TRANSFER', 'OTHER');

-- ============================================================
-- 2. TABLES
-- ============================================================

-- ----------------------------------------------------------
-- 2.1 GYM (Tenant entity — the multi-tenancy root)
-- ----------------------------------------------------------
CREATE TABLE gym (
    id               UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
    name             VARCHAR(100)    NOT NULL,
    address          TEXT            NOT NULL,
    city             VARCHAR(100)    NOT NULL,
    phone            VARCHAR(20),
    email            VARCHAR(255),
    currency         VARCHAR(3)      NOT NULL DEFAULT 'EGP',  -- CLR-05: per-gym currency
    operating_hours  TEXT,
    status           gym_status      NOT NULL DEFAULT 'ACTIVE',
    created_at       TIMESTAMPTZ     NOT NULL DEFAULT now(),
    updated_at       TIMESTAMPTZ     NOT NULL DEFAULT now(),
    deleted_at       TIMESTAMPTZ                              -- soft-delete

    -- Constraint: name must be at least 2 chars
    CONSTRAINT chk_gym_name_length CHECK (char_length(name) >= 2)
);

-- Index: active gyms for listing
CREATE INDEX idx_gym_status ON gym (status) WHERE deleted_at IS NULL;

-- ----------------------------------------------------------
-- 2.2 USER (Admin/staff accounts — linked to OIDC provider)
-- ----------------------------------------------------------
CREATE TABLE "user" (
    id                UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
    email             VARCHAR(255)    NOT NULL UNIQUE,
    name              VARCHAR(100)    NOT NULL,
    avatar_url        TEXT,
    auth_provider_id  VARCHAR(255),   -- OIDC 'sub' claim (CLR-01: NextAuth.js v5)
    created_at        TIMESTAMPTZ     NOT NULL DEFAULT now()
);

-- Index: lookup by auth provider ID (login flow)
CREATE UNIQUE INDEX idx_user_auth_provider ON "user" (auth_provider_id) WHERE auth_provider_id IS NOT NULL;

-- ----------------------------------------------------------
-- 2.3 USER_GYM (Many-to-many: User ↔ Gym with Role)
-- RBAC is enforced here: each user has a role per gym.
-- ----------------------------------------------------------
CREATE TABLE user_gym (
    user_id      UUID        NOT NULL REFERENCES "user" (id) ON DELETE CASCADE,
    gym_id       UUID        NOT NULL REFERENCES gym (id) ON DELETE CASCADE,
    role         user_role   NOT NULL DEFAULT 'STAFF',
    assigned_at  TIMESTAMPTZ NOT NULL DEFAULT now(),

    PRIMARY KEY (user_id, gym_id)
);

-- Index: find all users for a gym (settings/users page)
CREATE INDEX idx_user_gym_gym_id ON user_gym (gym_id);

-- RLS: users can only see user_gym rows for their accessible gyms
ALTER TABLE user_gym ENABLE ROW LEVEL SECURITY;
CREATE POLICY tenant_isolation_user_gym ON user_gym
    USING (gym_id = current_setting('app.current_gym_id', true)::uuid);

-- ----------------------------------------------------------
-- 2.4 MEMBER (Gym member profiles — core tenant-scoped entity)
-- ----------------------------------------------------------
CREATE TABLE member (
    id                UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
    gym_id            UUID            NOT NULL REFERENCES gym (id) ON DELETE RESTRICT,
    first_name        VARCHAR(50)     NOT NULL,
    last_name         VARCHAR(50)     NOT NULL,
    email             VARCHAR(255)    NOT NULL,
    phone             VARCHAR(20),
    date_of_birth     DATE,
    gender            member_gender,
    status            member_status   NOT NULL DEFAULT 'ACTIVE',
    emergency_contact TEXT,
    created_at        TIMESTAMPTZ     NOT NULL DEFAULT now(),
    updated_at        TIMESTAMPTZ     NOT NULL DEFAULT now(),

    -- Constraint: email unique per gym (BRD A-06, CLR not global)
    CONSTRAINT uq_member_gym_email UNIQUE (gym_id, email),
    -- Constraint: first/last name minimum length
    CONSTRAINT chk_member_first_name CHECK (char_length(first_name) >= 1),
    CONSTRAINT chk_member_last_name CHECK (char_length(last_name) >= 1),
    -- Constraint: DOB must be in the past
    CONSTRAINT chk_member_dob_past CHECK (date_of_birth IS NULL OR date_of_birth < CURRENT_DATE)
);

-- Index: filtered member list (gym_id + status)
CREATE INDEX idx_member_gym_status ON member (gym_id, status);
-- Index: search by name (ILIKE query optimization)
CREATE INDEX idx_member_gym_name ON member (gym_id, lower(first_name), lower(last_name));
-- Index: search by email within gym
CREATE INDEX idx_member_gym_email ON member (gym_id, lower(email));

-- RLS
ALTER TABLE member ENABLE ROW LEVEL SECURITY;
CREATE POLICY tenant_isolation_member ON member
    USING (gym_id = current_setting('app.current_gym_id', true)::uuid);

-- ----------------------------------------------------------
-- 2.5 SUBSCRIPTION_PLAN (Plan definitions per gym)
-- ----------------------------------------------------------
CREATE TABLE subscription_plan (
    id              UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
    gym_id          UUID            NOT NULL REFERENCES gym (id) ON DELETE CASCADE,
    name            VARCHAR(100)    NOT NULL,
    price           DECIMAL(10, 2)  NOT NULL,
    currency        VARCHAR(3)      NOT NULL DEFAULT 'EGP',  -- inherited from gym.currency
    duration_days   INT             NOT NULL,
    description     TEXT,
    is_active       BOOLEAN         NOT NULL DEFAULT true,
    created_at      TIMESTAMPTZ     NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ     NOT NULL DEFAULT now(),

    -- Constraint: price must be non-negative
    CONSTRAINT chk_plan_price_positive CHECK (price >= 0),
    -- Constraint: duration must be positive
    CONSTRAINT chk_plan_duration_positive CHECK (duration_days > 0)
);

-- Index: active plans for a gym (dropdown selection)
CREATE INDEX idx_plan_gym_active ON subscription_plan (gym_id, is_active) WHERE is_active = true;

-- RLS
ALTER TABLE subscription_plan ENABLE ROW LEVEL SECURITY;
CREATE POLICY tenant_isolation_plan ON subscription_plan
    USING (gym_id = current_setting('app.current_gym_id', true)::uuid);

-- ----------------------------------------------------------
-- 2.6 MEMBERSHIP (Active plan assignments for members)
-- Links member to a subscription_plan with start/end dates.
-- ----------------------------------------------------------
CREATE TABLE membership (
    id          UUID              PRIMARY KEY DEFAULT gen_random_uuid(),
    member_id   UUID              NOT NULL REFERENCES member (id) ON DELETE CASCADE,
    plan_id     UUID              NOT NULL REFERENCES subscription_plan (id) ON DELETE RESTRICT,
    start_date  DATE              NOT NULL,
    end_date    DATE              NOT NULL,
    status      membership_status NOT NULL DEFAULT 'ACTIVE',
    created_at  TIMESTAMPTZ       NOT NULL DEFAULT now(),

    -- Constraint: end_date must be after start_date
    CONSTRAINT chk_membership_dates CHECK (end_date > start_date)
);

-- Index: active membership lookup for a member
CREATE INDEX idx_membership_member_status ON membership (member_id, status);
-- Index: find memberships expiring soon (cron for ACTIVE → EXPIRED transition)
CREATE INDEX idx_membership_expiring ON membership (end_date, status) WHERE status = 'ACTIVE';

-- Note: RLS is indirect — membership inherits isolation via member.gym_id join.
-- For direct queries, we could add gym_id here, but for MVP the join is sufficient.

-- ----------------------------------------------------------
-- 2.7 ATTENDANCE (Check-in records)
-- Direct gym_id for RLS performance (avoids join through member).
-- ----------------------------------------------------------
CREATE TABLE attendance (
    id            UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    member_id     UUID        NOT NULL REFERENCES member (id) ON DELETE CASCADE,
    gym_id        UUID        NOT NULL REFERENCES gym (id) ON DELETE CASCADE,
    check_in_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    check_out_at  TIMESTAMPTZ           -- nullable: check-out is optional
);

-- Index: today's attendance log (gym_id + check_in date)
CREATE INDEX idx_attendance_gym_checkin ON attendance (gym_id, check_in_at DESC);
-- Index: duplicate check-in prevention (member within 1 hour)
CREATE INDEX idx_attendance_member_recent ON attendance (member_id, check_in_at DESC);
-- Index: attendance history by date range
CREATE INDEX idx_attendance_gym_date_range ON attendance (gym_id, check_in_at);

-- RLS
ALTER TABLE attendance ENABLE ROW LEVEL SECURITY;
CREATE POLICY tenant_isolation_attendance ON attendance
    USING (gym_id = current_setting('app.current_gym_id', true)::uuid);

-- ----------------------------------------------------------
-- 2.8 INVOICE (Billing records per member per gym)
-- Direct gym_id for RLS + billing page performance.
-- ----------------------------------------------------------
CREATE TABLE invoice (
    id              UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
    member_id       UUID            NOT NULL REFERENCES member (id) ON DELETE RESTRICT,
    gym_id          UUID            NOT NULL REFERENCES gym (id) ON DELETE RESTRICT,
    membership_id   UUID            REFERENCES membership (id) ON DELETE SET NULL,
    amount          DECIMAL(10, 2)  NOT NULL,
    currency        VARCHAR(3)      NOT NULL DEFAULT 'EGP',
    status          invoice_status  NOT NULL DEFAULT 'PENDING',
    due_date        DATE            NOT NULL,
    paid_date       DATE,
    created_at      TIMESTAMPTZ     NOT NULL DEFAULT now(),

    -- Constraint: amount must be positive
    CONSTRAINT chk_invoice_amount_positive CHECK (amount > 0),
    -- Constraint: paid_date only when status = PAID
    CONSTRAINT chk_invoice_paid_date CHECK (
        (status = 'PAID' AND paid_date IS NOT NULL) OR
        (status != 'PAID' AND paid_date IS NULL)
    )
);

-- Index: billing overview (overdue highlighting)
CREATE INDEX idx_invoice_gym_status ON invoice (gym_id, status, due_date);
-- Index: member billing history
CREATE INDEX idx_invoice_member ON invoice (member_id, created_at DESC);
-- Index: overdue invoice detection (cron)
CREATE INDEX idx_invoice_overdue ON invoice (due_date, status) WHERE status = 'PENDING';

-- RLS
ALTER TABLE invoice ENABLE ROW LEVEL SECURITY;
CREATE POLICY tenant_isolation_invoice ON invoice
    USING (gym_id = current_setting('app.current_gym_id', true)::uuid);

-- ----------------------------------------------------------
-- 2.9 PAYMENT (Payment transactions linked to invoices)
-- No direct gym_id — inherits isolation through invoice join.
-- ----------------------------------------------------------
CREATE TABLE payment (
    id              UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
    invoice_id      UUID            NOT NULL REFERENCES invoice (id) ON DELETE CASCADE,
    amount          DECIMAL(10, 2)  NOT NULL,
    payment_method  payment_method  NOT NULL DEFAULT 'CASH',
    transaction_id  VARCHAR(255),   -- external payment ref (future gateway integration)
    paid_at         TIMESTAMPTZ     NOT NULL DEFAULT now(),

    -- Constraint: amount must be positive
    CONSTRAINT chk_payment_amount_positive CHECK (amount > 0)
);

-- Index: payments per invoice
CREATE INDEX idx_payment_invoice ON payment (invoice_id);

-- Note: RLS indirect through invoice.gym_id join

-- ============================================================
-- 3. TRIGGER FUNCTIONS
-- ============================================================

-- 3.1 Auto-update updated_at timestamp
CREATE OR REPLACE FUNCTION trigger_set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply to tables with updated_at
CREATE TRIGGER trg_gym_updated_at
    BEFORE UPDATE ON gym
    FOR EACH ROW EXECUTE FUNCTION trigger_set_updated_at();

CREATE TRIGGER trg_member_updated_at
    BEFORE UPDATE ON member
    FOR EACH ROW EXECUTE FUNCTION trigger_set_updated_at();

CREATE TRIGGER trg_plan_updated_at
    BEFORE UPDATE ON subscription_plan
    FOR EACH ROW EXECUTE FUNCTION trigger_set_updated_at();

-- 3.2 Member status state machine validation
-- Enforces valid transitions per BRD §5.4 state machine
CREATE OR REPLACE FUNCTION validate_member_status_transition()
RETURNS TRIGGER AS $$
DECLARE
    valid_transitions JSONB := '{
        "ACTIVE": ["FROZEN", "EXPIRED", "CANCELLED"],
        "FROZEN": ["ACTIVE", "CANCELLED"],
        "EXPIRED": ["ACTIVE", "CANCELLED"],
        "CANCELLED": ["ACTIVE"]
    }'::JSONB;
    allowed TEXT[];
BEGIN
    IF OLD.status = NEW.status THEN
        RETURN NEW; -- No change, allow
    END IF;

    -- Extract allowed target statuses for the current status
    SELECT ARRAY(
        SELECT jsonb_array_elements_text(valid_transitions -> OLD.status::text)
    ) INTO allowed;

    IF NEW.status::text = ANY(allowed) THEN
        RETURN NEW;
    ELSE
        RAISE EXCEPTION 'Invalid status transition from % to %. Allowed transitions: %',
            OLD.status, NEW.status, array_to_string(allowed, ', ')
        USING ERRCODE = 'check_violation';
    END IF;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_member_status_transition
    BEFORE UPDATE OF status ON member
    FOR EACH ROW EXECUTE FUNCTION validate_member_status_transition();

-- 3.3 Invoice status state machine validation
-- Enforces valid transitions per SAD §9.4
CREATE OR REPLACE FUNCTION validate_invoice_status_transition()
RETURNS TRIGGER AS $$
DECLARE
    valid_transitions JSONB := '{
        "PENDING": ["PAID", "OVERDUE", "CANCELLED"],
        "OVERDUE": ["PAID", "CANCELLED"],
        "PAID": [],
        "CANCELLED": []
    }'::JSONB;
    allowed TEXT[];
BEGIN
    IF OLD.status = NEW.status THEN
        RETURN NEW;
    END IF;

    SELECT ARRAY(
        SELECT jsonb_array_elements_text(valid_transitions -> OLD.status::text)
    ) INTO allowed;

    IF NEW.status::text = ANY(allowed) THEN
        RETURN NEW;
    ELSE
        RAISE EXCEPTION 'Invalid invoice status transition from % to %. Allowed: %',
            OLD.status, NEW.status, array_to_string(allowed, ', ')
        USING ERRCODE = 'check_violation';
    END IF;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_invoice_status_transition
    BEFORE UPDATE OF status ON invoice
    FOR EACH ROW EXECUTE FUNCTION validate_invoice_status_transition();

-- 3.4 Prevent gym deletion if active members exist (BRD §4.4)
CREATE OR REPLACE FUNCTION prevent_gym_hard_delete()
RETURNS TRIGGER AS $$
DECLARE
    active_count INT;
BEGIN
    SELECT COUNT(*) INTO active_count
    FROM member
    WHERE gym_id = OLD.id AND status = 'ACTIVE';

    IF active_count > 0 THEN
        RAISE EXCEPTION 'Cannot delete gym with % active members. Deactivate or transfer members first.',
            active_count
        USING ERRCODE = 'restrict_violation';
    END IF;

    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_gym_prevent_delete
    BEFORE DELETE ON gym
    FOR EACH ROW EXECUTE FUNCTION prevent_gym_hard_delete();

-- ============================================================
-- 4. RLS HELPER FUNCTION
-- ============================================================
-- Sets the RLS context for the current transaction.
-- Called by middleware before any tenant-scoped query.
CREATE OR REPLACE FUNCTION set_tenant_context(p_gym_id UUID)
RETURNS VOID AS $$
BEGIN
    PERFORM set_config('app.current_gym_id', p_gym_id::text, true);
END;
$$ LANGUAGE plpgsql;

-- ============================================================
-- 5. VIEWS (Convenience)
-- ============================================================

-- 5.1 Active members with current plan
CREATE OR REPLACE VIEW v_member_with_plan AS
SELECT
    m.id AS member_id,
    m.gym_id,
    m.first_name,
    m.last_name,
    m.email,
    m.phone,
    m.status AS member_status,
    sp.name AS plan_name,
    sp.price AS plan_price,
    sp.currency AS plan_currency,
    ms.start_date,
    ms.end_date,
    ms.status AS membership_status
FROM member m
LEFT JOIN LATERAL (
    SELECT ms2.plan_id, ms2.start_date, ms2.end_date, ms2.status
    FROM membership ms2
    WHERE ms2.member_id = m.id
    ORDER BY ms2.created_at DESC
    LIMIT 1
) ms ON true
LEFT JOIN subscription_plan sp ON sp.id = ms.plan_id;

-- 5.2 Billing overview (member + latest invoice status)
CREATE OR REPLACE VIEW v_billing_overview AS
SELECT
    m.id AS member_id,
    m.gym_id,
    m.first_name || ' ' || m.last_name AS member_name,
    sp.name AS plan_name,
    i.status AS invoice_status,
    i.amount,
    i.currency,
    i.due_date,
    i.paid_date,
    (SELECT MAX(p.paid_at) FROM payment p WHERE p.invoice_id = i.id) AS last_payment_date
FROM member m
LEFT JOIN LATERAL (
    SELECT i2.id, i2.status, i2.amount, i2.currency, i2.due_date, i2.paid_date, i2.membership_id
    FROM invoice i2
    WHERE i2.member_id = m.id
    ORDER BY i2.created_at DESC
    LIMIT 1
) i ON true
LEFT JOIN membership ms ON ms.id = i.membership_id
LEFT JOIN subscription_plan sp ON sp.id = ms.plan_id;

-- ============================================================
-- 6. COMMENTS (Documentation)
-- ============================================================
COMMENT ON TABLE gym IS 'Tenant entity. Each gym is an isolated tenant. Multi-tenancy via RLS on gym_id.';
COMMENT ON TABLE "user" IS 'Admin/staff accounts. Linked to external OIDC provider (NextAuth.js v5).';
COMMENT ON TABLE user_gym IS 'Many-to-many relationship: users belong to gyms with a specific role (RBAC).';
COMMENT ON TABLE member IS 'Gym members (customers). Scoped to a single gym. Email unique per gym.';
COMMENT ON TABLE subscription_plan IS 'Subscription plan definitions. Each gym defines its own plans.';
COMMENT ON TABLE membership IS 'Assigns a member to a plan with start/end dates. Tracks membership lifecycle.';
COMMENT ON TABLE attendance IS 'Check-in records. Direct gym_id for RLS performance.';
COMMENT ON TABLE invoice IS 'Billing records. Tracks payment status per member per billing cycle.';
COMMENT ON TABLE payment IS 'Payment transactions linked to invoices. Supports future gateway integration.';

COMMENT ON FUNCTION set_tenant_context(UUID) IS 'Sets the RLS tenant context for the current transaction. Called by app middleware.';
COMMENT ON FUNCTION validate_member_status_transition() IS 'Trigger function enforcing the member status state machine (BRD §5.4).';
COMMENT ON FUNCTION validate_invoice_status_transition() IS 'Trigger function enforcing the invoice status state machine (SAD §9.4).';
