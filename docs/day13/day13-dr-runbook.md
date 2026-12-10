# Day 13 — Backup and Disaster Recovery Runbook

## Scope

This runbook documents the observed development environment and safe recovery procedures for FinSecure-Cloud-v2. It does not authorize destructive testing against the live development workload.

## Recovery objectives

| Objective | Project target | Measured result |
|---|---:|---|
| Recovery Point Objective (RPO) | 15 minutes | Not measured |
| Recovery Time Objective (RTO) | 60 minutes | Not measured |

Targets are taken from the internship project specification. Do not report them as achieved until a timed restore and validation exercise has been completed.

## Observed AWS backup posture

### RDS PostgreSQL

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
- Multi-AZ: disabled

No database restore was executed. A restore test must target a separate temporary DB instance, use an approved cost window, and must never overwrite or modify the existing database.

### S3

Versioning was verified as enabled on:
- `finsecure-cloud-dev-615609072851-ap-south-2-data`
- `finsecure-cloud-dev-615609072851-ap-south-2-audit`
- `finsecure-cloud-dev-615609072851-ap-south-2-s3-logs`
- `finsecure-terraform-state-615609072851-ap-south-1`
- `finsecure-terraform-state-615609072851-ap-south-2`

Versioning query for `finsecure-615609072851-ap-south-1-data` returned no configuration, so its versioning status is unconfirmed / not enabled.

For the Hyderabad application data bucket, no replication configuration and no lifecycle configuration were found. Replication and lifecycle status for the other buckets has not been inspected.

### AWS Backup

In `ap-south-2`, no AWS Backup vaults and no backup plans were returned. RDS native automated backups remain separately configured and active.

## Kubernetes recovery posture

- EKS cluster: `finsecure-cloud-dev`
- Kubernetes version: `1.37.3`
- Worker nodes observed: one Ready node
- API deployment: `finsecure-dev/finsecure-api`, 1 desired / 1 available
- API Service endpoint: `10.20.11.136:8000`
- API PDB: `minAvailable: 1`, allowed disruptions: 0
- API HPA: minimum 1, maximum 2, current replicas 1, CPU target 70%
- Startup, readiness and liveness probes are configured.
- The Deployment uses RollingUpdate with maxUnavailable 1 and maxSurge 0.

The single-node / single-replica arrangement is a single point of failure. Do not delete the API pod, drain the only node, or force a rollout as a game-day test. The PDB blocks voluntary eviction at the current replica count, but it does not provide node-failure availability.

## Safe recovery procedure

### RDS point-in-time recovery (PITR)

1. Confirm the source DB identifier, region, encryption key, and latest restorable time.
2. Select a recovery timestamp within the reported restore window.
3. Obtain approval for a separate temporary DB instance and its estimated hourly/storage cost.
4. Restore to a new DB identifier; never restore over the source.
5. Wait for the restored DB to become available.
6. Validate schema, expected synthetic records, transaction consistency, and application connectivity using approved credentials.
7. Record start/end timestamps, selected recovery point, validation results, and any data gap.
8. Delete only the explicitly created temporary test instance after validation and approval; retain required evidence.

### Kubernetes pod recovery

1. Confirm the API Deployment, ReplicaSet, Service endpoint, PDB, HPA, node readiness, and image availability.
2. For a future controlled test, first establish at least two schedulable replicas and sufficient node capacity, then confirm the PDB permits the planned disruption.
3. Obtain an approved maintenance window and monitor readiness and the external health endpoint.
4. Trigger only the approved test action; record outage/recovery timestamps and pod events.
5. Do not perform this test in the current one-node / one-replica state.

### S3 object recovery

1. Identify the bucket, object key, and incident time.
2. For versioned buckets, list object versions and delete markers.
3. Confirm the intended prior version with the data owner.
4. Restore by copying the selected version to the original key or a separate recovery key.
5. Validate object integrity and application behavior; preserve audit records.

## Escalation and safety

- Never expose database passwords, access keys, session tokens, or customer data in evidence.
- Use synthetic data only.
- Preserve the original database and existing AWS resources.
- Review KMS key permissions before PITR.
- Check AWS pricing and the project budget before creating a restored DB, enabling replication, increasing retention, or adding EKS capacity.
- If a restore cannot be tested safely within the budget/window, document it as not tested rather than claiming success.

## Current limitations

- No RDS restore test has been run.
- No Kubernetes failure game day has been run.
- No S3 cross-region replication is configured on the inspected Hyderabad data bucket.
- No AWS Backup vaults or plans exist in the inspected region.
- Multi-AZ is disabled; EKS has one worker node.
