
-- FinSecure Cloud - Day 4 synthetic seed records
-- All names, contact details and transactions are fictional.

INSERT INTO customers
    (customer_id, full_name, email, phone_masked, kyc_status)
VALUES
    ('11111111-1111-4111-8111-111111111111',
     'Alex Morgan', 'alex.morgan@example.com', 'XXXXXX1201', 'VERIFIED'),
    ('22222222-2222-4222-8222-222222222222',
     'Jamie Taylor', 'jamie.taylor@example.com', 'XXXXXX3402', 'PENDING')
ON CONFLICT DO NOTHING;

INSERT INTO accounts
    (account_id, customer_id, account_type, account_status, currency, balance)
VALUES
    ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
     '11111111-1111-4111-8111-111111111111',
     'SAVINGS', 'ACTIVE', 'INR', 25000.00),
    ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',
     '22222222-2222-4222-8222-222222222222',
     'SAVINGS', 'ACTIVE', 'INR', 18000.00)
ON CONFLICT DO NOTHING;

INSERT INTO transactions
    (transaction_id, source_account_id, target_account_id,
     amount, currency, transaction_status, risk_score, idempotency_key)
VALUES
    ('33333333-3333-4333-8333-333333333333',
     'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
     'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',
     1250.00, 'INR', 'COMPLETED', 12.50,
     'DAY4-SYNTHETIC-TRANSFER-001')
ON CONFLICT DO NOTHING;

INSERT INTO audit_events
    (audit_event_id, actor, action, resource, result,
     source, correlation_id)
VALUES
    ('44444444-4444-4444-8444-444444444444',
     'synthetic-user-001', 'CREATE_CUSTOMER',
     'customer/11111111-1111-4111-8111-111111111111',
     'SUCCESS', 'day4-seed-script',
     '55555555-5555-4555-8555-555555555555'),
    ('66666666-6666-4666-8666-666666666666',
     'synthetic-user-001', 'SIMULATE_TRANSFER',
     'transaction/33333333-3333-4333-8333-333333333333',
     'SUCCESS', 'day4-seed-script',
     '55555555-5555-4555-8555-555555555555')
ON CONFLICT DO NOTHING;
