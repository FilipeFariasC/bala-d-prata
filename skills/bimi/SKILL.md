---
name: bimi
description: "Designs, reviews, and operates production-grade BIMI (Brand Indicators for Message Identification) deployments: DMARC readiness, SVG Tiny PS logo conversion and validation, BIMI DNS records for organizational domains and subdomains, VMC/CMC evidence documents for Gmail and Apple Mail, public HTTPS asset hosting, and staged rollout with rollback. Use when preparing or troubleshooting BIMI logos, DNS TXT records, certificates, PNG/JPG raster-to-vector logo work, or cloud hosting."
---

# BIMI (Brand Indicators for Message Identification)

Senior guidance for planning, implementing, reviewing, and operating BIMI.
BIMI is an email brand-assertion system built on DMARC, DNS, an SVG logo, and
optional mark evidence. It is not an authentication protocol by itself and it
does not guarantee logo display: each mailbox provider decides whether to show
an indicator using its own policy, reputation, and evidence requirements.

Apply repository rules plus `devsecops`, `network`, `cloud-security`, and
`documentation` where those concerns dominate. This skill does not replace
`dns`, mail authentication, certificate, or cloud-provider runbooks.

## Operating contract

1. **Treat BIMI as opt-in and provider-specific.** Confirm the sending domains,
   receiving providers, and current provider requirements before designing.
2. **Gate on DMARC enforcement.** BIMI requires a strong DMARC policy on both
   the organizational domain and the RFC 5322 From domain, with aligned SPF or
   DKIM. Do not publish BIMI to compensate for weak authentication.
3. **Never claim universal display.** Gmail, Apple Mail, and other providers
   apply different evidence and reputation rules. State what was verified and
   where.
4. **Validate the actual bytes.** Use the offline preflight scripts, then the
   current BIMI Group RNC schema and provider validators. A visually correct
   logo is not necessarily a conformant SVG Tiny PS file.
5. **Fail closed on unsupported SVG.** Refuse scripts, animation, raster images,
   filters, external references, and DTDs rather than deleting artwork silently.
6. **Host immutable, public, direct HTTPS assets.** No authentication, signed
   URLs, geo/IP allowlists, bot challenges, or redirect chains. Avoid CDN
   transforms that change the validated bytes.
7. **Version assets before changing them.** Publish a new URL, validate it,
   then update DNS. Keep the previous URL available for rollback and cache
   drain.
8. **Protect brand rights.** A VMC or CMC is evidence for a specific mark and
   domain set. Trademark, prior-use, legal review, and issuer acceptance are
   prerequisites, not implementation details.
9. **Separate certificate types.** The HTTPS TLS certificate protects asset
   fetches; the VMC/CMC is BIMI evidence. Never upload private keys.
10. **Change DNS and cloud assets with approval and rollback.** Lower TTLs
    first, publish during a controlled window, verify from outside the network,
    and keep the previous state restorable.
11. **Observe the full path.** Monitor DNS records, HTTPS status/MIME/size,
    certificate expiry/revocation, and actual display by provider.
12. **Document scope and residual risk.** Record domains, selectors, evidence,
    hosting ownership, provider coverage, and what remains unverified.

## Standards status

BIMI and SVG Tiny PS are **active IETF Internet-Drafts**, not final RFCs. They
can change. Verify the current revisions and provider documentation before
publishing.

| Topic | Current basis (verify before use) |
|---|---|
| BIMI core | `draft-brand-indicators-for-message-identification` |
| Implementation guidance | `draft-brotman-ietf-bimi-guidance` |
| SVG Tiny PS | `draft-svg-tiny-ps-abrotman` |
| SVG certificate image profile | RFC 6170 Section 5.2 (LF endings, no scripts or external IRIs) |
| VMC/CMC fetch and validation | `draft-fetch-validation-vmc-wchuang` |
| Mark Certificate requirements | BIMI Group Mark Certificate Guidelines |
| Provider behavior | Gmail, Apple, Yahoo, Fastmail, and other provider documentation |

Do not cite RFC 9495 as BIMI; it defines CAA `issuemail`, a different concern.

## Workflow

1. **Inventory.** Sending domains, organizational domains, subdomains, ESPs,
   DMARC/SPF/DKIM state, current BIMI records, logo rights, current certificates,
   hosting, CDN/WAF, and owners.
2. **Classify.** New deployment, logo refresh, subdomain rollout, certificate
   renewal, hosting migration, provider troubleshooting, or audit.
3. **Qualify.** Confirm DMARC enforcement, evidence strategy (self-asserted,
   VMC, CMC), provider acceptance, and legal/trademark readiness.
4. **Prepare the logo.** Start from vector artwork. Convert only supported SVG,
   validate structure and size, inspect rendering at small sizes, and obtain
   business approval.
5. **Prepare evidence.** Obtain the VMC/CMC if required, verify SAN/EKU/chain,
   and host the PEM at a stable HTTPS URL.
6. **Host assets.** Publish immutable versions on public HTTPS; verify status,
   MIME, size, TLS, redirects, and access from outside the network.
7. **Publish DNS.** Add `default._bimi.<domain>` (or selector records) after
   the assets are live. Verify TXT answers and DMARC state.
8. **Roll out.** Start with a controlled domain/selector, confirm provider
   behavior, then expand. Keep rollback assets and records ready.
9. **Operate.** Monitor expiry, revocation, asset availability, DNS drift, and
   provider changes. Re-validate on every logo, certificate, or host change.
10. **Document.** Record the design, evidence, provider coverage, verification
    evidence, rollback, and residual risk.

## Prerequisites

- **DMARC:** `p=quarantine` or `p=reject` with effective `pct=100`, on the
  organizational domain and the From domain. If `sp=` is published, it must not
  be `none`. If a subdomain publishes its own DMARC record, it must also enforce.
- **Alignment:** SPF and/or DKIM must align with the From domain. Prefer both.
  SPF alignment often requires a custom MAIL FROM/Return-Path domain.
- **Authentication hygiene:** no `+all` SPF, no shared permissive senders,
  valid DKIM keys, and a sending reputation that providers accept.
- **Logo rights:** trademark or prior-use evidence for the mark the certificate
  will cover. Legal review precedes certificate purchase.
- **Provider acceptance:** verify that the intended providers accept the chosen
  certificate issuer and evidence type.
- **Hosting:** public HTTPS, stable URLs, no access controls that block
  automated fetches.

If DMARC is not enforced, stop the BIMI work and fix authentication first.
BIMI must not be used to bypass or weaken DMARC.

## Logo and SVG rules

Use the original vector mark whenever possible. PNG/JPG files are previews or
sources for vectorization; they are not BIMI indicators. Do not embed a raster
inside SVG or rename a raster to `.svg`.

Core SVG Tiny PS requirements:

- Root `<svg>` in the SVG namespace with `version="1.2"` and
  `baseProfile="tiny-ps"`.
- Exactly one non-empty `<title>`; include `<desc>` for accessibility.
- No root `x=` or `y=`.
- No scripts, animation, interactivity, links, external references, embedded
  raster images, filters, masks, or patterns.
- Local fragment references only (`#id`).
- No DTD, entity declarations, or `xml-stylesheet`.
- LF (`0x0A`) line endings throughout; hashes are calculated over LF-normalized
  XML.
- `.svg` extension, or `.svgz` when the file is gzip-compressed.
- Uncompressed size normally at most 32 KiB; smaller is better.
- Use a square, centered composition with a solid background and adequate
  padding for circular or rounded-square crops.
- Include at least two rendered colors and verify legibility at small sizes and
  in light/dark themes.

Gmail additionally requires absolute pixel `width` and `height` of at least
96, and recommends a solid background, a square image, `<desc>`, and a 32 KiB
or smaller file. Provider rules can change; verify the current Gmail guidance.

Use `scripts/validate-bimi-svg.py` for preflight and
`scripts/convert-bimi-svg.py` for conservative conversion. See
`references/logo-and-svg.md` and `references/conversion-and-validation.md`.

## DNS record

Default record:

```dns
default._bimi.example.com. 3600 IN TXT "v=BIMI1; l=https://static.example.com/bimi/v1/logo.svg; a=https://static.example.com/bimi/v1/certificate.pem"
```

- `v=BIMI1` is required and must be first.
- `l=` is the HTTPS SVG URL. It may be empty only when the evidence document
  supplies the indicator or when declining to publish.
- `a=` is the HTTPS PEM evidence URL. It may be empty for self-assertion.
- `lps=` and `avp=` are optional; enable only after confirming provider support
  and the operational need.
- Do not "fix" malformed records at the receiver; publish exact, valid syntax.
- Use TXT at the selector label. Do not put a CNAME at the same name as a TXT
  record. Selector CNAME aliases are a provider-supported pattern, not a
  default.

Subdomains:

- Mail from `news.example.com` queries `default._bimi.news.example.com` first,
  then falls back to `default._bimi.example.com` if the subdomain record is
  absent.
- Publish the default record at the organizational domain to cover subdomains.
- To exclude a subdomain while the organizational domain has BIMI, publish an
  explicit declination at the subdomain:
  `v=BIMI1; l=; a=;`.
- Each subdomain still needs enforced DMARC; a parent policy alone may not be
  enough when the subdomain has its own record.

See `references/dns-and-subdomains.md` for selectors, `lps`, `avp`, TTL, and
verification commands.

## Evidence: VMC and CMC

- **VMC:** verifies a registered trademark or government mark. Gmail can show
  a verified checkmark for VMC-backed BIMI.
- **CMC:** covers prior-use marks or permitted modifications. Gmail can show
  the logo without the VMC checkmark.
- Gmail's setup flow uses the PEM evidence file; standalone SVG self-assertion
  is not supported there. Apple Mail display also depends on the receiving
  provider validating an evidence document.
- Provider acceptance is not universal. The BIMI Group lists Mark Verifying
  Authorities (MVAs); inclusion does not guarantee that every provider trusts
  the issuer.
- The PEM must contain the end-entity certificate and the issuance chain,
  ordered from the leaf through intermediates; root inclusion is optional.
- The certificate must match the assertion domain (or selector + domain) in its
  SAN, carry the BIMI EKU and logotype extension, and be valid, unrevoked, and
  CT-logged.
- Host the chain at `a=` over HTTPS. Renew before expiry and publish the new
  URL; keep the old chain until caches and DNS TTLs drain.
- The `l=` SVG and the certificate's embedded logotype should match; providers
  may compare them.

Gmail and Apple Mail both depend on evidence for logo display in practice.
Gmail accepts VMC or CMC; Apple Mail display also depends on the **receiving
mail provider** implementing BIMI, being verified by Apple, validating an
evidence document such as a VMC, and adding the required headers. Do not
promise Apple Mail display from sender configuration alone. Apple Business
Connect Branded Mail is a separate program, not a BIMI substitute.

See `references/certificates.md`.

## Cloud hosting

Host the SVG and PEM as public static assets:

- HTTPS with a trusted chain and TLS 1.2 or newer; direct URLs, no auth,
  cookies, signed URLs, geo/IP allowlists, or bot challenges.
- Receivers may not follow redirects or may limit them; point DNS at the final
  asset URL.
- Serve SVG as `image/svg+xml`; serve the PEM as a certificate/octet-stream
  type and verify the response. Do not let a CDN rewrite or optimize the
  validated SVG.
- Use immutable, versioned paths for changes and long cache lifetimes; use
  shorter cache/TTL only when operating a stable URL.
- Keep origin storage private and expose only the intended objects through the
  CDN. Do not enable directory listing.
- Grant CI only the permissions needed to publish these assets. Never upload
  private keys, account credentials, or unrelated bucket objects.
- Verify from outside the network: status, MIME, size, hash, TLS, redirects,
  and body equality.

Provider patterns:

- **AWS:** private S3 bucket, CloudFront with Origin Access Control, custom
  domain + ACM certificate, Route 53 DNS, WAF exceptions for the BIMI paths.
  Avoid public S3 website endpoints as the long-term design.
- **Cloudflare:** private R2 bucket behind a custom domain or Worker, correct
  content types, WAF/Bot Fight exceptions for BIMI paths, cache rules that do
  not transform the asset.
- **Other static hosts:** the same contract applies; verify access controls and
  transform behavior.

See `references/cloud-hosting.md` for deployment sequence, cache/versioning,
rollback, and monitoring.

## Rollout and verification

1. **Local:** convert, validate, inspect at 16-512 px, compare against brand
   assets, and record the SHA-256 of the validated files.
2. **Hosting:** publish to a versioned URL; verify HTTPS, MIME, size, hash,
   and access from an external network.
3. **DNS:** lower TTL, publish the record, and verify the TXT answer and DMARC
   state. Do not change DNS and assets in the same unreviewed step.
4. **Provider test:** send authenticated mail to seed accounts at each target
   provider; inspect `Authentication-Results` for DMARC/BIMI outcomes and the
   rendered indicator.
5. **Expand:** add selectors/domains only after the first scope is stable.
6. **Rollback:** restore the previous DNS value or asset version; keep the
   previous record and files until the change is proven.

Common failures: DMARC not enforced, misaligned SPF, a subdomain at `p=none`,
missing/incorrect `a=` chain, certificate SAN mismatch, SVG over 32 KiB,
scripts/external references, wrong MIME, auth/WAF challenge, redirect chain,
CDN transformation, stale cache, and provider reputation or issuer acceptance.

See `references/rollout-and-troubleshooting.md`.

## Anti-patterns

- Publishing BIMI before DMARC enforcement or alignment.
- Treating BIMI as proof that a message is safe; it is a brand signal, not a
  spam/phishing verdict.
- Using a PNG/JPG as the indicator, embedding raster data in SVG, or tracing a
  raster without design review.
- Hand-editing SVG in ways that remove accessibility or alter the mark.
- Assuming a VMC/CMC is accepted by every provider or covers every domain.
- Uploading a private key with the PEM chain.
- Serving assets behind login, geo-fencing, bot challenges, or signed URLs.
- Using redirect chains or a CDN that rewrites/optimizes SVG.
- Changing DNS and deleting the old asset at the same time.
- Publishing `lps`/`avp` without verifying provider support.
- Claiming Apple Mail or Gmail display without provider-side verification.

## Scripts

- `scripts/validate-bimi-svg.py` — offline structural/security preflight.
  Exit `0` valid, `1` invalid, `2` usage/unreadable input.
- `scripts/convert-bimi-svg.py` — conservative common-SVG to Tiny PS
  conversion. Refuses unsupported constructs; writes atomically; supports
  `--dry-run`, `--json`, `--square`, `--size`, `--background`, `--in-place`,
  and `--keep-metadata`.
- `scripts/test-bimi-scripts.sh` — offline regression suite.

Run:

```sh
python3 scripts/validate-bimi-svg.py --profile gmail logo.svg
python3 scripts/convert-bimi-svg.py --title "Example Inc." \
  --description "Example Inc. brand mark" --square --size 512 \
  --background "#ffffff" logo.svg
python3 scripts/validate-bimi-svg.py --profile gmail logo.tiny-ps.svg
```

The scripts use only the Python standard library and no network. They are not
certification tools; validate with the current BIMI Group RNC schema and
provider validators before publishing.

## References

- `references/standards-and-scope.md` — roles, requirements, standards status,
  provider variance, record model.
- `references/logo-and-svg.md` — design, SVG Tiny PS rules, size, Gmail, raster
  handling, accessibility.
- `references/conversion-and-validation.md` — converter usage, supported
  subset, refusal table, validation workflow.
- `references/dns-and-subdomains.md` — DMARC gate, records, selectors,
  subdomain fallback/opt-out, `lps`/`avp`, TTL, verification.
- `references/certificates.md` — VMC/CMC, PEM chain, Gmail/Apple, renewal,
  revocation, issuer trust.
- `references/cloud-hosting.md` — HTTPS/MIME, no-blocker rules, AWS/Cloudflare
  patterns, versioning/cache, CI, rollback, observability.
- `references/rollout-and-troubleshooting.md` — staged rollout, verification,
  failure diagnosis, rollback, ownership.
- `references/audit-checklist.md` — review checklist and output format.

## Review output format

```markdown
## Summary
Scope, domains/providers reviewed, and overall readiness.

## Findings
### [Severity] Title
- Evidence: file, DNS answer, header, certificate, or fetch result.
- Impact: display failure, security exposure, brand risk, or operational risk.
- Recommendation: concrete change and tradeoff.
- Verification: command, fetch, or provider test that proves the fix.

## Assumptions and open questions
Unknowns that could change the conclusion.

## Validation performed
Commands, provider tests, and evidence.

## Residual risk
Accepted risks with owner and review date.
```

Severity: **Critical** (active brand/security exposure or broken
authentication), **High** (likely non-display or trust failure), **Medium**
(degraded coverage or operability), **Low** (hygiene). Never claim provider
display or standards conformance without evidence.
