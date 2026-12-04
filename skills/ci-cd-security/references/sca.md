# SCA (Software Composition Analysis)

## Purpose

Find known vulnerabilities and license risks in dependencies and container OS packages.

## Tools (examples)

- **Trivy:** filesystem, image, repo, SBOM scanning.
- **Grype:** image/filesystem vuln scanning; pairs with Syft SBOM.
- **OWASP Dependency-Check:** Java/.NET ecosystems; CVE mapping.
- **GitLab Dependency Scanning:** integrated template.

## GitLab CI example

```yaml
include:
  - template: Security/Dependency-Scanning.gitlab-ci.yml

trivy_fs:
  image: aquasec/trivy@sha256:<digest>
  stage: scan
  script:
    - trivy fs --scanners vuln,secret --severity HIGH,CRITICAL --exit-code 1 .
```

## Policy

- Scan lockfiles and built images; include transitive deps.
- Block new critical/high exploitable vulnerabilities.
- Define SLA: critical days, high days, medium backlog.
- Exception requires owner, expiry, compensating control, ticket.
- Rescan scheduled; new CVEs can appear without code changes.
- Generate SBOM alongside scan for traceability.
