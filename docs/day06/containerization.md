\# Day 6 – Containerization and Image Security



\## Objective



Containerize the FinSecure banking API using a secure multi-stage Docker build, run it with Docker Compose, and assess the resulting image with Trivy.



\## Implementation



\### Dockerfile



\- Uses `python:3.14-slim` as the base image.

\- Uses a separate builder stage to build dependency wheels.

\- Installs runtime dependencies in a separate runtime stage.

\- Applies available Debian package upgrades during the build.

\- Runs the API as an unprivileged user (`10001:10001`).

\- Includes a Docker health check against `/health`.

\- Copies only the application code into the runtime image.



\### Docker Compose



The Compose configuration:



\- Builds and runs `finsecure-api:1.0.0`.

\- Publishes API port 8000.

\- Uses a read-only root filesystem.

\- Provides a restricted `/tmp` tmpfs.

\- Drops Linux capabilities.

\- Enables `no-new-privileges`.

\- Limits memory to 512 MB and CPU to one core.

\- Uses an automatic restart policy.



\### Runtime validation



| Check | Result |

|---|---|

| `/health` | HTTP 200 |

| `/health/ready` | HTTP 200 |

| Container health | healthy |

| Container user | 10001:10001 |

| Image tag | finsecure-api:1.0.0 |

| Image ID | sha256:6efe218a425068f650462f31bcd5f59e8d017683756eaeb138e29d08d41fd56f |

| Image size | 260,260,318 bytes |



\## Security scanning



Trivy version: 0.77.0



| Scan | Findings |

|---|---|

| OS packages | 47 HIGH, 0 CRITICAL |

| Python libraries | 1 HIGH, 0 CRITICAL |

| Dockerfile configuration | 0 misconfigurations |



The OS findings include vulnerabilities associated with util-linux, libacl, ncurses, SQLite, systemd and Perl packages.



The Python scan reports CVE-2025-47273 against setuptools 70.3.0. However, direct inspection of the image reports setuptools 84.2.1, and its installed metadata directory is `setuptools-84.2.1.dist-info`. This discrepancy remains unresolved and must not be treated as a confirmed clean result.



\## Risk assessment



\- The container runs as a non-root user with restricted runtime privileges.

\- Dockerfile configuration scanning found no HIGH or CRITICAL misconfigurations.

\- The OS package vulnerabilities remain open and require reassessment against updated base-image packages.

\- The setuptools result requires further investigation because the scanner's reported version differs from the installed version.

\- The image must not be represented as vulnerability-free or production-approved.



\## Limitations and outstanding work



\- ECR publication and image signing are pending.

\- Versioned image publication is pending.

\- The OS vulnerability findings need follow-up.

\- Final project evidence and screenshots will be collected at the end of the project.



\## Conclusion



The Day 6 Docker build and local runtime validation are successful. Security scanning has been performed, but outstanding vulnerability findings and ECR publication/signing prevent Day 6 from being marked fully complete.

