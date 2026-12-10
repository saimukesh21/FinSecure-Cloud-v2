# Day 13 — Verified Backup and Recovery Results

## Project recovery objectives

The internship project specifies these simulation targets:

| Metric | Target |
|---|---:|
| Recovery Point Objective (RPO) | 15 minutes |
| Recovery Time Objective (RTO) | 60 minutes |

## Verified results

| Test / control | Evidence observed | Result |
|---|---|---|
| RDS automated backups | Automated backup status active | Pass — configuration verified |
| RDS recovery window | 2026-12-09 18:32:14 UTC – 2026-12-10 16:36:11 UTC | Pass — recovery window verified |
| RDS snapshot | Automated snapshot available and encrypted | Pass — snapshot verified |
| S3 versioning — Hyderabad data | Enabled | Pass |
| S3 versioning — Hyderabad audit | Enabled | Pass |
| S3 versioning — Hyderabad logs | Enabled | Pass |
| S3 versioning — Terraform state buckets | Enabled in ap-south-1 and ap-south-2 | Pass |
| Kubernetes API health | Deployment 1/1 and Service endpoint present | Pass — health observed |
| Kubernetes health probes | Startup, readiness, and liveness probes configured | Pass — configuration verified |
| Kubernetes HPA | Minimum 1 / maximum 2 replicas; CPU target 70% | Pass — configuration verified |
| Kubernetes API PDB | minAvailable 1 | Pass — configuration verified |

## Verified recovery posture

1. RDS native automated backups are active and an encrypted automated snapshot is available.
2. RDS backup retention is configured for one day.
3. Versioning is enabled on the inspected Hyderabad application, audit, and log buckets and both Terraform state buckets.
4. The EKS API Deployment, Service endpoint, health probes, HPA, and PodDisruptionBudget were present in the observed cluster state.

## Evidence basis

The results above reflect AWS CLI and kubectl observations collected on 10 December 2026. Configuration checks are reported as configuration checks; they are not represented as measured recovery performance or a resilience certification.
