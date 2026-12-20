---
name: security
description: "Senior cross-layer security controls to resist compromise across application, infrastructure, and CI/CD. Owns threat modeling, zero-trust networking, application hardening (injection/XSS/CSRF/SSRF, CORS, headers), cryptography usage, secrets management, supply-chain intent, runtime defense, and vulnerability triage. Use when designing, reviewing, or hardening security controls; hand authentication/authorization/IAM to identity-auth-architect and PII classification/minimization/consent/retention to privacy."
---

# Security

Senior guidance for security controls that resist compromise. This skill owns
control design and intent; focused skills own their platform mechanics. This
skill complements repository rules; it does not replace them. Apply
`core-design-values`, `engineering-practices`, `project-discipline`,
`quality-assurance`, `local-first`, and `docs`.

The authoritative boundary contract is `config/skill-boundaries.json`.

## Scope and boundaries

- **Owns:** threat modeling, application hardening, cryptographic control
  intent, secrets management, supply-chain intent, runtime defense,
  tamper-evident audit, vulnerability triage.
- **Delegates:** `identity-auth-architect` for authentication, authorization,
  IAM policy, federation, tokens, and sessions; `privacy` for personal-data
  classification, minimization, consent, and retention; `ci-cd-security` for
  pipeline/runner/scanner implementation; `cloud-security` for the cross-cloud
  baseline; `aws`, `gcp`, `cloudflare`, `digitalocean` for provider specifics;
  `network` for topology; `containers` and `kubernetes` for platform
  mechanics; `infrastructure-as-code` for IaC; `zero-trust-access` for
  Teleport; `incident` for operational response.
- **Does not own:** compliance sign-off or legal conclusions.

## Operating contract

1. **Fail closed.** Deny by default; errors deny, not allow. Unsafe fallback
   is a defect.
2. **Least exposure.** Minimal surface, minimal privileges, minimal data path.
   Every listener, credential, and cross-boundary call needs an owner.
3. **Model threats before controls.** Name the adversary, assets, trust
   boundaries, and abuse cases; justify each control against them.
4. **Validate at the boundary.** Untrusted input is typed, sized, and
   schema-checked; output is encoded; internal invariants are asserted.
5. **Use standard cryptography.** Established primitives and protocols only;
   never hand-roll crypto. Key lifecycle is designed, not improvised.
6. **No hardcoded credentials.** Secrets live in managers/vaults; rotation and
   revocation are operational duties, not afterthoughts.
7. **Defense in depth.** Layered controls with independent failure modes;
   one control is not a security posture.
8. **Audit is tamper-evident.** Security-relevant events are logged with
   integrity protection; logs are never a silent side channel for secrets or
   PII.
9. **Triage with severity and ownership.** Every finding has severity,
   exploitability, owner, and remediation path; exceptions expire.
10. **Verify with evidence.** Controls are tested (positive and negative);
    unchecked security is not claimed.

## Threat modeling

- Identify assets, trust boundaries, entry points, data flows, privileged
  identities, and dependencies.
- Use STRIDE per boundary: spoofing, tampering, repudiation, information
  disclosure, denial of service, elevation of privilege.
- Prefer abuse cases over feature walkthroughs; enumerate what an attacker
  would do, not what the system should do.
- Rate risk by likelihood and impact; prioritize exploitability and blast
  radius over control count.
- Record mitigations, residual risk, owner, and review date. Risk acceptance
  is explicit, time-bounded, and approved; never implicit in a merged PR.
- Re-model when architecture, data flows, auth, exposure, or dependencies
  change.

Details: `references/threat-modeling.md`.

## Application hardening

- **Input validation:** allowlist types, ranges, lengths, and formats at the
  edge; canonicalize before matching; reject, don't sanitize, where possible.
- **Injection:** parameterized queries/commands for SQL, NoSQL, LDAP, OS;
  no string-built queries or shell interpolation of untrusted values.
- **XSS:** context-aware output encoding; CSP with nonces; never trust
  markup, URLs, or `postMessage` data.
- **CSRF:** synchronizer token or SameSite-strict cookies plus origin checks
  for state-changing cookie-authenticated requests.
- **SSRF:** allowlist egress, block link-local/metadata addresses, resolve
  and re-validate DNS, no user-controlled redirect following.
- **CORS:** explicit allowlists; never reflect arbitrary origins with
  credentials.
- **Headers:** HSTS, CSP, `X-Content-Type-Options`, `Referrer-Policy`,
  frame policies; secure cookie flags; no secrets in URLs.
- **Deserialization and uploads:** safe parsers, size/type/content limits,
  isolated storage paths, no executable upload handling.
- **Errors:** fail closed, safe messages, no internals to clients.

Details: `references/application-hardening.md`.

## Cryptography

- Use vetted libraries and platform APIs; AES-GCM/ChaCha20-Poly1305 for
  symmetric, X25519/ECDSA/RSA-OAEP per profile, SHA-256+ for hashing, HKDF
  for derivation; Argon2id/bcrypt/scrypt for passwords.
- TLS 1.2+ (prefer 1.3), modern cipher suites, certificate validation on by
  default; pin only with a rotation plan.
- Randomness from CSPRNGs only; nonces never reused; constants-time
  comparison for MACs.
- Key lifecycle: generation, storage (KMS/HSM/keystore), rotation with
  overlap, revocation, destruction; no keys in repos, images, or logs.
- Deprecate and migrate weak primitives deliberately (e.g., SHA-1, 3DES,
  RSA < 2048); document cutover.

Details: `references/cryptography.md`.

## Secrets management

- Never in Git, images, logs, artifacts, URLs, tests, or chat. Pre-commit and
  CI secret scanning; rotate on exposure, and treat leaks as incidents.
- Store in secret managers/vaults; inject at runtime; short-lived scoped
  credentials preferred (OIDC federation, dynamic DB credentials).
- Separate secrets per environment; production secrets never on developer
  machines.
- Document every secret: owner, purpose, rotation, expiry, revocation path.

Details: `references/secrets-management.md`.

## Supply chain and build

- Pin dependencies and build inputs; commit lockfiles; verify checksums and
  provenance; generate SBOMs; sign artifacts/images.
- Trusted registries only; no `latest`; minimal images; no root; no secrets
  in layers.
- CI runs with least privilege (OIDC to cloud, no long-lived keys), isolated
  runners, and protected environments.
- SAST/DAST/SCA/secret/IaC/container scans run with owners and triage; never
  disabled to pass.

Details: `references/supply-chain.md`; implementation: `ci-cd-security`.

## Runtime defense and audit

- Least privilege at runtime: non-root, read-only filesystems, dropped
  capabilities, seccomp/AppArmor, network policies, egress allowlists.
- Detection: auth failures, privilege changes, unusual egress, tamper
  attempts; alerts have owners and runbooks.
- Audit logs are append-only/tamper-evident, retain per policy, contain no
  secrets or PII, and cover admin actions and trust-boundary crossings.
- Health, drain, and isolation paths exist so compromise does not cascade.

Details: `references/runtime-and-audit.md`.

## Vulnerability triage

- Classify by severity and exploitability (CVSS is a signal, not the
  verdict); consider exposure, preconditions, and blast radius.
- Every finding: owner, severity, remediation or accepted-risk with expiry.
- Patch on a defined SLA per severity; verify with a regression test where
  possible; re-scan after fix.
- Exceptions: documented, time-bounded, compensating controls, owner. Silent
  `allow_failure` is forbidden.

Details: `references/vulnerability-triage.md`.

## Incident interface

- Contain: revoke credentials/sessions, isolate workloads, block indicators,
  preserve evidence with integrity.
- Coordinate: operational recovery and postmortems belong to `incident`;
  this skill defines the security actions and evidence requirements.
- Security incidents assess breach-notification obligations with `privacy`
  and legal counsel; preserve logs before rotation wipes them.

## Boundary contract

- Registry: `config/skill-boundaries.json` (validated by
  `scripts/check-skill-boundaries.sh`).
- Authentication/authorization/IAM design → `identity-auth-architect`.
- Personal-data classification/minimization/consent/retention → `privacy`.
- Provider/platform mechanics → focused skills listed in Scope.

## Anti-patterns

- Deny-by-default violated: broad allowlists, wildcard CORS, permissive
  security groups, `0.0.0.0/0` admin.
- Hand-rolled crypto, ECB mode, static IVs/nonces, `Math.random` for keys.
- Hardcoded or long-lived static credentials; secrets in URLs or logs.
- Skipping validation because "it's internal".
- Scan noise ignored; scanners without owners; findings without SLAs.
- Audit logs that can be modified by the actors they record.
- Trusting client-side checks; authorization only in the UI or gateway.
- Emulator/local-only checks claimed as production security proof.

## Review checklist

- [ ] Threat model updated; trust boundaries and abuse cases stated.
- [ ] Inputs validated at boundary; injection/XSS/CSRF/SSRF controls in place.
- [ ] Security headers, cookie flags, and CORS allowlists verified.
- [ ] Crypto uses standard primitives; key lifecycle documented.
- [ ] No hardcoded secrets; rotation/revocation defined and testable.
- [ ] Supply chain: pins, lockfile, SBOM, signing, scans with owners.
- [ ] Runtime least privilege and egress controls; tamper-evident audit.
- [ ] Findings triaged with severity, owner, SLA; no silent exceptions.
- [ ] Auth/privacy concerns routed to `identity-auth-architect`/`privacy`.
- [ ] Tests cover positive and negative security behavior.

## References

- `references/threat-modeling.md` - STRIDE, abuse cases, risk register.
- `references/application-hardening.md` - input, injection, XSS, CSRF, SSRF, headers.
- `references/cryptography.md` - primitives, TLS, key lifecycle.
- `references/secrets-management.md` - storage, rotation, exposure response.
- `references/supply-chain.md` - pinning, SBOM, signing, scan governance.
- `references/runtime-and-audit.md` - least privilege, detection, audit integrity.
- `references/vulnerability-triage.md` - severity, SLAs, exceptions.
- `references/review-checklist.md` - full review and audit checklist.
