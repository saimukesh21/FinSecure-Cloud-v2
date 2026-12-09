\# FinSecure Cloud — Data Classification



\## Purpose

Define how data is classified and handled in the FinSecure Cloud learning project.



\## Data usage rule

This project uses synthetic or anonymized data only. Real customer credentials, account numbers, PAN, Aadhaar, card data, and production secrets must never be stored.



\## Classification levels



| Classification | Examples | Handling |

|---|---|---|

| Public | Project documentation, non-sensitive architecture overview | May be shared publicly after review |

| Internal | Infrastructure configuration, test results, internal project notes | Restrict to project participants |

| Confidential | Synthetic customer records, simulated account and transaction records, audit events | Restrict access; encrypt where stored |

| Restricted | Access keys, passwords, tokens, private keys, secret values | Never commit to Git; use a secrets manager or secure environment configuration |



\## Project data entities



\- Customer: synthetic customer ID, masked contact attributes, KYC status.

\- Account: synthetic account ID, account type, status, simulated balance.

\- Transaction: synthetic transaction ID, source and target account, amount, timestamp, status, risk score, idempotency key.

\- Audit event: actor, action, resource, result, source, timestamp, correlation ID.



\## Security handling rules



1\. Use synthetic or anonymized records only.

2\. Do not place credentials or secret values in source code or Git.

3\. Restrict access using least-privilege permissions.

4\. Encrypt sensitive stored data.

5\. Avoid exposing sensitive values in application logs.

6\. Keep audit records for project validation.

7\. Remove temporary test data and chargeable lab resources when no longer needed.



\## Scope

This classification applies to the local repository, cloud lab resources, application data, logs, backups, and project evidence.

