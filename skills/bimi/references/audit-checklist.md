# BIMI audit checklist

Use this for a design review, pre-launch audit, certificate/hosting review, or
production troubleshooting. Mark each item pass, fail, or not applicable, with
evidence. Do not report “BIMI works” without a provider test.

## Scope and ownership

- [ ] Organizational domain and all From domains listed.
- [ ] Subdomains and delegated senders inventoried.
- [ ] Target mailbox providers and tenants listed.
- [ ] Evidence type (none/VMC/CMC), issuer, and expiry recorded.
- [ ] Owners named for DNS, hosting/CDN, certificate, brand/legal, provider tests.
- [ ] Change window, rollback owner, and review date recorded.

## Authentication gate

- [ ] Organizational DMARC is enforced (`p=quarantine` or `p=reject` with
  effective `pct=100`).
- [ ] Every From domain is enforced or inherits enforcement.
- [ ] No relevant subdomain is at `p=none`; `sp=` is not `none`.
- [ ] SPF and/or DKIM align with the From domain; both preferred.
- [ ] SPF has no `+all`; delegated senders are legitimate.
- [ ] DKIM keys are valid, rotated, and not shared improperly.
- [ ] `Authentication-Results` confirms DMARC pass and alignment for test mail.
- [ ] Reputation/sending history is adequate for target providers.

## SVG and brand

- [ ] Approved vector master and brand sign-off recorded.
- [ ] Square 1:1 composition, solid background, safe padding.
- [ ] Legible at small sizes and in light/dark contexts.
- [ ] Exactly one non-empty `<title>`; optional `<desc>`.
- [ ] `version="1.2"`, `baseProfile="tiny-ps"`, SVG namespace.
- [ ] Absolute `width`/`height`; Gmail minimum 96 px.
- [ ] `viewBox` correct; no root `x`/`y`.
- [ ] No scripts, animation, images, filters, masks, clip paths, patterns.
- [ ] No external references, `@import`, DTD, entities, or stylesheet PI.
- [ ] Local `#id` references resolve; no dangling references.
- [ ] Uncompressed size at or below 32 KiB.
- [ ] Offline validator, official RNC schema, and provider validator pass.
- [ ] SHA-256 of the approved file recorded.

## DNS

- [ ] `default._bimi.<domain>` TXT exists where expected.
- [ ] Record starts with `v=BIMI1;`; syntax is exact.
- [ ] `l=` is a direct HTTPS SVG URL (or intentionally empty).
- [ ] `a=` is a direct HTTPS PEM URL (or intentionally empty).
- [ ] Selector records and `BIMI-Selector` usage are intentional.
- [ ] Subdomain strategy is explicit: inherit, override, or decline.
- [ ] `lps`/`avp` only where provider support is documented.
- [ ] TTL lowered before change and restored after.
- [ ] External resolver sees the intended answer.
- [ ] Old record retained for rollback.

## Evidence and certificate

- [ ] VMC/CMC type and issuer accepted by each target provider.
- [ ] Mark rights/trademark or prior-use evidence documented.
- [ ] SAN covers the assertion domain or selector + `_bimi` + domain.
- [ ] BIMI EKU `id-kp-BrandIndicatorforMessageIdentification` present.
- [ ] Logotype extension contains the approved SVG.
- [ ] Certificate validity period and renewal owner recorded.
- [ ] Chain ordered leaf → intermediates → optional root; no duplicates.
- [ ] CT SCTs present and recognized; CRL/revocation checked.
- [ ] PEM contains no private key or unrelated material.
- [ ] `a=` fetch returns the exact PEM body.
- [ ] `l=` SVG and embedded logotype match.
- [ ] Renewal/overlap/rollback plan exists.

## Hosting and cloud

- [ ] Public HTTPS, TLS 1.2+, trusted chain.
- [ ] Direct `200` response; no redirect chain.
- [ ] No auth, cookies, signed URL, geo/IP allowlist, or bot challenge.
- [ ] SVG `image/svg+xml`; PEM certificate/octet-stream body verified.
- [ ] No CDN transform/minify that changes the validated SVG.
- [ ] Versioned immutable paths; long cache; old version retained.
- [ ] Origin private; only intended prefix exposed.
- [ ] No directory listing, source maps, or unrelated files.
- [ ] WAF/Bot exceptions scoped to `/bimi/*`, not the whole zone.
- [ ] CI identity least privilege; no long-lived secrets.
- [ ] External fetch and hash verification from outside the network.
- [ ] Rollback assets and DNS values recorded.
- [ ] Monitoring for TLS/cert expiry, status, hash, DNS drift, WAF blocks.

## Provider verification

- [ ] Authenticated test mail sent to each target provider.
- [ ] `Authentication-Results` shows DMARC/BIMI result.
- [ ] Indicator actually observed at the provider.
- [ ] Provider, tenant, date, and sender recorded.
- [ ] Negative test confirms an unauthenticated/spoofed message does not show it.
- [ ] Results not generalized to untested providers or tenants.

## Documentation and risk

- [ ] Design/decision record written.
- [ ] Runbook covers DNS, asset, certificate, WAF, and rollback steps.
- [ ] Change record links assets, hashes, DNS values, and provider tests.
- [ ] Residual risks listed with owner and review date.
- [ ] Provider requirement review scheduled (the drafts and provider rules change).

## Review output

```markdown
## Summary
Scope and overall readiness.

## Findings
### [Critical|High|Medium|Low] Title
- Evidence:
- Impact:
- Recommendation:
- Verification:

## Assumptions and open questions

## Validation performed
Commands, DNS answers, hashes, certificate checks, provider tests.

## Residual risk
Accepted risk, owner, review date.
```
