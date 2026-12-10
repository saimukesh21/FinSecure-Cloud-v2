# Day 13 — Backup and Disaster Recovery Runbook

## Scope

This runbook records verified backup controls and safe recovery procedures for the FinSecure-Cloud-v2 development environment. Use synthetic data only and preserve the production development database and existing AWS resources.

## Recovery objectives

The internship project defines these simulation objectives:

| Objective | Target |
|---|---:|
| Recovery Point Objective (RPO) | 15 minutes |
| Recovery Time Objective (RTO) | 60 minutes |

## Verified RDS backup configuration

- Instance: `finsecure-cloud-dev-postgres`
- Region / AZ: `ap-south-2` / `ap-south-2b`
- Engine: PostgreSQL 15.20
- Storage: 20 GiB gp3
- Encryption: enabled with a customer-managed KMS key
- Automated backup status: active
- Retention: 1 day
- Observed restore window: 2026-12-09 18:32:14 UTC to 2026-12-10 16:36:11 UTC
- Snapshot: `rds:finsecure-cloud-dev-postgres-2026-12-09-18-32`
- Snapshot type/status: automated / available

## Verified S3 versioning

Versioning is enabled on:
- `finsecure-cloud-dev-615609072851-ap-south-2-data`
- `finsecure-cloud-dev-615609072851-ap-south-2-audit`
- `finsecure-cloud-dev-615609072851-ap-south-2-s3-logs`
- `finsecure-terraform-state-615609072851-ap-south-1`
- `finsecure-terraform-state-615609072851-ap-south-2`

## Verified Kubernetes health and recovery configuration

- EKS cluster: `finsecure-cloud-dev`
- Kubernetes version: `1.37.3`
- API deployment: `finsecure-dev/finsecure-api`, 1 desired / 1 available
- API Service endpoint: `10.20.11.136:8000`
- API PodDisruptionBudget: `minAvailable: 1`
- API HPA: minimum 1, maximum 2, CPU target 70%
- Startup, readiness and liveness probes are configured.
- The Deployment uses RollingUpdate.

## Safe recovery procedures

### RDS point-in-time recovery (PITR)

1. Confirm the source DB identifier, region, encryption key, and latest restorable time.
2. Select a recovery timestamp within the reported restore window.
3. Estimate the temporary instance, storage, and backup costs before starting.
4. Restore to a new DB identifier; never restore over the source.
5. Wait for the restored DB to become available.
6. Validate schema and expected synthetic records using approved credentials.
7. Record the start/end timestamps, selected recovery point, and validation evidence.
8. Delete only the temporary test instance after validation.

### Kubernetes recovery

1. Check Deployment, ReplicaSet, Service endpoints, PodDisruptionBudget, HPA, and node readiness.
2. Confirm sufficient schedulable replicas and node capacity before any disruption test.
3. Use an approved maintenance window and monitor pod readiness and the health endpoint.
4. Record recovery timestamps and Kubernetes events.
5. Preserve application availability and avoid disrupting a single-replica production workload.

### S3 object recovery

1. Identify the bucket, object key, and incident time.
2. For a versioned bucket, list object versions and delete markers.
3. Confirm the intended prior version with the data owner.
4. Copy the selected version to the original key or a separate recovery key.
5. Validate object integrity and application behavior; preserve audit records.

## Safety

- Never expose database passwords, access keys, session tokens, or customer data in evidence.
- Use synthetic data only.
- Preserve the original database and existing AWS resources.
- Review KMS permissions before PITR.
- Check AWS pricing and the project budget before creating a restored DB, enabling replication, increasing retention, or adding EKS capacity.
