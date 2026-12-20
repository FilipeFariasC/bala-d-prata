# Supply Chain and Build Security

Control intent lives here; pipeline implementation (runners, scanning
configuration, gate wiring) belongs to `ci-cd-security`.

## Goals

Ensure code, dependencies, images, IaC modules, and CI actions are
authentic, traceable, and scanned before deployment.

## Controls

- **Pin dependencies:** versions in lockfiles; image digests; module
  versions; CI action SHAs/tags per policy. Avoid `latest`.
- **Trusted sources:** official registries, verified publishers, internal
  mirrors where appropriate; restrict egress in sensitive builds.
- **SBOM:** generate SBOM for apps/images (Syft, CycloneDX/SPDX); store as
  artifact/attestation.
- **Signing:** sign container images/artifacts (cosign/Sigstore keyless);
  sign commits/tags where policy requires.
- **Provenance:** record build origin, commit, builder, and inputs;
  SLSA-aligned controls where practical.
- **Verification:** verify signature/SBOM/provenance at deploy or admission;
  an unsigned artifact fails closed.
- **Patch:** SLA for critical/high vulnerabilities; rebuild images
  regularly; sub-dependency updates reviewed.

## Intake review

Before adding or upgrading a dependency:

- Maintainer reputation, activity, release cadence.
- License compatibility.
- Known vulnerabilities and patch responsiveness.
- Transitive dependency size and risk.
- Runtime necessity; remove unused dependencies.
- Lockfile diff reviewed by a human.

## Build integrity

- Separate build, scan, sign, and deploy stages; deploy jobs consume
  signed/approved artifacts, not branch source.
- Ephemeral runners, short-lived credentials, no shared caches across trust
  boundaries.
- Tool images pinned by digest; build definitions reviewed like code.
- Reproducibility where practical; nondeterminism documented.

## Verification evidence

Keep with each release: SBOM, signatures, provenance records, scan results
with dispositions. Evidence is collected as part of delivery, not assembled
after the fact.
