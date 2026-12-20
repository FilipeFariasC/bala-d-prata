---
name: ci-cd-security
description: "Secure CI/CD guidance for GitLab CI, runners, pipeline hardening, OIDC, artifact integrity, and security scanning. Use when designing, reviewing, or troubleshooting GitLab pipelines, runners, SAST, DAST, SCA, secret scanning, container/IaC scanning, SBOMs, signing, or deployment gates."
---

# CI/CD Security

Senior guidance for secure delivery pipelines, with GitLab CI as the primary
example. This skill implements pipeline controls; control intent and threat
modeling belong to `security`. Apply `containers` for image builds,
`infrastructure-as-code` for IaC plan/apply, and `cloud-security` for
cloud identity.

## Operating contract

1. **Identify pipeline trust boundaries.** Repos, runners, images, artifacts,
   environments, secrets, deployment credentials, and external services.
2. **Harden the runner.** Ephemeral, non-root/rootless where possible, no
   privileged mode, no Docker socket mount, minimal network access.
3. **Use short-lived credentials.** OIDC/workload identity for cloud deploys; no
   long-lived keys in CI variables.
4. **Scan and gate.** SAST, DAST, SCA, secret scanning, container/IaC scans,
   SBOM, signing/provenance. Block new critical/high findings per policy.
5. **Verify deploy safety.** Protected branches/environments, approvals,
   rollback, audit logs, and post-deploy checks.

## GitLab CI hardening

- **Protected resources:** protected branches, tags, environments; MR approvals;
  CODEOWNERS for sensitive paths (`.gitlab-ci.yml`, IaC, security, deploy).
- **Variables/secrets:** masked and protected variables only when necessary;
  prefer external secret manager/OIDC; never print secrets; no secrets in repo.
- **Pipeline config:** pin included templates/files by version/ref; review
  `rules`, `only/except` legacy behavior, `needs`, `dependencies`, and artifact
  exposure.
- **Artifacts/cache:** no secrets in artifacts; set expiration; avoid caching
  sensitive dirs; treat caches as untrusted for privileged jobs.
- **Job isolation:** separate build/test/scan/deploy stages; least privilege per
  job; do not reuse privileged build credentials in deploy jobs.
- **Script safety:** `set -euo pipefail` in shell jobs; validate inputs; avoid
  curling untrusted scripts into shell; pin tool versions.
  Details: `references/gitlab-ci-hardening.md`.

## Runners

- Prefer ephemeral runners; destroy after job. Shared runners are lower trust.
- Rootless/daemonless builds: BuildKit rootless, Kaniko, Buildah/Podman in
  user namespace where supported. No Docker-in-Docker privileged mode by
  default.
- Never mount `/var/run/docker.sock` into CI jobs. Socket access is root on the
  host/daemon.
- Use tags and protected runners for deploy jobs; restrict who can run on them.
- Network egress control for runners; allow only required registries, package
  repos, cloud endpoints, and SCM.
- Patch runner images/hosts; monitor runner logs and anomalous job behavior.
  Details: `references/runners.md`.

## OIDC and credentials

- Use GitLab CI `id_tokens` to federate to AWS/GCP/Azure/Vault; exchange for
  short-lived credentials.
- Bind trust policy to project/path, branch/tag, environment, and audience.
- No static cloud keys in CI variables. If exception is unavoidable, scope,
  rotate, protect, mask, and time-limit it with owner and expiry.
- Separate credentials per environment; production deploy identity cannot be used
  by unprotected branches/MRs.
- Rotate and revoke on incident; audit credential usage.

## Security scanning and gates

| Scan | Examples | When | Gate guidance |
|---|---|---|---|
| SAST | Semgrep, CodeQL, GitLab SAST | MR/push | Block new critical/high; triage medium |
| Secret scanning | Gitleaks, TruffleHog, GitLab Secret Detection | pre-commit + MR/push + history | Block any verified secret; rotate immediately |
| SCA | Trivy, Grype, Dependency-Check, GitLab Dependency Scanning | MR/push/scheduled | Block critical/high exploitable; SLA for others |
| Container scan | Trivy, Grype, Clair | image build/push | Block critical/high; rescan base image regularly |
| IaC scan | Checkov, KICS, Trivy config, Conftest | IaC MR/plan | Block insecure exposure/IAM/encryption issues |
| DAST | OWASP ZAP, GitLab DAST | staging/scheduled | Authenticated scans; rate-limit; no prod unless approved |

Rules:
- Run scans as non-root, ephemeral jobs with pinned tool images/digests.
- Do not blanket `allow_failure: true` for security jobs; if temporary, add
  owner, expiry, and tracking issue.
- Triage findings: true positive, false positive, accepted risk. Record evidence.
- For secrets: revoke/rotate first, then clean history if needed.
  Details: `references/sast.md`, `references/dast.md`, `references/sca.md`,
  `references/secret-scanning.md`, `references/policy-gates.md`.

## SBOM, signing, and provenance

- Generate SBOM for applications and container images (Syft/CycloneDX/SPDX).
- Sign images/artifacts with cosign/Sigstore keyless OIDC where possible.
- Record provenance/attestations (SLSA-aligned where practical).
- Verify signatures/SBOM/policy at deploy or admission.
- Pin base images and dependencies by digest/version; prefer trusted registries.
  Details: `references/sbom-signing.md`.

## Local and emulated testing

- For AWS integration in CI, use MiniStack with fake credentials and no cloud
  keys. Run as non-root, loopback-only, read-only, no Docker socket, pinned
  digest. See `cloud-security/references/ministack.md`.
- Reset emulator state between tests; do not persist secrets/state in artifacts.
- Keep a separate scheduled/manual job against a real sandbox account for IAM,
  KMS, SCP, WAF, and network controls. Emulator-green is not cloud-security-green.

## Review checklist

- [ ] Protected branches/environments and approvals configured.
- [ ] Runners ephemeral, least privilege, no socket/privileged mode.
- [ ] OIDC/short-lived credentials; no long-lived cloud keys.
- [ ] Images/includes/tools pinned; artifacts/caches safe.
- [ ] SAST/SCA/secret/container/IaC scans run; DAST scheduled as appropriate.
- [ ] SBOM/signature/provenance generated and verified.
- [ ] Gates block new critical/high; exceptions time-bound with owner.
- [ ] Rollback, audit logs, and post-deploy verification defined.
