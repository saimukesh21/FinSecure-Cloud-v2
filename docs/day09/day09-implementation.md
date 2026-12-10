\# Day 9 – Edge Protection and Secure Access



\## Objective



Secure the FinSecure API at the edge using an Application Load Balancer (ALB), HTTPS/TLS, Route 53, AWS WAF, Amazon Cognito authentication, Kubernetes NetworkPolicy, and private administrative access through AWS Systems Manager (SSM).



AWS region: `ap-south-2` (Hyderabad)

EKS cluster: `finsecure-cloud-dev`

API hostname: `api.phoenixcc.website`



\## 1. Application Load Balancer and Kubernetes Ingress



Deployed an internet-facing Application Load Balancer through AWS Load Balancer Controller.



\- ALB: `finsecure-day9-alb`

\- DNS name: `finsecure-day9-alb-1887818221.ap-south-2.elb.amazonaws.com`

\- Target type: IP

\- Kubernetes namespace: `finsecure-dev`

\- Ingress: `finsecure-api`

\- Backend Service: `finsecure-api`

\- Backend target: API pod on TCP port `8000`

\- Health-check path: `/health/ready`



The ALB target group reported the API pod target `10.20.11.78:8000` as `healthy`.



HTTP listener port 80 redirects requests to HTTPS port 443 using HTTP 301. The HTTPS listener uses the configured Cognito authentication action followed by the forward action to the API target group. Requests without an authenticated session are redirected to Cognito.



\## 2. ACM TLS Certificate



Created and validated a public ACM certificate in `ap-south-2` for:



`api.phoenixcc.website`



\- Certificate status: `ISSUED`

\- DNS validation: successful

\- HTTPS listener: port 443

\- TLS security policy: `ELBSecurityPolicy-TLS13-1-2-2021-06`



The existing DNS validation CNAME was reused. The existing certificate and infrastructure in `ap-south-1` were left intact.



\## 3. Route 53 DNS



Updated only the existing A-alias record for:



`api.phoenixcc.website`



The alias now targets the Hyderabad ALB:



`finsecure-day9-alb-1887818221.ap-south-2.elb.amazonaws.com`



\- Hosted zone: `Z0105193YB3V3TUGG3QY`

\- ALB canonical hosted-zone ID: `Z0173938T07WNTVAEPZN`

\- Route 53 change ID: `C08710951AOJ931SXLGW0`

\- Final change status: `INSYNC`



No other DNS records were changed. The previous Mumbai ALB was not deleted.



\## 4. AWS WAF



Created a regional Web ACL named `FinSecure-Day9-WebACL` in `ap-south-2` and associated it with the Hyderabad ALB.



Configured protections:



1\. AWS Managed Rules – `AWSManagedRulesCommonRuleSet`

2\. Rate-based rule – `RateLimit1000Per5Minutes`

&#x20;  - Request limit: 1,000

&#x20;  - Evaluation window: 300 seconds

&#x20;  - Aggregation: source IP

&#x20;  - Action: Block



The Web ACL uses a default Allow action with the managed and rate-based rules applied. Visibility metrics and sampled requests are enabled.



\### WAF validation



Sent a test request containing an encoded script payload:



`curl.exe -sS -D - -o NUL "https://api.phoenixcc.website/?test=%3Cscript%3Ealert(1)%3C%2Fscript%3E"`



Observed result: \*\*HTTP 403 Forbidden\*\*.



The test confirms that the request was blocked at the public edge. The WAF association with the ALB was independently verified.



\## 5. Amazon Cognito Authentication



Created a Cognito User Pool in `ap-south-2` for API authentication.



\- User Pool: `finsecure-cloud-dev-users`

\- User Pool ID: `ap-south-2\_CX07U9FAG`

\- App client: `finsecure-cloud-dev-alb`

\- OAuth flow: Authorization Code

\- OAuth scope: `openid`

\- MFA: Required

\- MFA method: Software token (TOTP)

\- Email auto-verification: enabled

\- Password minimum length: 12 characters, with uppercase, lowercase, number, and symbol requirements



The ALB Cognito authentication action uses the User Pool, app client, and Cognito domain. The callback URL is:



`https://api.phoenixcc.website/oauth2/idpresponse`



\### Authentication validation



An unauthenticated HTTPS request to the API returned \*\*HTTP 302 Moved Temporarily\*\* and redirected to the Cognito managed login authorization endpoint.



The HTTPS listener rule was verified to contain both `authenticate-cognito` and `forward` actions, in that order.



No client secret, access token, authorization code, or user credentials are stored in this document.



\## 6. Kubernetes NetworkPolicy



Applied `platform/kubernetes/network-policy.yaml`.



Policy: `finsecure-api-ingress`

Namespace: `finsecure-dev`

Selected workload: `app.kubernetes.io/instance=finsecure-api`

Allowed TCP port: `8000`



Ingress is permitted from the API namespace and the configured ALB public subnet CIDR ranges. Other ingress traffic to the selected API pods is restricted by the policy.



\### Network-policy validation



| Test | Observed result | Outcome |

|---|---|---|

| Same-namespace `netpol-allowed` pod to API readiness endpoint | HTTP 200; `status: ready` | Pass |

| `netpol-blocked` pod in `finsecure-policy-test` to API Service | Request timed out | Pass |



The test pods remained running after validation.



\## 7. Private Administrative Access through SSM



Verified the EKS worker instance is registered with AWS Systems Manager.



\- Instance: `i-0d5c6f9008311acee`

\- Platform: Amazon Linux

\- SSM Agent: `3.3.5828.0`

\- Ping status: `Online`



This confirms SSM management connectivity for the worker instance. No inbound SSH rule was added as part of this work.



\## 8. Final Validation Summary



| Requirement | Verification | Result |

|---|---|---|

| ALB/Ingress | ALB active; target healthy | Pass |

| ACM TLS | Certificate issued and attached to HTTPS listener | Pass |

| HTTP to HTTPS | HTTP listener returns redirect configuration | Pass |

| Cognito authentication | Unauthenticated request redirects to Cognito | Pass |

| WAF | Test payload request returned HTTP 403 | Pass |

| NetworkPolicy allow path | Same-namespace request returned HTTP 200 | Pass |

| NetworkPolicy deny path | Cross-namespace request timed out | Pass |

| Route 53 | Alias points to
