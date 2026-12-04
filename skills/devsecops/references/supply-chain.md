# Supply Chain Security

## Goals

Ensure code, dependencies, images, IaC modules, and CI actions are authentic,
traceable, and scanned before deployment.

## Controls

- **Pin dependencies:** versions in lockfiles; image digests; module versions;
  CI action SHAs/tags per policy. Avoid `latest`.
- **Trusted sources:** official registries, verified publishers, internal mirrors
  where appropriate. Restrict egress in sensitive builds.
- **SBOM:** generate SBOM for apps/images (Syft, CycloneDX/SPDX). Store as
  artifact/attestation.
- **Signing:** sign container images/artifacts (cosign/Sigstore keyless). Sign
  commits/tags where policy requires.
- **Provenance:** record build origin, commit, builder, inputs; SLSA-aligned
  controls where practical.
- **Scanning:** SCA for dependencies, container scan for OS/packages, secret scan
  for repo/images, IaC scan for modules/config.
- **Verification:** verify signature/SBOM/provenance at deploy/admission.
- **Patch:** SLA for critical/high vulnerabilities; rebuild images regularly.

## CI/CD rules

- Separate build, scan, sign, and deploy stages.
- Deploy jobs consume signed/approved artifacts, not branch source.
- Use ephemeral runners and short-lived credentials.
- Pin tool images by digest.

## Dependency intake checklist

- Maintainer reputation and maintenance activity.
- License compatibility.
- Known vulnerabilities and patch cadence.
- Transitive dependency size/risk.
- Runtime necessity; remove unused deps.
- Lockfile update reviewed.
