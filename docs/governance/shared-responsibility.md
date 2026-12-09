\# FinSecure Cloud — Cloud Shared Responsibility Notes



\## Purpose

Explain the division of security responsibilities between the cloud provider and the project operator.



\## AWS shared responsibility



\### AWS responsibilities — Security of the cloud

\- Physical security of data centres.

\- Security of underlying hardware and networking infrastructure.

\- Operation and maintenance of the managed cloud infrastructure.

\- Security of the virtualization layer and foundational services.



\### Project operator responsibilities — Security in the cloud

\- IAM users, roles, policies, and access permissions.

\- MFA configuration and credential protection.

\- Network configuration, security groups, and network access rules.

\- Application code, dependencies, and container images.

\- Data classification, encryption configuration, and access control.

\- Secrets management and prevention of credential leaks.

\- Logging, monitoring, backups, and recovery configuration.

\- Secure configuration of cloud services.



\## Responsibility varies by service



\- For virtual machines, the operator manages the guest operating system, installed software, and application.

\- For managed databases, AWS manages the underlying managed service infrastructure; the operator remains responsible for data, access, configuration, and application usage.

\- For serverless services, AWS manages more of the underlying infrastructure, while the operator remains responsible for code, permissions, input validation, and data protection.



\## Project security rules



1\. Use least-privilege access.

2\. Never commit access keys or secrets.

3\. Prefer short-lived identities and environment-specific roles.

4\. Enable appropriate logging and monitoring.

5\. Encrypt data where required.

6\. Validate configurations before deployment.

7\. Destroy chargeable lab resources after validation.



\## Other clouds

Azure and Google Cloud are included only for controlled learning exercises. Their responsibility models must be reviewed separately when those exercises are performed.



\## Important note

Using a managed cloud service does not remove the project operator's responsibility for identity, data, application security, and configuration.

