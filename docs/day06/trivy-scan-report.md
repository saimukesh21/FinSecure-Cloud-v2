\# Day 6 – Trivy Security Scan Report



\## Scan environment



\- Scanner: Trivy 0.77.0

\- Image: `finsecure-api:1.0.0`

\- Base operating system: Debian 13.8

\- Image ID: `sha256:6efe218a425068f650462f31bcd5f59e8d017683756eaeb138e29d08d41fd56f`



\## Results



| Scan target | HIGH | CRITICAL |

|---|---:|---:|

| Container image – combined scan | 47 OS + 1 library | 0 |

| OS packages | 47 | 0 |

| Python libraries | 1 | 0 |

| Dockerfile configuration | 0 misconfigurations | 0 misconfigurations |



\## OS package findings



The scan identified HIGH-severity findings associated with Debian packages, including:



\- util-linux

\- libacl

\- ncurses

\- SQLite

\- systemd

\- Perl



Examples of reported CVEs include:



\- CVE-2026-76642

\- CVE-2026-78408

\- CVE-2026-78409

\- CVE-2026-78410

\- CVE-2026-54369

\- CVE-2025-69720

\- CVE-2026-119373

\- CVE-2026-119374

\- CVE-2026-119379

\- CVE-2026-16742

\- CVE-2026-9538



These findings remain open. The image build included `apt-get upgrade`, but the resulting Debian 13.8 package versions still appear in the vulnerability database.



\## Python library finding



Trivy reports:



\- Package: setuptools

\- CVE: CVE-2025-47273

\- Severity: HIGH

\- Reported installed version: 70.3.0

\- Fixed version: 78.1.1



Direct runtime verification:



\- `setuptools.\_\_version\_\_` returned `84.2.1`.

\- `pip show setuptools` returned `Version: 84.2.1`.

\- The installed metadata directory was `setuptools-84.2.1.dist-info`.

\- The isolated Trivy library inventory also listed setuptools 84.2.1 with zero vulnerabilities.



\*\*Assessment:\*\* The scanner's vulnerability record conflicts with the installed package metadata. This is an unresolved scanner/SBOM discrepancy. Further investigation is required before closing the finding.



\## Dockerfile configuration scan



Result: 0 misconfigurations.



No HIGH or CRITICAL Dockerfile configuration findings were reported.



\## Report files



\- `trivy-image-scan.txt` – combined image vulnerability and secret scan.

\- `trivy-os-findings.txt` – OS package vulnerability scan.

\- `trivy-library-findings.txt` – Python library vulnerability scan.

\- `trivy-config-scan.txt` – Dockerfile configuration scan.



\## Risk disposition



The image has no CRITICAL findings in the reported scans. However, 47 HIGH OS findings remain unresolved. The setuptools finding is disputed by direct package inspection but has not been formally cleared.



The image is therefore not considered vulnerability-free. Findings must be reviewed and documented before production use.



\## Conclusion



Trivy scanning and report generation are complete. Remediation or documented acceptance of the remaining findings, plus ECR publication and image signing, remain outstanding Day 6 tasks.

