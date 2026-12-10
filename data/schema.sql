
-- FinSecure Cloud - Day 4 relational database schema
-- Synthetic learning data only. No real customer information.

CREATE TABLE IF NOT EXISTS customers (
    customer_id UUID PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(254) NOT NULL UNIQUE,
    phone_masked VARCHAR(20) NOT NULL,
    kyc_status VARCHAR(20) NOT NULL
        CHECK (kyc_status IN ('PENDING', 'VERIFIED', 'REJECTED')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS accounts (
    account_id UUID PRIMARY KEY,
    customer_id UUID NOT NULL
        REFERENCES customers(customer_id),
    account_type VARCHAR(20) NOT NULL
        CHECK (account_type IN ('SAVINGS', 'CURRENT')),
    account_status VARCHAR(20) NOT NULL
        CHECK (account_status IN ('ACTIVE', 'FROZEN', 'CLOSED')),
    currency CHAR(3) NOT NULL DEFAULT 'INR',
    balance NUMERIC(18, 2) NOT NULL DEFAULT 0
        CHECK (balance >= 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS transactions (
    transaction_id UUID PRIMARY KEY,
    source_account_id UUID NOT NULL
        REFERENCES accounts(account_id),
    target_account_id UUID NOT NULL
        REFERENCES accounts(account_id),
    amount NUMERIC(18, 2) NOT NULL
        CHECK (amount > 0),
    currency CHAR(3) NOT NULL DEFAULT 'INR',
    transaction_status VARCHAR(20) NOT NULL
        CHECK (transaction_status IN
            ('PENDING', 'COMPLETED', 'FAILED', 'REVERSED')),
    risk_score NUMERIC(5, 2) NOT NULL DEFAULT 0
        CHECK (risk_score BETWEEN 0 AND 100),
    idempotency_key VARCHAR(100) NOT NULL UNIQUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT different_source_and_target
        CHECK (source_account_id <> target_account_id)
);

CREATE TABLE IF NOT EXISTS audit_events (
    audit_event_id UUID PRIMARY KEY,
    actor VARCHAR(100) NOT NULL,
    action VARCHAR(100) NOT NULL,
    resource VARCHAR(150) NOT NULL,
    result VARCHAR(30) NOT NULL
        CHECK (result IN ('SUCCESS', 'FAILURE', 'DENIED')),
    source VARCHAR(100) NOT NULL,
    occurred_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    correlation_id UUID NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_accounts_customer_id
    ON accounts(customer_id);

CREATE INDEX IF NOT EXISTS idx_transactions_source_account
    ON transactions(source_account_id);

CREATE INDEX IF NOT EXISTS idx_transactions_target_account
    ON transactions(target_account_id);

CREATE INDEX IF NOT EXISTS idx_transactions_created_at
    ON transactions(created_at);

CREATE INDEX IF NOT EXISTS idx_audit_events_correlation_id
    ON audit_events(correlation_id);

CREATE INDEX IF NOT EXISTS idx_audit_events_occurred_at
    ON audit_events(occurred_at);
