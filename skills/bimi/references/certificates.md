# BIMI evidence: VMC, CMC, and provider requirements

## What the evidence document is

A BIMI Mark Certificate (VMC or CMC) is an X.509 evidence document that binds a
verified mark to one or more domains and embeds the approved SVG logotype. It is
not a TLS certificate, not a DKIM key, and not a substitute for DMARC.

| Type | Covers | Typical use |
|---|---|---|
| **VMC** | Registered trademark or government mark | Strongest evidence; Gmail can show its verified checkmark |
| **CMC** | Prior-use mark or permitted modification of a registered mark | Gmail can display the logo without the VMC checkmark |

Issuance requires an eligible mark, a Mark Verifying Authority (MVA), and the
provider's acceptance. The BIMI Group lists MVAs and their CT logs, CRLs, and
roots; inclusion does not guarantee that every mailbox provider trusts that
issuer.

## Gmail

- Gmail requires VMC or CMC evidence for BIMI in practice.
- A VMC can display the verified checkmark; a CMC displays the brand avatar
  without that checkmark.
- Google's setup flow uses the PEM file and an `a=` URL; the `l=` SVG may be
  empty when the logo is embedded in the certificate.
- The hosting server must use HTTPS; TLS 1.2 or newer is recommended.
- Gmail's SVG rules include at least 96 x 96 absolute pixels, a 32 KB size
  target, a solid background recommendation, and `<desc>`.
- Confirm current Google Workspace or Gmail guidance before publishing. Rules
  have changed over time and can vary by product surface.

## Apple Mail

Apple Mail supports BIMI on iOS 16, iPadOS 16, macOS Ventura 13 or later, and
on iCloud.com. Apple's documentation says the **mail provider** must:

- be on the BIMI Group's supporting-provider list and be verified by Apple;
- ensure message/domain compliance with the BIMI draft;
- verify a BIMI Evidence Document, for example a VMC trusted by the provider;
- add the required headers.

Therefore, a sender cannot guarantee Apple Mail display from its own DNS alone.
Apple's wording refers to VMCs and other evidence documents; issuer and
evidence acceptance is provider-specific. Verify with the actual receiving
provider; do not assume every Apple surface or provider accepts a CMC.

Apple Business Connect **Branded Mail** is a separate program for Apple's own
mail surfaces. It is not BIMI and does not replace a BIMI record or certificate.

## Certificate profile checks

When validating a VMC/CMC, check:

- signature chain to a trusted BIMI/MVA root;
- validity period (`notBefore`/`notAfter`);
- revocation status via the certificate's CRL distribution point;
- Certificate Transparency SCTs from a recognized log;
- BIMI EKU `id-kp-BrandIndicatorforMessageIdentification`;
- logotype extension containing the SVG indicator;
- SAN `dNSName` matching the assertion domain, or selector + `_bimi` + domain;
- no duplicate or multiple end-entity VMCs in one fetch;
- chain ordered leaf, intermediates, optional root.

A certificate that parses but fails one of these checks is not usable evidence.

## PEM hosting

The `a=` URL points to a PEM file:

```text
https://static.example.com/bimi/v1/certificate.pem
```

- Serve the end-entity certificate first, then intermediates; root is optional.
- No private key, password, or unrelated certificate belongs in the file.
- Use a stable, public HTTPS URL with no auth, cookies, geo/IP restriction, or
  bot challenge.
- A `.pem` filename is recommended.
- Serve a certificate-friendly content type or `application/octet-stream` and
  verify the response; provider fetchers care about the body and chain.
- Version the path on renewal and keep the previous chain available during the
  overlap.

Do not confuse this with the HTTPS server certificate that protects the asset
host. The TLS certificate must also be valid, trusted, and unexpired; it is a
separate operational dependency.

## Renewal and revocation

1. Order the renewed certificate before expiry with the same mark/domain scope.
2. Validate the new chain and logotype.
3. Publish it at a new versioned URL.
4. Update DNS `a=` and verify provider fetches.
5. Keep the old chain until DNS TTLs and provider caches drain.
6. Revoke the old certificate only when it is safe to do so.
7. Record the new expiry and alert well before it.

If the mark or domain set changes, treat it as a new evidence project, not a
simple renewal. SAN changes can alter which subdomains or selectors the
certificate supports.

## Provider acceptance matrix

Build a matrix for the actual targets:

| Provider/tenant | Evidence accepted | SVG rules | Display verified | Notes |
|---|---|---|---|---|
| Gmail / Workspace | VMC or CMC | Gmail rules | yes/no | record tenant and date |
| Apple Mail via provider | evidence trusted by provider | BIMI + provider | yes/no | provider-dependent |
| Yahoo / other | verify current docs | verify | yes/no | do not assume |
| Fastmail / other | verify current docs | verify | yes/no | do not assume |

“Display verified” means an authenticated test message actually rendered the
indicator at that provider, not that the DNS record looked correct.

## Troubleshooting

| Symptom | Likely cause | Check |
|---|---|---|
| No logo at any provider | DMARC not enforced or misaligned | `_dmarc`, `Authentication-Results` |
| Gmail shows nothing | no/untrusted evidence, invalid chain, SAN mismatch, poor reputation | `a=` fetch, chain, SAN, Gmail guidance |
| Apple Mail shows nothing | provider not BIMI-enabled/verified, evidence not trusted, headers absent | provider capabilities, headers |
| Logo at one provider only | provider policy, issuer acceptance, cache | provider matrix and logs |
| Certificate fetch fails | auth, redirect, TLS, WAF challenge, wrong MIME | external `curl -I`/body fetch |
| Logo differs from certificate | `l=` and embedded logotype mismatch | compare files and hashes |
| Sudden stop after renewal | stale `a=`, expired old chain, revocation, cache | DNS value, expiry, CRL, provider cache |

## Review checklist

- [ ] Mark rights and legal approval documented.
- [ ] VMC vs CMC decision matches provider requirements.
- [ ] Issuer is accepted by every target provider.
- [ ] SAN covers the intended domains/selectors.
- [ ] BIMI EKU, logotype, validity, CT, and CRL verified.
- [ ] PEM chain ordered and contains no private key.
- [ ] `a=` URL is public HTTPS and directly fetchable.
- [ ] `l=` SVG matches the embedded logotype.
- [ ] Renewal owner and expiry alerts exist.
- [ ] Rollback certificate URL is retained.
- [ ] Provider display tests recorded with dates.

## Sources

- Google Workspace: Set up BIMI:
  <https://knowledge.workspace.google.com/admin/security/set-up-bimi>
- Google Workspace update: BIMI Common Mark Certificates:
  <https://workspaceupdates.googleblog.com/2024/09/gmail-additional-bimi-protections.html>
- Apple Support: About BIMI support in Apple Mail:
  <https://support.apple.com/en-us/108340>
- Apple Developer: Prepare your email server for BIMI:
  <https://developer.apple.com/support/bimi/>
- BIMI Group: Mark Certificate issuers:
  <https://bimigroup.org/vmc-issuers/>
- IETF: Fetch and Validation of Verified Mark Certificates:
  <https://datatracker.ietf.org/doc/draft-fetch-validation-vmc-wchuang/>
- BIMI Group: Mark Certificate Guidelines:
  <https://bimigroup.org/supporting-documents/>
