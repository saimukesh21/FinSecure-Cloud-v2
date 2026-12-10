# Day 12 — Security findings register

**Project:** FinSecure-Cloud-v2  
**Environment:** dev  
**AWS region inspected:** ap-south-2  
**Assessment date:** 2026-12-10  
**Scope:** Existing project-owned AWS environment and synthetic application data only.

## Evidence-based service inventory

| Control/service | Observed result | Status | Follow-up |
|---|---|---|---|
| GuardDuty | `list-detectors` returned `SubscriptionRequiredException` | Not verified/enabled | Check account service subscription/eligibility; do not claim findings coverage |
| Security Hub | `describe-hub` returned `SubscriptionRequiredException` | Not verified/enabled | Check service subscription/eligibility before activation |
| Inspector | `get-configuration` returned `SubscriptionRequiredException` | Not verified/enabled | Check service subscription/eligibility and pricing before activation |
| AWS Config | Recorder `finsecure-cloud-dev-configuration-recorder` exists; all supported resource types; continuous; recording scope `PAID` | Active; cost review required | Review billing and recording scope; retain evidence before any change |
| Macie | `macie2` endpoint connection failed for `ap-south-2` | Not verified | Recheck supported region/endpoint and account eligibility |
| AWS Backup | `list-backup-vaults` returned an empty list | No vault found | Backup design and RDS native backups tracked under Day 13 |
| RDS | `finsecure-cloud-dev-postgres` is available; backup retention is 1 day | Active; retention below 15-minute RPO objective without PITR verification | Day 13: inspect PITR and backup configuration |

## Findings

### D12-01 — Managed threat-detection services not confirmed
The GuardDuty, Security Hub and Inspector API calls returned `SubscriptionRequiredException`. This is not evidence that the services are active, and no coverage or clean findings can be claimed. Determine account/service eligibility and pricing before enabling.

### D12-02 — AWS Config uses paid continuous recording
The existing recorder is configured for all supported resource types, continuous recording and `recordingScope: PAID`. This can incur ongoing charges. Review Cost Explorer/Billing and the recorder's necessity. Do not disable or change it without reviewing project impact and preserving required evidence.

### D12-03 — Macie session could not be queried
The Macie API endpoint could not be reached in `ap-south-2`. Treat Macie status as unknown, not disabled or clean. Recheck region support and service access before a lab scan.

### D12-04 — RDS backup retention is one day
The existing database is available with a one-day automated backup retention period. Verify point-in-time recovery status and whether this meets the project recovery design during Day 13. Do not alter the production-like database during this security assessment.

### D12-05 — Security event alert requires triage
The Day 11 Kubernetes API authorization alarm observed 403 denials from AWS-managed EKS components (including `eks:az-poller` and `eks:node-manager` in earlier sampled events). These appear consistent with managed-component authorization denials, but require AWS-side confirmation. Do not weaken RBAC to suppress the alert.

### D12-06 — Synthetic failure message in DLQ
The transaction DLQ contains the intentionally forced Day 8 test event `evt-day8-fail-001`, with `force_failure=true` and approximate receive count 6. Preserve it as test evidence; do not purge or delete it during this assessment.

## OWASP ZAP test

**Status: pending execution.** The owned application hostname `api.phoenixcc.website` redirects unauthenticated requests to Cognito. Only a passive/baseline scan of the owned test endpoint is in scope. Do not bypass authentication, submit real customer data, run destructive active scans, or scan third-party targets. Record the ZAP version, exact target, timestamp, exit status, report path and findings after execution.

## Remediation and closure

1. Confirm AWS service eligibility and pricing before enabling GuardDuty, Security Hub, Inspector or Macie.
2. Review paid AWS Config recording charges.
3. Complete a ZAP baseline scan against the owned endpoint, preserving authentication boundaries.
4. Revisit RDS PITR/retention under Day 13.
5. Keep all findings open until supporting evidence verifies remediation.

**Compliance note:** This is a control-mapping exercise, not an RBI attestation, PCI DSS assessment, certification or guarantee of regulatory compliance. Use synthetic data only.
