# BIMI DNS records, subdomains, and selectors

## DMARC gate

Do not publish BIMI until the sending domains meet all of these:

- Organizational domain has a strong DMARC policy:
  `p=quarantine` or `p=reject` with effective `pct=100`.
- Every RFC 5322 From domain either inherits that policy or publishes its own
  strong policy. A subdomain record at `p=none` defeats BIMI for that subdomain.
- If `sp=` is present, it is not `none`.
- SPF and/or DKIM align with the From domain. Prefer both, and make SPF align
  via a custom MAIL FROM/Return-Path domain where the ESP supports it.
- Authentication is stable across all legitimate senders, including marketing,
  transactional, and delegated third parties.

If the domain has not reached enforcement, BIMI is premature. “BIMI” is not a
reason to keep a permissive DMARC policy.

## Default record

```dns
default._bimi.example.com. 3600 IN TXT "v=BIMI1; l=https://static.example.com/bimi/v1/logo.svg; a=https://static.example.com/bimi/v1/certificate.pem"
```

- Use `default._bimi` for the normal brand indicator.
- `v=BIMI1` is required and must be first.
- `l=` is the HTTPS SVG. It can be empty only when the evidence document
  supplies the indicator or when declining to publish.
- `a=` is the HTTPS PEM chain. It can be empty for self-assertion, but many
  providers will not display without evidence.
- Keep the record at one TXT RRset. Multiple conflicting records cause
  unpredictable evaluation.

Some providers accept a VMC-only example shaped like:

```dns
v=BIMI1;l=;a=https://example.com/bimi/certificate.pem
```

Confirm the current provider guidance before choosing that shape. Keeping a
valid `l=` value and a matching embedded logotype is usually easier to audit.

## Subdomains

Mail from `news.example.com` looks up:

```text
default._bimi.news.example.com
```

If that name has no record, the receiver falls back to:

```text
default._bimi.example.com
```

The “organizational domain” follows DMARC/public-suffix rules: it is the
registrable domain (for example `example.co.uk`), not a public suffix such as
`co.uk`.

Publishing at the organizational domain is the normal way to cover all
subdomains. A subdomain can:

- **inherit:** publish no `_bimi` record and rely on the organizational domain;
- **override:** publish its own record, logo, and evidence;
- **decline explicitly:** publish
  `v=BIMI1; l=; a=;` to stop inheritance.

Explicit declination is useful for a subdomain that must not carry the parent
brand. Remember that the subdomain still needs enforced DMARC for its mail.

Each subdomain that publishes its own DMARC record must also enforce. Do not
assume the parent policy covers a subdomain that has its own `p=none` record.

## Selectors

The selector is the label before `_bimi`. `default` is used when no
`BIMI-Selector` header is present. Additional selectors support alternative
logos or controlled testing:

```dns
holiday._bimi.example.com. 3600 IN TXT "v=BIMI1; l=https://static.example.com/bimi/holiday/v1/logo.svg; a=https://static.example.com/bimi/holiday/v1/certificate.pem"
```

A message requests it with:

```text
BIMI-Selector: v=BIMI1; s=holiday;
```

The header must be covered by the aligned DKIM signature. If it is unsigned,
providers may ignore it. Each selector is a separate DNS, certificate, cache,
and verification unit.

Selector CNAME aliases are used in some guidance for `lps` patterns, but a CNAME
cannot coexist with a TXT record at the same name. Prefer explicit TXT records
unless the chosen provider documents the alias pattern.

## `lps` and `avp`

```dns
v=BIMI1; l=https://example.com/bimi/logo.svg; a=https://example.com/bimi/cert.pem; lps=brand-,info-
```

- `lps` enables local-part-derived selectors only when the provider supports it.
- An empty `lps=` value means any local part may trigger a lookup.
- Prefixes are comma-separated and matched against the normalized local part.
- Each derived selector should have its own record and evidence.
- `avp=brand` (default) prefers the BIMI logo; `avp=personal` prefers a
  personal avatar when available.

Do not publish these tags speculatively. They add lookups and require provider
behavior that may not exist.

## TTL and change management

- Lower TTL to 300-600 seconds before a change, at least one old TTL period in
  advance.
- Publish the new record and assets, verify, then restore a normal TTL.
- Keep the previous record and assets until the new state is proven and caches
  have drained.
- Never delete the old asset at the same moment as the DNS switch.
- Avoid frequent logo/DNS churn; providers and MTAs cache records, indicators,
  and evidence for their own periods.

## Verification commands

```sh
dig +short TXT default._bimi.example.com
dig +short TXT _dmarc.example.com
dig +short TXT _dmarc.news.example.com
dig +short TXT default._bimi.news.example.com
dig +short TXT holiday._bimi.example.com
```

Check:

- exactly the intended TXT value, without truncation or concatenation surprises;
- quotes and semicolons are valid; no receiver-side repair is assumed;
- DMARC is enforced on the relevant domain;
- the logo and PEM URLs are reachable directly over HTTPS;
- the response is `200`, not a login, challenge, or redirect chain;
- the body matches the validated bytes.

Use an external resolver and an external network path. A corporate resolver or
an allowlisted office IP can hide the failure a provider will see.

## Record review

- [ ] Organizational domain and every From domain have enforced DMARC.
- [ ] Subdomain strategy is explicit: inherit, override, or decline.
- [ ] `default._bimi` exists where expected.
- [ ] Selector names and `BIMI-Selector` usage are intentional.
- [ ] `l=` and `a=` are direct HTTPS URLs.
- [ ] `lps`/`avp` are used only with documented provider support.
- [ ] TTL lowered before change and restored after.
- [ ] Old values retained for rollback.
- [ ] Verified from an external resolver and network.

## Sources

- IETF BIMI core draft (records, selectors, subdomain fallback):
  <https://datatracker.ietf.org/doc/draft-brand-indicators-for-message-identification/>
- IETF BIMI implementation guidance:
  <https://datatracker.ietf.org/doc/draft-brotman-ietf-bimi-guidance/>
- BIMI Group implementation guide:
  <https://bimigroup.org/implementation-guide/>
- BIMI Group sender FAQ (organizational domain and subdomains):
  <https://bimigroup.org/faqs-for-senders-esps/>
- BIMI Group selectors:
  <https://bimigroup.org/how-and-why-to-implement-bimi-selectors/>
