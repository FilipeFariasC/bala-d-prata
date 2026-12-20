# Security Review Checklist

Use per change; escalate to a full audit for new services, auth changes, or
incidents. The short checklist in SKILL.md is the minimum; this is the
complete form.

## Design

- [ ] Threat model current; trust boundaries, assets, abuse cases recorded.
- [ ] Failure modes fail closed; no unsafe fallbacks.
- [ ] Least privilege and least exposure designed in (network, identity,
      data path).
- [ ] Security-relevant decisions and residual risk documented with owners.

## Application

- [ ] Input validated at boundary; types/sizes/formats allowlisted.
- [ ] Injection controls: parameterized queries/commands; no string-built
      execution.
- [ ] Output encoding per context; CSP present; no raw HTML of untrusted
      data.
- [ ] CSRF protection on state-changing cookie-authenticated requests.
- [ ] SSRF egress allowlists; metadata/link-local blocked.
- [ ] CORS explicit; security headers and cookie flags verified.
- [ ] Safe error handling; no internals to clients.

## Cryptography and secrets

- [ ] Standard primitives only; no deprecated algorithms without migration.
- [ ] Key lifecycle documented (generation, storage, rotation, revocation).
- [ ] No hardcoded secrets; vault/manager usage; rotation testable.
- [ ] Environment separation for secrets enforced.

## Supply chain and pipeline

- [ ] Dependencies pinned; lockfile committed; intake review applied.
- [ ] SBOM/signing/provenance produced and verified.
- [ ] Scans enabled with owners; findings triaged; no silent failures.
- [ ] CI credentials short-lived; environments protected.

## Runtime and audit

- [ ] Least privilege at runtime (non-root, caps, network policy, egress).
- [ ] Detection alerts have owners and runbooks.
- [ ] Audit events cover the inventory; tamper-evidence verified.
- [ ] No secrets/PII in logs (coordinate with `privacy`).

## Triage and evidence

- [ ] Findings classified with exploitability reasoning.
- [ ] SLAs met or exceptions recorded with owner/expiry.
- [ ] Positive and negative security tests pass.
- [ ] Evidence (commands, results, scans) attached to the change.
