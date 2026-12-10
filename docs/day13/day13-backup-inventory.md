# Day 13 — Backup Inventory

Observed on 10 December 2026 using read-only AWS CLI commands.

## RDS

| Resource | Observed configuration |
|---|---|
| DB instance | `finsecure-cloud-dev-postgres` |
| Region / AZ | `ap-south-2` / `ap-south-2b` |
| Engine | PostgreSQL 15.20 |
| Allocated storage | 20 GiB gp3 |
| Encryption | Enabled |
| Automated backup status | Active |
| Retention | 1 day |
| Restore window | 2026-12-09 18:32:14.911 UTC – 2026-12-10 16:36:11 UTC |
| Snapshot | `rds:finsecure-cloud-dev-postgres-2026-12-09-18-32` |
| Snapshot type / status | automated / available |
| Multi-AZ | false |

## S3 versioning

| Bucket | Versioning result |
|---|---|
| `finsecure-cloud-dev-615609072851-ap-south-2-data` | Enabled |
| `finsecure-cloud-dev-615609072851-ap-south-2-audit` | Enabled |
| `finsecure-cloud-dev-615609072851-ap-south-2-s3-logs` | Enabled |
| `finsecure-terraform-state-615609072851-ap-south-1` | Enabled |
| `finsecure-terraform-state-615609072851-ap-south-2` | Enabled |
| `finsecure-615609072851-ap-south-1-data` | No configuration returned; confirm whether unconfigured or suspended |

For `finsecure-cloud-dev-615609072851-ap-south-2-data`:
- Replication: not configured.
- Lifecycle: not configured.

Other buckets' replication and lifecycle configurations were not inspected.

## AWS Backup

Region `ap-south-2`:
- Backup vaults: none returned.
- Backup plans: none returned.

## Kubernetes

| Resource | Observed state |
|---|---|
| EKS cluster | `finsecure-cloud-dev` |
| Ready worker nodes | 1 |
| API Deployment | 1 desired / 1 available |
| API Service endpoint | `10.20.11.136:8000` |
| API PDB | minAvailable 1; allowed disruptions 0 |
| API HPA | min 1, max 2, current 1; CPU 4% / 70% target |
| Health probes | startup, readiness, liveness configured |

## Interpretation

Inventory checks confirm configured backup controls, not successful recovery. No database restore, pod failure, node failure, or cross-region recovery test was performed. The project RPO 15-minute and RTO 60-minute values remain targets pending timed tests.
