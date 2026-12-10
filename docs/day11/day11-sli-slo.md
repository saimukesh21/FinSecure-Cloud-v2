# Day 11 — Service Level Indicators and Objectives

**Service:** finsecure-banking-api  
**Environment:** dev  
**AWS Region:** ap-south-2  
**Measurement window examined:** 2026-12-10 15:40–16:00 UTC (21:10–21:30 IST)  
**Status:** Telemetry verified; customer-traffic SLO evaluation remains pending.

## Formal internship targets

| Indicator | Objective | Measurement status |
|---|---:|---|
| Availability | >= 99.5% during the demo window | Not yet established from representative customer/API traffic |
| API latency | p95 < 500 ms under agreed synthetic load | Not yet established from representative customer/API traffic |
| Recovery point objective | <= 15 minutes | Day 13 recovery exercise |
| Recovery time objective | <= 60 minutes | Day 13 recovery exercise |

The availability and latency objectives above are the internship acceptance targets. The RPO/RTO targets are to be measured during the Day 13 disaster-recovery exercise.

## Operational guardrails (project monitoring thresholds)

These are proposed operational thresholds, not additional formal SLOs from the internship brief.

| Signal | Guardrail |
|---|---:|
| Transaction queue visible messages | <= 10 |
| Oldest transaction message age | < 300 seconds |
| Dead-letter queue visible messages | 0 |
| Worker CPU utilization | < 80% |
| HTTP server error rate | < 1% (requires representative application request telemetry) |

## Observations captured on 2026-12-10

- Application request logs are arriving in CloudWatch Logs group `/aws/eks/finsecure-cloud-dev/application`.
- Logs Insights matched 340 `http_request` records over four 5-minute bins (85 per bin).
- Parsed status distribution was 340 HTTP 200 records. These records are predominantly `/health` and `/health/ready` probes; this is not a customer-traffic availability result.
- Parsed p95 duration by 5-minute bin was 0.85 ms, 0.78 ms, 0.77 ms, and 0.83 ms; maximum duration per bin was 0.99 ms, 0.98 ms, 0.94 ms, and 0.87 ms. These health-check measurements must not be represented as the API's customer-traffic p95.
- Distributed traces were observed in `/aws/eks/finsecure-cloud-dev/traces`, including health/readiness spans with trace and span IDs.
- Transaction queue depth was 0 at the prior inspection; the transaction queue alarm was `OK`.
- The DLQ contained one visible message at inspection; the DLQ alarm correctly entered `ALARM`. Preserve and investigate that message through the approved DLQ handling procedure; it was not consumed or deleted during Day 11.
- Worker CPU alarm was `OK` at the final alarm inspection.
- The Kubernetes audit metric alarm entered `ALARM` after six HTTP 403 events. The sampled events identify AWS-managed EKS poller/node-manager identities receiving RBAC denials while reading operator Lease/DaemonSet resources. Treat these as managed-component authorization denials pending AWS-side confirmation, not as a confirmed attack.
- A direct SNS test notification was published and receipt was confirmed by the user. This verifies SNS email delivery; it does not prove that a CloudWatch alarm transition itself generated the test email.

## Measurement rules

1. Calculate availability from application/API request outcomes for the agreed demo population. Exclude Kubernetes liveness/readiness probes and synthetic health checks unless the test specification explicitly includes them.
2. Calculate p95 from request-level API durations under the agreed synthetic workload. Report the workload, endpoint mix, sample count, and measurement window.
3. Report server errors as HTTP 5xx divided by eligible application requests. Do not treat Kubernetes API 403 authorization denials as application HTTP 5xx.
4. Mark an indicator **N/A** when no representative data exists; do not infer a pass from missing telemetry.
5. Report demo-window results separately from a rolling operational window.

## Outstanding validation

- Run an agreed synthetic workload against an authenticated test API route and capture representative request-level latency, availability, and 5xx results.
- Add/verify CloudWatch API latency and application 5xx alarms once those metrics are exported with reliable dimensions. The current ALB metric discovery did not expose TargetResponseTime or target 5xx metrics for the inspected load balancer.
- Import the Grafana dashboard JSON into an available Grafana instance and verify the CloudWatch data source. No Grafana server was deployed as part of this constrained lab.
- Confirm the AWS-managed EKS 403 events with AWS/EKS component ownership and retain them as a documented RBAC finding until resolved.
- Investigate the existing DLQ message without deleting or replaying it until its payload and business impact are understood.
