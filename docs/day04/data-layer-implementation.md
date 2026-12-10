
# Day 4 — Data Layer Implementation

## 1. Objective

Implement the FinSecure data layer in accordance with the Day 4 requirements in the Career Solutions Advanced BFSI Cloud Computing Internship Project.

The implementation covers:
- Amazon RDS for PostgreSQL in private subnets.
- A DynamoDB table for application records.
- An encrypted Amazon S3 application data bucket.
- Database schema creation and synthetic test records.
- A Redis lab using a local Docker container.

## 2. Infrastructure

### 2.1 Amazon RDS for PostgreSQL

| Setting | Implemented value |
|---|---|
| DB identifier | `finsecure-cloud-dev-postgres` |
| Engine | PostgreSQL 15.20 |
| Instance class | `db.t4g.micro` |
| Storage | 20 GB gp3 |
| Region | `ap-south-2` |
| Public access | Disabled |
| Network | Private DB subnet group across two Availability Zones |
| Security group | PostgreSQL port 5432 allowed only from the application security group |
| Encryption | AWS KMS customer-managed key |
| Automated backups | Enabled; 1-day retention |
| Deletion protection | Enabled |
| Master credentials | Managed by Amazon RDS through Secrets Manager |
| TLS | PostgreSQL SSL enforced through `rds.force_ssl=1` |

**Availability limitation:** The deployed DB instance is Single-AZ (`MultiAZ=false`). The project PDF requests Multi-AZ. The AWS Free account plan constraint was retained, and no paid upgrade was performed. This is a documented deviation from the PDF requirement.

### 2.2 DynamoDB

| Setting | Implemented value |
|---|---|
| Table | `finsecure-cloud-dev-records` |
| Billing | PAY_PER_REQUEST |
| Partition key | `record_id` (String) |
| Encryption | AWS KMS |
| Point-in-time recovery | Enabled |

A synthetic validation item was inserted and retrieved successfully:

- `record_id`: `DAY4-TEST-001`
- `record_type`: `CUSTOMER`
- `customer_name`: `Alex Morgan`
- `account_status`: `ACTIVE`
- `environment`: `DEV`

### 2.3 Encrypted S3 data bucket

Bucket: `finsecure-cloud-dev-615609072851-ap-south-2-data`

Configuration:
- Public access blocked.
- Versioning enabled.
- Server-side encryption using the project KMS key.
- S3 Bucket Key enabled.
- Bucket policy denies insecure transport.

A test object was uploaded and downloaded. The downloaded file matched the original file (`FC: no differences encountered`).

### 2.4 Redis lab

A local Redis 7 Alpine container was used:

- Container: `finsecure-day4-redis-lab`
- Port binding: `127.0.0.1:6379`
- Append-only persistence enabled.

Validation:
- Redis `PING` returned `PONG`.
- A test key was written and read successfully.
- Persistence status reported AOF enabled and the last write successful.

**Managed Redis limitation:** Amazon ElastiCache replication group creation was attempted but failed with an AWS `InvalidCredentialsException`. No managed Redis replication group was deployed. The local Docker Redis instance is a lab fallback, not an AWS-managed production service.

## 3. PostgreSQL schema and synthetic data

Canonical SQL files:
- `data/schema.sql`
- `data/seed.sql`

The Lambda deployment copy is maintained under:
- `day4-rds-runner/schema.sql`
- `day4-rds-runner/seed.sql`

Binary comparison confirmed that both deployment copies match the canonical SQL files.

The PostgreSQL schema creates four tables:

1. `customers`
2. `accounts`
3. `transactions`
4. `audit_events`

The schema includes primary keys, foreign keys, uniqueness rules, check constraints and supporting indexes.

The seed script uses fictional synthetic records and `ON CONFLICT DO NOTHING` to support repeatable execution.

### RDS migration result

A temporary Lambda helper connected to the private RDS instance from the VPC and retrieved database credentials from Secrets Manager.

Connection test:

```text
status: CONNECTED
database: finsecure
database_user: finsecureadmin
tls: enabled
server_version: PostgreSQL 15.20
```

Schema and seed execution:

```text
status: SUCCESS
schema_statements: 10
seed_statements: 4
```

Verified table counts:

| Table | Records |
|---|---:|
| customers | 2 |
| accounts | 2 |
| transactions | 1 |
| audit_events | 2 |

The records are synthetic and intended only for this development lab.

## 4. Security controls

- RDS is not publicly accessible.
- RDS security group ingress is restricted to the application security group on port 5432.
- Database credentials are stored in Secrets Manager.
- The Lambda helper has narrowly scoped access to the RDS secret and KMS decrypt operation.
- PostgreSQL SSL is enabled and the connection test reported TLS enabled.
- DynamoDB and S3 use the project KMS key.
- S3 public access is blocked and insecure transport is denied.
- No real customer or financial data was used.

## 5. Terraform validation

The Terraform configuration was formatted and validated.

Commands:

```cmd
terraform fmt -recursive
terraform validate
terraform plan
```

Results:
- Formatting completed.
- Validation returned `Success! The configuration is valid.`
- The latest plan returned `No changes. Your infrastructure matches the configuration.`

No additional Terraform apply was required after the final configuration corrections.

## 6. Backup validation

RDS automated backup retention is configured for one day.

AWS reported a non-empty `LatestRestorableTime` during the final DB verification, confirming that a restorable backup point existed at that time.

## 7. Deviations and outstanding limitations

| PDF requirement | Actual implementation | Status |
|---|---|---|
| RDS PostgreSQL Multi-AZ | Private encrypted Single-AZ RDS instance | Partial; Multi-AZ not deployed |
| Managed Redis lab | Local Redis Docker container | Partial; ElastiCache creation failed |
| DynamoDB table | Encrypted PAY_PER_REQUEST table with PITR | Implemented |
| Encrypted S3 bucket | Private, versioned, KMS-encrypted bucket | Implemented |
| Schema and synthetic records | Four PostgreSQL tables and synthetic seed records | Implemented and tested |
| Automated RDS backups | One-day retention and restorable backup point verified | Implemented |

These limitations must remain visible in the project report. Do not describe Multi-AZ RDS or managed ElastiCache as completed.

## 8. Cost and resource notes

The deployed RDS instance and existing NAT Gateway can incur ongoing charges. KMS, Secrets Manager, CloudTrail, AWS Config, VPC Flow Logs, S3 storage and requests may also contribute to usage costs.

The project remains on the AWS Free account plan. The existing monthly budget and notifications should continue to be monitored. Credits do not guarantee that all services or usage are free.

## 9. Evidence collection

Screenshots and other formal evidence are intentionally deferred until the final project evidence pass, as requested. The implementation and test results above record the current technical status.
