# BIMI standards, scope, and record model

## Status

BIMI and its companion specifications are active IETF Internet-Drafts, not
final RFCs. They expire and change. Verify the current revision, the BIMI
Group guidance, and each mailbox provider's documentation before publishing.
RFC 9495 is unrelated: it defines the CAA `issuemail` property for email
certificates.

| Document | Role |
|---|---|
| `draft-brand-indicators-for-message-identification` | Core assertion record, selectors, headers, receiver processing |
| `draft-brotman-ietf-bimi-guidance` | Implementation guidance, hosting/CDN, caching, deployment |
| `draft-svg-tiny-ps-abrotman` | SVG Tiny Portable/Secure profile and RNC schema |
| `draft-fetch-validation-vmc-wchuang` | VMC fetch, chain, domain, EKU, CT, revocation validation |
| BIMI Group Mark Certificate Guidelines | VMC/CMC issuance requirements |
| BIMI Group Mark Verifier list | Mark Verifying Authorities (MVAs), CT logs, CRLs, roots |

BIMI does not define message authentication. It relies on DMARC plus aligned
SPF/DKIM and on mailbox-provider policy. It does not prove a message is
non-spam, non-phishing, or safe. It is a brand indicator, not a trust verdict.

## Participants

- **Domain owner/brand:** controls the From domain, DNS, logo, and evidence.
- **Mailbox provider (MBP):** evaluates authentication, reputation, BIMI, and
  evidence; may apply additional policy.
- **Mail transfer agent (MTA):** performs authentication and BIMI evaluation,
  then adds result/location/indicator headers.
- **Mail user agent (MUA):** displays or suppresses the indicator according to
  its host's policy.
- **Mark Verifying Authority (MVA):** issues VMC/CMC evidence. MVA acceptance is
  provider-specific; the BIMI Group list is not a universal trust list.

## Minimum sender requirements

- Strong DMARC on the organizational domain and the RFC 5322 From domain:
  `p=quarantine` or `p=reject` with effective `pct=100`.
- If a subdomain policy is published, it must not be `none`.
- Aligned SPF or DKIM. Prefer both; provider and reputation rules may be
  stricter than the protocol minimum.
- A conformant SVG Tiny PS indicator at an HTTPS URL.
- Optional but commonly required evidence: a VMC or CMC.
- A DNS assertion record at the selector label.

“Strong DMARC” is a prerequisite, not a checkbox. If a domain has unknown
senders, forwarding, or a permissive SPF record, fix that first. Publishing BIMI
over weak authentication creates a false brand signal and can fail provider
review.

## Assertion record model

A BIMI assertion is a DNS TXT record at:

```text
<selector>._bimi.<domain>
```

The default selector is `default`:

```text
default._bimi.example.com
```

Tags:

| Tag | Required | Meaning |
|---|---|---|
| `v` | yes | `BIMI1`; must be the first tag and match exactly |
| `l` | yes | HTTPS URL of the SVG indicator; may be empty |
| `a` | no | HTTPS URL of the evidence document; empty means none |
| `lps` | no | Local-part selector prefixes |
| `avp` | no | Avatar preference, `brand` (default) or `personal` |

A declaration of non-participation is:

```text
v=BIMI1; l=; a=;
```

It is distinct from not publishing a record: it explicitly declines BIMI and
can be used to exclude a subdomain from an organizational-domain assertion.

Receivers must not repair malformed records. Publish exact syntax; unknown
tags are ignored by conforming receivers, but missing or malformed required
tags invalidate the record.

## Selectors

Selectors let one domain publish multiple indicators without changing every
message. A selector is a DNS label under `_bimi`; periods create DNS label
boundaries and can delegate a namespace.

- Use `default` for the normal brand indicator.
- Use additional selectors only for a real need: seasonal logo, regional
  brand, or controlled testing.
- A message can request a selector with the `BIMI-Selector` header. The header
  must be covered by the aligned DKIM signature; otherwise receivers may ignore
  it.
- Each logo normally needs its own evidence document when the provider requires
  evidence.
- Each selector still needs enforced DMARC on the From domain.

Prefer one stable default selector unless the operational need is clear.
Selectors multiply DNS, certificate, cache, and verification work.

## Local-part selectors (`lps`)

`lps` lets a domain use the local part of the sender address as a selector.
This is useful when some addresses (for example `marketing@`) should show a
logo and others should not.

Rules to apply:

- Enable only after confirming the target provider supports `lps`.
- The value is a comma-separated list of allowed prefixes; an empty value means
  any local part may trigger a lookup.
- The receiver normalizes the local part, checks the prefixes, and performs an
  additional DNS lookup at the derived selector.
- If the derived record is absent, processing falls back to the original
  record.
- Each variant needs its own record, and usually its own evidence.

Do not use `lps` as a substitute for DMARC or as a hidden tracking mechanism.

## Avatar preference (`avp`)

`avp=brand` asks a supporting provider to prefer the BIMI logo over a personal
avatar; `avp=personal` asks it to prefer the personal avatar when one exists.
The default is `brand`. Support is provider-specific and should not be assumed.

## Provider variance

BIMI is deliberately policy-driven at the receiver. A record that passes
protocol validation can still show no logo because of:

- DMARC policy, alignment, or reputation;
- missing or untrusted evidence;
- provider-specific certificate issuer acceptance;
- sender reputation, sending history, or rate;
- authentication or spam classification;
- header handling, caching, or UI policy;
- regional or product differences.

Record what each target provider actually does. Do not generalize a successful
Gmail test to Apple Mail, Yahoo, Fastmail, or a different tenant.

## Scope boundaries

In scope:

- DMARC readiness assessment for BIMI;
- logo preparation, SVG conversion, and validation;
- DNS assertion records, selectors, and subdomain strategy;
- VMC/CMC evidence selection and PEM hosting;
- public HTTPS hosting, CDN/WAF configuration, and rollout;
- provider verification and troubleshooting.

Out of scope or requiring a separate owner:

- buying certificates or trademark registration (business/legal);
- changing production DNS or cloud resources without approval;
- guaranteeing provider display;
- using BIMI as a replacement for SPF, DKIM, DMARC, ARC, or filtering;
- custom receiver/MUA implementation, which has its own draft guidance.

## Decision record

For a production change, record:

- organizational domain and From domains;
- DMARC/SPF/DKIM state and evidence;
- selector strategy;
- evidence type and issuer;
- asset URLs, hosting owner, and cache policy;
- provider test matrix and results;
- rollback record and asset versions;
- residual risk and review date.

## Sources

- IETF BIMI core draft: <https://datatracker.ietf.org/doc/draft-brand-indicators-for-message-identification/>
- IETF BIMI guidance draft: <https://datatracker.ietf.org/doc/draft-brotman-ietf-bimi-guidance/>
- IETF SVG Tiny PS draft: <https://datatracker.ietf.org/doc/draft-svg-tiny-ps-abrotman/>
- IETF VMC fetch/validation draft: <https://datatracker.ietf.org/doc/draft-fetch-validation-vmc-wchuang/>
- BIMI Group implementation guide: <https://bimigroup.org/implementation-guide/>
- BIMI Group sender FAQ: <https://bimigroup.org/faqs-for-senders-esps/>
- BIMI Group MVA list: <https://bimigroup.org/vmc-issuers/>
