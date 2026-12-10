\# Day 6 – ECR Image Publication and Signing



\## Repository



\- AWS account: `615609072851`

\- AWS Region: `ap-south-1` (Mumbai)

\- ECR repository: `finsecure-banking-api`

\- Repository URI: `615609072851.dkr.ecr.ap-south-1.amazonaws.com/finsecure-banking-api`

\- Tag mutability: IMMUTABLE

\- Scan on push: Enabled

\- Encryption: AES256



\## Published Image



\- Version tag: `1.0.0`

\- Image digest: `sha256:6efe218a425068f650462f31bcd5f59e8d017683756eaeb138e29d08d41fd56f`

\- ECR image size: 65,329,295 bytes

\- Image status: ACTIVE

\- Push date: 2026-12-10



\## Image Signing



\- Signing platform: `Notation-OCI-SHA384-ECDSA`

\- Signing profile: `finsecure\_banking\_api\_notation`

\- Signing profile status: Active

\- Managed ECR signing: Configured

\- Repository filter: `finsecure-banking-api`

\- Image signing verification: COMPLETE



AWS CLI verification command:



```cmd

aws ecr describe-image-signing-status --region ap-south-1 --repository-name finsecure-banking-api --image-id imageTag=1.0.0

```



\## Security Scan Summary



The Day 6 Trivy reports are stored in this directory.



\- OS packages: 47 HIGH findings, 0 CRITICAL.

\- Python libraries: 1 HIGH finding, 0 CRITICAL reported.

\- Dockerfile configuration: 0 HIGH or CRITICAL misconfigurations.

\- No secrets were reported in the initial secret scan.



The Python setuptools finding requires reconciliation: the Trivy report identified version 70.3.0, while direct inspection of the final image showed setuptools 84.2.1. This discrepancy is documented and must not be represented as a confirmed vulnerability in the final installed package without further verification.



The remaining OS findings require review. This development image is not declared production-ready.



\## Day 6 Result



\- Multi-stage Docker build: Completed.

\- Non-root runtime: Completed (UID/GID 10001).

\- Container health check: Healthy.

\- Docker Compose configuration: Created.

\- Trivy vulnerability and configuration scans: Completed.

\- Versioned ECR image: Published.

\- Managed image signing: Verified COMPLETE.

\- Existing ECR repositories and images: Preserved.



\## Regional Note



The application infrastructure is in `ap-south-2` (Hyderabad). The ECR repository and AWS Signer profile are in `ap-south-1` (Mumbai), because the Notation signing platform was available in Mumbai but not listed in Hyderabad during verification.



\## Evidence Deferred



Screenshots and final evidence collection are deferred until the final project evidence pass, as planned.

