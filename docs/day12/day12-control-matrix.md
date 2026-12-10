# Day 12 — Control mapping matrix

This matrix maps implemented project controls and evidence to broad RBI-aligned security principles and PCI DSS concepts. It is an educational mapping only; it does not establish compliance, certification, audit readiness or applicability.

| Security objective | Project control / evidence | RBI-aligned principle | PCI DSS concept | Current assessment |
|---|---|---|---|---|
| Identity and least privilege | IAM roles, EKS access controls, Kubernetes RBAC; inspect policies and bindings | Access governance, need-to-know | Requirement 7: restrict access by business need | Implemented controls exist; full policy review pending |
| Authentication | Cognito-protected ALB application route; unauthenticated root returned Cognito sign-in content | Strong authentication | Requirement 8: identify users and authenticate access | Cognito redirect/hosted sign-in observed; MFA/configuration review pending |
| Network protection | VPC, private database, security groups, ALB ingress | Secure network architecture | Requirement 1: network security controls | Existing infrastructure; rules review pending |
| Encryption in transit | HTTPS listener and Cognito redirect; ZAP target was HTTPS | Confidentiality in transit | Requirement 4: protect data in transit | HTTPS route observed; certificate hostname mismatch on ALB DNS is expected; validate canonical hostname |
| Encryption at rest | AWS-managed storage/database encryption settings (verify actual resource attributes) | Data confidentiality | Requirement 3: protect stored account data | Evidence collection pending; do not assume encryption without inspection |
| Logging and monitoring | CloudWatch EKS/application logs, traces, CloudWatch alarms and SNS | Auditability and continuous monitoring | Requirement 10: log and monitor access | Day 11 implementation exists; alarm triage outstanding |
| Vulnerability management | CI security scans (Semgrep, Gitleaks, Checkov, Trivy); ZAP baseline report in `docs/day12/` | Secure development and vulnerability management | Requirement 6: secure systems and software | ZAP passive baseline: console 59 PASS / 9 WARN / 0 FAIL; JSON lists 11 distinct alert names. No confirmed exploitable issue demonstrated; authenticated API paths not assessed |
| Security configuration | AWS Config recorder (paid continuous recording); ZAP observed missing HSTS/CSP/Permissions Policy and cross-origin headers | Configuration governance | Requirement 2: secure configurations | Recorder active; paid scope/cost review required. Header findings need ownership/applicability review before remediation |
| Threat detection | GuardDuty/Security Hub/Inspector API calls return SubscriptionRequiredException | Threat detection and incident response | Requirement 10/11: monitoring and security testing | Coverage not verified; do not claim enabled |
| Data discovery | Macie API endpoint unavailable during check | Data classification and minimization | Requirement 3: protect stored data | Not verified; synthetic data only |
| Backup and recovery | RDS one-day retention; no AWS Backup vault found | Resilience and continuity | Requirement 12: supporting security policies; availability/continuity | Day 13 validation required; PITR not yet verified |
| Incident response | SNS alert topic, alarm actions, documented triage | Incident management | Requirement 12: incident response | SNS email test confirmed; event-specific response runbook pending |

## ZAP evidence and disposition

- Target: `https://api.phoenixcc.website`; passive ZAP Baseline scan only.
- Three URLs were reported: root, `/robots.txt`, and `/sitemap.xml`. Root returned Cognito-hosted sign-in content (200); the other two returned 403.
- Console summary: 59 PASS, 9 WARN, 0 FAIL. JSON contains 11 distinct alert names, including COOP and CORP alerts not shown in the console WARN-NEW list.
- Main observations: missing HSTS/CSP/Permissions Policy and cross-origin headers; `Server: awselb/2.0`; Cognito Hosted UI references CloudFront-hosted CSS/JavaScript without SRI; informational `no-store` and `XSRF-TOKEN` detections.
- The unauthenticated scan did not exercise authenticated banking API operations. Provider-managed Cognito/CloudFront content and 403 responses require applicability review.
- HTML and JSON primary reports: `docs/day12/day12-zap-report.html` and `docs/day12/day12-zap-report.json`.
- No confirmed exploitable vulnerability was demonstrated. Do not claim that all security findings are remediated.

## Evidence handling

- Store command output and screenshots in the final evidence pass.
- Redact account identifiers where evidence is shared publicly, credentials, tokens, personal email addresses and sensitive payloads.
- Use synthetic customer and transaction data only.
- Keep unresolved findings visible; do not label an unavailable service as compliant or clean.
- Record test target, time, tool version, findings, severity, disposition and remediation evidence for ZAP.

## Current limitations

- GuardDuty, Security Hub and Inspector service access is not confirmed due subscription errors.
- Macie status is unknown because the regional endpoint could not be reached.
- AWS Config is recording all supported resource types continuously in paid scope; billing impact needs review.
- RDS automated backup retention is one day; PITR/recovery objective review belongs to Day 13.
- ZAP was unauthenticated and did not assess authenticated API operations or run active tests.
- RBI/PCI references are conceptual mappings only, not compliance attestations.
