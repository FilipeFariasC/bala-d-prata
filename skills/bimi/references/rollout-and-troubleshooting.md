# BIMI rollout, verification, and troubleshooting

## Rollout sequence

### Phase 0: readiness

- Inventory domains, subdomains, ESPs, and delegated senders.
- Confirm DMARC enforcement and alignment on every From domain.
- Decide evidence: none, VMC, or CMC; confirm provider acceptance.
- Confirm mark rights and brand approval.
- Name owners for DNS, hosting/CDN, certificate, legal, and provider testing.

Do not proceed if any From domain can still send unauthenticated mail or has
an unknown sender. BIMI will not fix deliverability or spoofing.

### Phase 1: local asset approval

1. Convert and validate the SVG.
2. Render at small and large sizes.
3. Compare with the approved master.
4. Record SHA-256 and the approved source revision.
5. Validate the PEM chain and logotype, if evidence is used.

### Phase 2: staging

- Publish assets at a non-production or versioned path.
- Fetch them from an external network with a plain HTTP client.
- Validate DNS in a test zone if available.
- Run provider validators against the staged URLs.
- Do not publish the production TXT record yet.

### Phase 3: controlled production

1. Lower DNS TTL at least one old TTL period before the change.
2. Publish the versioned assets.
3. Verify external fetch and hashes.
4. Publish the BIMI TXT record for one domain/selector.
5. Verify DNS answers and DMARC.
6. Send authenticated test messages to seed accounts at each target provider.
7. Inspect `Authentication-Results` and the rendered indicator.
8. Expand to more domains/selectors only after the first is stable.
9. Restore normal TTL after the observation window.

### Phase 4: operate

- Monitor certificate expiry, asset availability, DNS drift, and WAF blocks.
- Re-validate whenever the logo, certificate, host, CDN, or WAF changes.
- Review provider requirements periodically; this space changes.
- Keep the previous asset and record version until the next planned change.

## Verification matrix

| Layer | Evidence |
|---|---|
| DNS | `dig +short TXT <selector>._bimi.<domain>` matches the intended record |
| DMARC | `dig +short TXT _dmarc.<domain>` is enforced; alignment confirmed |
| SVG | offline validator, official RNC/provider validator, size/hash |
| Hosting | external `curl` returns `200`, correct MIME, no redirect/challenge |
| PEM | chain, SAN, BIMI EKU, logotype, validity, CT, CRL checked |
| Mail | authenticated test message to each provider, `Authentication-Results` |
| Display | actual indicator observed at the provider; record date/tenant |
| Operations | alerts for expiry, 4xx/5xx, hash drift, DNS drift, WAF blocks |

“DNS is correct” is not “BIMI displays.” Record each layer separately.

## Common failures

### No logo anywhere

- DMARC is `p=none`, below 100% quarantine, or missing on a From subdomain.
- SPF/DKIM do not align with the From domain.
- The BIMI TXT record is missing, at the wrong name, or malformed.
- The record is present but the provider does not support BIMI or evidence.
- The sender has no reputation with the provider.

Start with DMARC and `Authentication-Results`, not the logo.

### Gmail does not display

- No VMC/CMC, untrusted issuer, expired/revoked certificate, or bad chain.
- SAN does not match the assertion domain/selector.
- SVG violates Gmail's dimensions or Tiny PS rules.
- Asset fetch fails due to auth, redirect, WAF, or MIME.
- The `l=` SVG and embedded logotype conflict.
- Reputation or sending history is insufficient.

### Apple Mail does not display

Apple Mail display depends on the receiving mail provider implementing BIMI,
being verified by Apple, validating the evidence document, and adding the
required headers. Confirm the provider's support and evidence acceptance; a
correct sender record alone is not sufficient. Do not confuse Apple Business
Connect Branded Mail with BIMI.

### Logo appears at one provider only

- Provider-specific evidence acceptance or reputation.
- Cached old record/asset at one provider.
- Different selector or header handling.
- Different SVG renderer or UI policy.
- Provider has not refreshed DNS.

Build a per-provider matrix; do not average the results.

### Asset fetch fails

Check in this order:

1. exact URL from DNS, not a guessed URL;
2. DNS resolution and TLS from an external network;
3. status code and redirects;
4. WAF/bot challenge or login page;
5. content type and body;
6. file size and hash;
7. CDN transform/minification;
8. cache staleness.

### Asset changes do not appear

- Stable URL with long cache; switch to a versioned URL.
- Provider/MTA cache; wait or change the URL.
- DNS TTL; verify the current answer.
- CDN edge cache; purge or version.
- Old certificate/PEM still referenced.

### Certificate renewal breaks display

- DNS still points to the old `a=` URL.
- New chain missing an intermediate or contains duplicates.
- New SAN no longer covers the domain/selector.
- Old certificate expired or was revoked before overlap.
- Provider has not refreshed the cached evidence.

## Incident response

1. **Stop the change.** Do not keep editing DNS/assets while diagnosing.
2. **Preserve evidence.** Record DNS answers, headers, hashes, certificate
   metadata, provider results, and timestamps.
3. **Contain.** If brand risk or a broken assertion is active, restore the
   previous record/asset or publish an explicit declination
   (`v=BIMI1; l=; a=;`) for the affected scope.
4. **Diagnose by layer.** DNS → DMARC → asset fetch → SVG → evidence →
   provider policy.
5. **Fix the root cause.** Do not “fix” by loosening DMARC or disabling WAF
   globally.
6. **Verify.** Re-run the full matrix, including provider display.
7. **Record.** Postmortem, owner, follow-up, and review date.

A BIMI outage is usually a display/brand issue, not a mail-flow outage. Do not
escalate it into an authentication change that could reject legitimate mail.

## Ownership

| Area | Owner |
|---|---|
| DMARC/SPF/DKIM and sender inventory | email platform/security |
| DNS record and TTL change | DNS/network or platform |
| SVG design and brand approval | brand/design |
| VMC/CMC purchase and renewal | legal/brand/security |
| Cloud storage, CDN, WAF | platform/cloud |
| Provider testing and support | deliverability/email ops |
| Incident and rollback decision | named on-call/owner |

No single team should silently change DNS, assets, and certificates without the
others knowing. Record the change window and rollback owner.

## Post-change checklist

- [ ] DNS answer verified externally.
- [ ] DMARC remains enforced; no authentication regression.
- [ ] Asset status/MIME/body hash verified.
- [ ] Certificate chain/SAN/EKU/expiry verified.
- [ ] Provider test matrix updated with date and tenant.
- [ ] Old asset/record retained for rollback.
- [ ] Monitoring and alerts active.
- [ ] Change record and residual risk documented.
