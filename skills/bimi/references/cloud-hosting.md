# Cloud hosting and deployment for BIMI assets

## Hosting contract

The SVG and PEM must be retrievable by automated mailbox-provider systems that
are not browsers and cannot solve interactive challenges.

Required:

- Public HTTPS URL with a trusted certificate chain.
- TLS 1.2 or newer.
- Direct `200` response for the exact URL in DNS.
- No authentication, cookies, signed URLs, geo/IP allowlist, or bot challenge.
- No redirect chain; ideally no redirect at all.
- SVG served as `image/svg+xml`; PEM served as a certificate type or
  `application/octet-stream`, with the exact chain in the body.
- Stable, immutable versioned paths for changes.
- Origin storage private, with only the intended objects exposed.
- No directory listing, source maps, or unrelated files.

Recommended headers:

```http
Cache-Control: public, max-age=31536000, immutable
X-Content-Type-Options: nosniff
```

Use a long immutable cache only for versioned paths. For a stable path, use a
shorter cache and invalidate deliberately.

## Why redirects and challenges fail

Receivers may not follow redirects, may follow only a limited number, or may
treat a challenge page as an invalid asset. A CDN that redirects to a login,
a country block, a WAF managed challenge, or a “verify you are human” page will
break BIMI even though a browser test succeeds.

Test with a plain HTTP client from an external network:

```sh
curl -fsS -D - -o /tmp/bimi-logo.svg https://static.example.com/bimi/v1/logo.svg
curl -fsS -D - -o /tmp/bimi-cert.pem https://static.example.com/bimi/v1/certificate.pem
sha256sum /tmp/bimi-logo.svg /tmp/bimi-cert.pem
```

Check status, content type, length, `cache-control`, redirects, TLS, and body
hash. Repeat from a network outside the corporate perimeter.

## AWS pattern: private S3 + CloudFront

Recommended shape:

1. Private S3 bucket for BIMI assets; block public access.
2. CloudFront distribution with Origin Access Control (OAC) to the bucket.
3. Custom domain with an ACM certificate (CloudFront certificates are issued
   in `us-east-1`).
4. Route 53 (or external DNS) alias to CloudFront.
5. WAF/web ACL that does not challenge or block the BIMI paths.
6. Upload objects with explicit content type and cache metadata.

Example object metadata at upload:

```sh
aws s3 cp logo.svg \
  s3://example-bimi-assets/bimi/v1/logo.svg \
  --content-type image/svg+xml \
  --cache-control 'public, max-age=31536000, immutable'

aws s3 cp certificate.pem \
  s3://example-bimi-assets/bimi/v1/certificate.pem \
  --content-type application/x-pem-file \
  --cache-control 'public, max-age=31536000, immutable'
```

Do not use the S3 website endpoint as the long-term design: it is HTTP-oriented,
does not support OAC, and couples the public contract to the bucket. Keep the
bucket private and expose only the versioned prefix through CloudFront.

WAF notes:

- Create an explicit allow/skip rule for `/bimi/*` before generic managed rules.
- Do not require a browser user agent, CAPTCHA, or JavaScript challenge.
- Do not rate-limit provider fetches into failure.
- Keep logging enabled so blocked fetches are visible.
- Verify the rule from outside the account, not only in the console.

## Cloudflare pattern: R2 + custom domain or Worker

Recommended shape:

1. Private R2 bucket for BIMI assets.
2. Custom domain (or a Worker that serves only the allowed prefix) with a
   trusted TLS certificate.
3. Correct `Content-Type` on each object; do not rely on extension sniffing.
4. WAF/Bot Fight exceptions for the BIMI paths; no Access login.
5. Cache rules that do not transform, minify, or resize the SVG.
6. Versioned object keys; keep old versions for rollback.

Do not use a public `r2.dev` development URL as the production contract. Use a
controlled custom domain and test the exact DNS URL.

Cloudflare Access, Bot Fight Mode, managed challenges, and some WAF rules are
common causes of `403`/challenge responses to provider fetchers. Exempt only
the narrow BIMI prefix, not the whole zone.

## Other static hosts

The same contract applies to Netlify, Vercel, GitHub Pages, object storage, or
an origin server:

- verify the final host and path, not a preview URL;
- disable password protection and deploy previews for the production asset;
- ensure no framework middleware rewrites `.svg` or `.pem`;
- set content types and cache headers explicitly;
- disable image optimization/transformation for the BIMI path;
- confirm that the host returns the file body, not an HTML app shell.

A single-page application fallback that returns `index.html` for unknown paths
will break a mistyped asset URL. Test the exact path and content type.

## Versioning and cache

Use a new path for every approved asset change:

```text
/bimi/v1/logo.svg
/bimi/v1/certificate.pem
/bimi/v2/logo.svg
/bimi/v2/certificate.pem
```

- `v1`, `v2`, or a content hash are acceptable; a date or ticket ID is fine.
- Long immutable caching is safe because the path never changes content.
- Keep the previous version available until DNS TTLs and provider caches drain.
- Change DNS only after the new URL is externally verified.
- Do not reuse a path for different bytes with a long cache.
- If you must use a stable path, lower cache/TTL, purge deliberately, and
  re-verify; do not assume every provider purges on your schedule.

## CI/CD deployment

Recommended pipeline:

1. **Build/convert** the SVG in a controlled job; keep the source master.
2. **Validate** with the offline validator, official RNC/provider validator, and
   size/hash checks. Fail the job on errors.
3. **Approve** brand and, where required, security/legal review.
4. **Publish** to a new immutable version path using a scoped identity.
5. **Verify** from an external network: status, MIME, size, hash, TLS, no
   redirects, no challenge.
6. **Update DNS** through the approved change process, after asset verification.
7. **Test** authenticated mail at target providers.
8. **Retain** the previous version and record for rollback.

Least privilege:

- CI may write only the BIMI prefix in the asset bucket/bucket path.
- CI may not read unrelated objects, list the whole bucket, change bucket
  policy, disable WAF, or modify DNS unless that is a separately approved job.
- Prefer short-lived OIDC federation over long-lived cloud keys.
- Never place private keys, certificate request secrets, or account tokens in
  the repository, build logs, or asset bucket.
- Pin third-party actions/images and review their permissions.

Separate “publish asset” from “change DNS” when possible. The asset can be
verified before the public assertion changes; a bad DNS change is then a small,
reversible step.

## Rollback

- **Asset rollback:** point DNS back to the previous versioned URL; do not
  delete the old object.
- **DNS rollback:** restore the previous TXT value and TTL; keep the old record
  in the change ticket.
- **Certificate rollback:** restore the previous PEM URL if the new chain is
  rejected; do not revoke the old certificate until the new one is proven.
- **CDN/WAF rollback:** revert the rule/config change and verify from outside.
- **Cache:** if a stable URL was used, purge/invalidate and verify; if versioned,
  switch the URL instead of waiting.

Rollback must be tested or at least rehearsed. “We can restore it” is not a
rollback plan unless the old asset and record still exist and the owner can
act.

## Observability

Monitor:

- DNS TXT answer and TTL for each selector/domain;
- DMARC policy and alignment for each From domain;
- HTTPS status, redirect chain, MIME, byte size, and body hash;
- TLS certificate expiry and chain validity for the asset host;
- VMC/CMC expiry, revocation, and issuer acceptance;
- WAF/bot block rates for `/bimi/*`;
- provider display results from a seed/test matrix.

Alert on certificate expiry, asset 4xx/5xx, unexpected redirects, content hash
changes, DNS drift, and DMARC policy changes. Do not log secrets or full
personal mailbox content. Keep evidence for audits.

## Review checklist

- [ ] Public HTTPS URL returns the exact validated bytes.
- [ ] No auth, signed URL, geo/IP rule, bot challenge, or redirect.
- [ ] SVG MIME and PEM body verified.
- [ ] Origin private; only BIMI prefix exposed.
- [ ] Versioned paths and long cache; old version retained.
- [ ] WAF/Bot exceptions scoped to the BIMI prefix.
- [ ] CI identity least privilege; no long-lived secrets.
- [ ] External verification from outside the network.
- [ ] Rollback assets and DNS values recorded.
- [ ] Monitoring covers expiry, availability, hash, and WAF blocks.

## Sources

- IETF BIMI implementation guidance (hosting, CDN, redirects, caching):
  <https://datatracker.ietf.org/doc/draft-brotman-ietf-bimi-guidance/>
- BIMI Group sender FAQ:
  <https://bimigroup.org/faqs-for-senders-esps/>
- AWS: Using BIMI in Amazon SES:
  <https://docs.aws.amazon.com/ses/latest/dg/send-email-authentication-bimi.html>
- CloudFront Origin Access Control:
  <https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/private-content-restricting-access-to-s3.html>
- Cloudflare R2 public buckets/custom domains:
  <https://developers.cloudflare.com/r2/buckets/public-buckets/>
- Google Workspace: Set up BIMI (HTTPS/TLS and PEM hosting):
  <https://knowledge.workspace.google.com/admin/security/set-up-bimi>
