# SBOM, Signing, and Provenance

## SBOM

- Generate SBOM at build time for app and container image.
- Formats: CycloneDX or SPDX.
- Tools: Syft, Trivy sbom, BuildKit SBOM outputs.
- Store SBOM as CI artifact/attestation; retain per release.

## Signing

- Sign container images and release artifacts.
- Prefer cosign/Sigstore keyless signing with GitLab OIDC.
- Verify signature before deploy/admission.

```sh
# examples
syft registry.example/app@sha256:... -o cyclonedx-json > sbom.json
cosign sign registry.example/app@sha256:...
cosign verify --certificate-identity-regexp '...' --certificate-oidc-issuer 'https://gitlab.com' registry.example/app@sha256:...
```

## Provenance

- Capture commit, builder, pipeline, dependencies, and artifact digest.
- SLSA-aligned provenance/attestations where practical.
- Deploy only artifacts built by trusted CI from protected refs.

## Policy

- Block unsigned/unverified artifacts in protected environments.
- Keep signing identity bound to project and protected branch/environment.
- Rotate keys if key-based signing is used; prefer keyless.
