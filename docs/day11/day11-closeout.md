# Day 11 — Observability and Operations Closeout

**Project:** FinSecure-Cloud-v2  
**Date:** 2026-12-10  
**AWS Region:** ap-south-2

## Implemented and verified

- Python OpenTelemetry auto-instrumentation exports application logs and traces directly to AWS endpoints without deploying an in-cluster collector.
- Application log export was verified after the application logger propagation fix. Logs include request event, HTTP status, duration, trace ID, and span ID.
- Trace records were observed in CloudWatch log group `/aws/eks/finsecure-cloud-dev/traces`.
- Application logs were observed in `/aws/eks/finsecure-cloud-dev/application`.
- CloudWatch dashboard `finsecure-day11-operations` exists and was retrieved successfully. It contains seven widgets covering ALB, EC2 worker, Lambda, and SQS metrics.
- Grafana dashboard definition was generated and validated locally as JSON with seven panels. It is an importable dashboard artifact; a Grafana service was not deployed or import-tested.
- Four CloudWatch metric alarms exist and are enabled:
  - `finsecure-day11-worker-cpu-saturation` — CPU > 80%; SNS action attached; observed `OK`.
  - `finsecure-day11-transaction-queue-depth` — visible messages > 10; SNS action attached; observed `OK`.
  - `finsecure-day11-dlq-not-empty` — visible messages > 0; SNS action attached; observed `ALARM` because one pre-existing message was visible.
  - `finsecure-day11-suspicious-k8s-api-requests` — audit 401/403 metric >= 1; SNS action attached; observed `ALARM` after six HTTP 403 events.
- SNS email subscription was confirmed, and a direct SNS test message was received.
- SLI/SLO measurement rules and observed telemetry are recorded in `docs/day11/day11-sli-slo.md`.

## Security and operations findings

### Kubernetes audit alarm

The sampled 401/403 filter results showed HTTP 403 authorization denials for the AWS-managed EKS identities `eks:az-poller` and `eks:node-manager`. Requests attempted to read coordination Lease resources and a node-monitoring DaemonSet and were denied by Kubernetes RBAC. These records are consistent with managed-component permission denials; they are not sufficient to conclude malicious access. Confirm with AWS/EKS component ownership. Do not weaken RBAC solely to clear the alarm.

### Dead-letter queue

One message was already present in `finsecure-cloud-dev-day8-transactions-dlq`. The alarm correctly reports this condition and now has the Day 11 SNS topic configured. The message was not consumed, deleted, or replayed. Investigate it through the project's controlled DLQ procedure.

## Limitations — do not report as completed tests

- The 340 request-log records and their 0.77–0.85 ms p95 values were predominantly health/readiness probes. They do not demonstrate the formal API p95 < 500 ms target under synthetic customer/API load.
- The 340 HTTP 200 records do not establish the formal 99.5% availability target.
- API latency and HTTP 5xx CloudWatch alarms remain pending reliable application/API metric publication. The inspected ALB metric set did not expose TargetResponseTime or target 5xx metrics.
- The direct SNS publish test verified email delivery, but it was not a controlled CloudWatch alarm state-transition test.
- Grafana dashboard JSON was validated locally; live Grafana import and datasource operation were not verified.

## Day 11 disposition

**Core telemetry, CloudWatch dashboard, alarm configuration, and SNS email delivery are implemented and verified.** Day 11 is technically substantially complete, with the above acceptance-test and observability limitations explicitly carried forward. Do not claim the API latency/availability SLOs passed until representative synthetic-load measurements are captured.
