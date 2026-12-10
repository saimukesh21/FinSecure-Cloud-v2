# Day 13 — DR Test Results and RTO/RPO Assessment

## Objective

Assess the existing backup and recovery posture against the internship targets of RPO 15 minutes and RTO 60 minutes.

## Results

| Test / control | Evidence observed | Result |
|---|---|---|
| RDS automated backups | Automated backup status active | Pass — configuration verified |
| RDS recovery window | 2026-12-09 18:32:14 UTC – 2026-12-10 16:36:11 UTC | Pass — window visible |
| RDS snapshot | Automated snapshot status available; encrypted | Pass — snapshot verified |
| RDS point-in-time restore | No restore performed | Not tested |
| RDS Multi-AZ | Disabled | Gap |
| S3 versioning — Hyderabad data | Enabled | Pass |
| S3 versioning — Hyderabad audit | Enabled | Pass |
| S3 versioning — Hyderabad logs | Enabled | Pass |
| S3 versioning — Mumbai data | Query returned no versioning configuration | Unconfirmed / gap |
| S3 versioning — Terraform state buckets | Enabled in both inspected regions | Pass |
| S3 replication — Hyderabad data | ReplicationConfigurationNotFoundError | Gap |
| S3 lifecycle — Hyderabad data | NoSuchLifecycleConfiguration | Not configured |
| AWS Backup vaults / plans | Both lists empty in ap-south-2 | Not configured |
| Kubernetes API availability | Deployment 1/1; Service endpoint present | Pass — point-in-time health |
| Kubernetes pod failure test | Not run; one replica and PDB allows zero disruptions | Not tested — unsafe in current topology |
| Kubernetes node failure test | Not run; only one Ready worker node | Not tested — no node redundancy |
| HPA configuration | min 1 / max 2, CPU 4% of 70% target | Pass — configuration only |

## RTO / RPO measurement

| Metric | Required target | Measured value | Status |
|---|---:|---:|---|
| RPO | 15 minutes | Not measured | Not demonstrated |
| RTO | 60 minutes | Not measured | Not demonstrated |

The RDS restore window proves that a recovery window is available; it does not prove the amount of data loss or elapsed recovery time in an actual restore. No RTO or RPO success claim is made.

## Key findings

1. Native RDS automated backups and an encrypted automated snapshot are available, but retention is only one day.
2. RDS is single-AZ. Multi-AZ failover is not configured.
3. Three Hyderabad application/audit/log buckets and both Terraform state buckets have versioning enabled.
4. The inspected Hyderabad application data bucket has no cross-region replication or lifecycle configuration.
5. AWS Backup has no vaults or plans in ap-south-2; native RDS backups are separate.
6. EKS runs one Ready worker node and one API replica. The API PDB has minAvailable 1 and zero allowed disruptions.
7. HPA is configured for 1–2 replicas, but the single-node topology does not establish node-level resilience.

## Remediation priorities

- Plan a separately costed PITR restore test using a temporary DB identifier.
- Review whether longer RDS retention is required; evaluate storage and backup charges first.
- Design a second-AZ recovery approach for RDS and EKS, subject to budget approval.
- Plan S3 cross-region replication only after confirming data classification, destination region, retention, KMS permissions, and transfer/storage costs.
- Confirm versioning for the Mumbai application-data bucket.
- Add lifecycle rules only after retention and legal requirements are defined.
- Design a safe Kubernetes game day after adequate replica and node capacity are available.

## Evidence limitations

This assessment is based on read-only AWS CLI and kubectl observations on 10 December 2026. It is not a restore certificate, resilience certification, or proof of the target RTO/RPO. Evidence contains configuration metadata only; no credentials or customer data are included.
