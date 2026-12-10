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

## OWASP ZAP baseline scan

**Status: executed; findings recorded.**

- **Target:** `https://api.phoenixcc.website`
- **Scan type:** ZAP Baseline / passive scan; no active or destructive testing
- **URLs reported by ZAP:** 3 (root, `/robots.txt`, `/sitemap.xml`)
- **Console summary:** 59 PASS, 9 WARN, 0 FAIL, 0 in progress
- **JSON report:** 11 distinct alert names; the JSON includes two additional cross-origin policy alerts not shown in the console's WARN-NEW summary. Preserve this distinction rather than treating the counts as interchangeable.
- **Evidence files:** `docs/day12/day12-zap-report.html`, `docs/day12/day12-zap-report.json`
- **Observation:** The root returned a Cognito-hosted sign-in response (200); robots.txt and sitemap.xml returned 403. This unauthenticated scan does not assess authenticated banking API operations.

### ZAP alert register

| Alert | ZAP risk label | Observed evidence / scope | Assessment and disposition |
|---|---|---|---|
| Content Security Policy (CSP) Header Not Set | Medium (High) | Root, robots.txt and sitemap.xml | Review response-header ownership and browser use. 403 responses are included; do not apply a browser policy blindly to API responses. |
| Sub Resource Integrity Attribute Missing | Medium (High) | Cognito Hosted UI references Bootstrap CSS, Cognito login CSS and Cognito advanced-security JavaScript on CloudFront | Provider-hosted Cognito assets; document as externally managed. Do not modify AWS-managed HTML. |
| Cross-Domain JavaScript Source File Inclusion | Low (Medium) | Cognito advanced-security JavaScript from CloudFront | Expected external Cognito dependency observed; verify domain is AWS-managed and avoid changing provider-managed content. |
| Cross-Origin-Embedder-Policy Header Missing or Invalid | Low (Medium) | Root response | Review applicability to the hosted sign-in page; avoid compatibility-breaking header changes without testing. |
| Cross-Origin-Opener-Policy Header Missing or Invalid | Low (Medium) | Root response | Review applicability to the hosted sign-in page; avoid compatibility-breaking header changes without testing. |
| Cross-Origin-Resource-Policy Header Missing or Invalid | Low (Medium) | Root response | Review applicability to the hosted sign-in page and API resource model. |
| Permissions Policy Header Not Set | Low (Medium) | Root, robots.txt and sitemap.xml | Consider a restrictive policy where browser features are used; validate ownership and impact first. |
| Server Leaks Version Information via Server header | Low (High) | Response header `awselb/2.0` on root and two 403 paths | Identifies the AWS load balancer family, not an application server version. Review whether ALB response-header modification is supported and appropriate; no change made. |
| Strict-Transport-Security Header Not Set | Low (High) | Root and two 403 paths over HTTPS | Important hardening candidate. Review HSTS at the ALB/response-header layer, domain scope and preload implications before enabling. HTTPS redirect alone is not equivalent to HSTS. |
| Non-Storable Content | Informational (Medium) | Root had both 403 and `no-store` observations | `no-store` is generally protective for sensitive responses; treat this as informational and verify actual cache directives. |
| Session Management Response Identified | Informational (Medium) | `XSRF-TOKEN` identified | Detection is informational, not a session vulnerability. Review cookie attributes in the relevant authenticated flow; do not infer weakness from identification alone. |

### ZAP interpretation and limitations

The ZAP report's HTML and JSON files are retained as primary evidence. The console summary reported nine warning categories; JSON extraction identified eleven distinct alert names, including COOP and CORP. Keep both source outputs and explain this reporting difference.

The scan was unauthenticated and observed the Cognito Hosted UI at the root, not a verified authenticated banking transaction flow. Findings involving CloudFront-hosted CSS/JavaScript appear to concern Cognito-managed sign-in assets. Findings on 403 responses may reflect ALB/Cognito denial responses. These are observations requiring ownership and applicability review, not proof of exploitable defects.

No confirmed exploitable vulnerability was demonstrated by this passive baseline scan. No authenticated API testing, active scanning, exploitation, or third-party scanning was performed.

## Remediation and closure

1. Confirm AWS service eligibility and pricing before enabling GuardDuty, Security Hub, Inspector or Macie.
2. Review paid AWS Config recording charges.
3. Review HSTS and applicable response headers at the correct owning layer (ALB versus Cognito Hosted UI); test before changing production-like traffic.
4. Treat Cognito/CloudFront asset findings as provider-managed unless ownership evidence indicates otherwise.
5. Revisit RDS PITR/retention under Day 13.
6. Keep findings open until supporting evidence verifies remediation. Do not close informational/provider-managed observations as vulnerabilities without further validation.

**Compliance note:** This is a control-mapping exercise, not an RBI attestation, PCI DSS assessment, certification or guarantee of regulatory compliance. Use synthetic data only.
