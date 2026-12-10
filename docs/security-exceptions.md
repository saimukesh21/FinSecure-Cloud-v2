# Day 10 security scan exceptions (demo scope)

**Status:** Time-bound educational-demo exceptions; not a production security approval.

The Terraform Checkov job is configured with `--soft-fail` so the pipeline can complete and publish its scan output while findings are reviewed. This does not remediate, suppress, or certify any finding. The complete Checkov output from each run remains the source of truth; new findings must be reviewed rather than silently added to this register.

## Remediated in this change

- GitHub Actions dependencies in the Day 10 workflow are pinned to full commit SHAs.
- The transaction-processing Lambda uses active AWS X-Ray tracing and has the two X-Ray write permissions required by the service.
- Public subnets no longer automatically assign public IPv4 addresses to launched instances.
- PostgreSQL IAM database authentication is enabled; the existing managed master-password flow remains in place.

## Deferred demo limitations

The current infrastructure is an educational environment with a constrained cost and runtime budget. The following classes of Checkov recommendations are intentionally deferred where implementing them would materially increase recurring cost, require disruptive replacement/maintenance, or require a broader architecture change:

- RDS Multi-AZ, Enhanced Monitoring, and Performance Insights.
- Additional S3 replication, access logging, notification, and lifecycle infrastructure where no corresponding recovery/processing workflow is currently implemented.
- EKS control-plane log expansion, secrets-encryption migration, endpoint exposure redesign, and cluster-version changes that require coordinated operational validation.
- Lambda VPC attachment, code-signing enforcement, reserved concurrency, and asynchronous DLQ configuration where they do not match the current SQS event-source retry/DLQ design.
- CloudTrail delivery integrations, extended log retention/encryption, and IAM policy refinements requiring resource-ARN validation.
- Security-group egress restrictions and default-VPC security-group remediation pending dependency/traffic verification.

These are not assertions that the controls are unnecessary. They are documented demo-scope gaps. Before production use, each item must be assessed, implemented where applicable, tested, and independently reviewed. Do not treat a green CI result with Checkov soft-fail as a clean infrastructure security assessment.

## Review rule

For every CI run, inspect the Checkov summary and findings. Fix new or clearly applicable high-risk findings. Update this register only with a specific rationale, owner, and review/expiry date; do not use broad skip-check rules.
