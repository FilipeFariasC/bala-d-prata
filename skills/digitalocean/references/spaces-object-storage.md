# Spaces Object Storage

Guidance for DigitalOcean Spaces: S3-compatible object storage, CDN, access
control, lifecycle, and cold storage. For block and shared filesystem storage,
see `references/volumes-nfs.md`.

## When to use Spaces

Use Spaces for unstructured objects: user uploads, media, backups, logs, static
site assets, and data lake inputs. Use Volumes for a single-writer filesystem,
NFS for shared POSIX semantics, and a managed database for transactional data.
Spaces is not a filesystem and does not provide POSIX locking or rename
semantics.

## Endpoint and compatibility

- Spaces exposes an S3-compatible API at a regional endpoint such as
  `<region>.digitaloceanspaces.com`.
- Use the correct regional endpoint. Cross-region access adds latency and
  transfer cost; keep consumers close to the bucket.
- AWS S3 SDKs and tools generally work, but not every S3 feature or header is
  supported. Test the specific operations you depend on.
- The DigitalOcean CLI does not manage individual objects; use the S3 API,
  `s3cmd`, `rclone`, or an SDK for object operations.
- Bucket names with periods break wildcard TLS matching. Avoid periods for
  browser-facing buckets.

## Access keys and permissions

- Spaces access keys are separate from DigitalOcean API tokens. They grant
  access to object storage, not the control panel or other resources.
- Prefer limited-scope keys (read-only or read/write) and per-bucket keys where
  the use case allows.
- Per-bucket access keys are incompatible with S3 bucket policies. Choose one
  model per bucket; do not mix them and expect both to work.
- You can share access to all buckets in an account/team, but not to an
  individual bucket through team roles alone.
- Rotate keys on a schedule and immediately after exposure. Store them in a
  secret manager, never in client-side code or public repositories.
- Do not put access keys in URLs. Presigned URLs are bearer credentials; keep
  expiry short and scope them to the minimum operation.
- Audit who can create keys and buckets; a leaked key can exfiltrate or delete
  data.

## Bucket policies and ACLs

- Prefer bucket policies for fine-grained, auditable access. Policies can grant
  or deny by principal, action, resource, and condition.
- ACLs are coarser and easier to misconfigure. Use them only when a tool requires
  them; do not rely on public-read ACLs for production assets.
- Deny public access by default. If a bucket serves public assets, restrict it
  to read-only `GetObject` on the intended prefix and document the exception.
- Avoid `Principal: "*"` with write/delete permissions. A public write bucket is
  an abuse and cost incident waiting to happen.
- Enforce TLS for access where the client supports it; do not disable
  certificate verification.
- Separate buckets by environment, data class, and retention. Do not mix public
  assets with private backups.
- Review policies after any access-key or application change.

## CDN

- Spaces CDN caches objects at edge locations and reduces origin load and
  bandwidth cost.
- Configure a custom domain and managed certificate for production; the default
  endpoint is suitable for testing but not branding.
- Understand cache keys, TTLs, and invalidation. Invalidation is not instant
  everywhere and can cost or rate-limit at scale.
- Do not cache authenticated or personalized responses on a shared CDN unless
  the cache key and authorization model are correct.
- CORS and CDN caching interact: a cached response must carry the right CORS
  headers for every allowed origin, or browsers will block it.
- Presigned URLs sent through the CDN have a smaller maximum payload than direct
  uploads. Verify the current limit before designing browser uploads.
- Cold Storage buckets do not support CDN; use a standard bucket for edge-served
  content.

## CORS

- Configure CORS when a browser at one origin must read or upload objects at the
  Spaces origin.
- Allow only required origins, methods, and headers. Avoid `*` when credentials
  or sensitive data are involved.
- Set a bounded max-age and test preflight behavior for the methods you use.
- CORS is enforced by the browser, not a substitute for bucket policy or
  authentication. A permissive CORS rule on a private bucket does not grant
  access by itself, but it widens the attack surface.
- Test uploads, downloads, and error responses, not just a simple GET.

## Lifecycle and versioning

- Lifecycle rules expire objects and abort incomplete multipart uploads. Without
  them, abandoned uploads and old versions accumulate cost.
- Configure rules by prefix and age; test on a non-production bucket first.
- Incomplete multipart uploads are automatically deleted after 30 days on
  Spaces, but explicit rules make intent visible.
- Versioning preserves overwritten and deleted object versions. On Spaces,
  versioning is configured through the S3-compatible API rather than the control
  panel in current documentation.
- Versioning increases storage cost and changes delete semantics (a delete
  marker versus permanent deletion). Define retention and noncurrent-version
  expiration.
- Object Lock/WORM behavior, if needed, must be verified against current
  support; do not assume S3 Object Lock parity.
- Lifecycle expiration is not a backup. Keep independent copies for critical
  data.

## Cold Storage

Spaces Cold Storage is a lower-cost tier for infrequently accessed objects.

- It is suitable for archives, compliance copies, and long-tail data, not for
  latency-sensitive or CDN-served content.
- Cold Storage buckets do not support CDN, static website hosting, bucket
  policies, or CORS. Design a separate standard bucket for public or
  browser-facing assets.
- Cold Storage cannot be the destination bucket for access logs.
- Retrieval can incur cost and latency; model the access pattern before moving
  data.
- Verify current minimum storage duration, retrieval, and lifecycle rules; these
  are easy to overlook.
- Keep metadata and an index outside the cold tier so you can find objects
  without scanning everything.

## Limits and durability

Current limits at the time of writing (verify before relying on them):

- Up to 100 buckets and 200 access keys per account; request increases if
  needed.
- New buckets support up to 800 total operations per second; `LIST` can be
  rate-limited further under load.
- `PUT` requests up to 5 GB; multipart parts up to 5 GB, minimum 5 MiB except the
  final part; up to 10,000 parts and 5 TB total per multipart upload.
- Incomplete multipart uploads are deleted after 30 days.
- Buckets are regional and cannot be transferred directly between regions or
  teams; use `rclone` or another S3-compatible tool.
- Spaces has no built-in backups. Replicate critical buckets to another bucket,
  account, or region and test restore.
- Buckets do not support DigitalOcean tags or S3 bucket tags.
- Access logs are configured through the API/Terraform, not the control panel.

## Static websites

- Enable static website hosting with an index document and optional error
  document.
- The bucket must be publicly readable for direct website access; prefer CDN +
  custom domain and restrict the policy to read-only.
- SPAs need a catch-all/error routing strategy; a missing object should return
  the app shell, not a raw XML error.
- Do not put secrets, source maps with private data, or draft content in a public
  website bucket.
- Use a build pipeline and immutable asset names with long cache TTLs; invalidate
  the HTML entry point instead of every asset.

## Terraform/OpenTofu

Typical resources: `digitalocean_spaces_bucket`,
`digitalocean_spaces_bucket_policy`, `digitalocean_spaces_bucket_cors_configuration`,
`digitalocean_spaces_bucket_object`, and `digitalocean_cdn`, plus lifecycle
resources supported by the current provider.

- The provider needs Spaces access ID/secret in addition to the DigitalOcean API
  token for bucket operations. Keep both in a secret store.
- Pin the provider and review plans for bucket replacement and policy deletion.
- `force_destroy` can delete objects; use only for disposable environments.
- Do not commit state that contains object content or credentials.
- Import existing buckets before managing them.

## Anti-patterns

- Public write access or `Principal: "*"` on a bucket.
- Access keys in client-side JavaScript, mobile apps, or Git.
- Mixing per-bucket keys and bucket policies on the same bucket.
- Using Spaces as a POSIX filesystem or database.
- No lifecycle rules, leading to abandoned multipart uploads and old versions.
- Treating versioning or lifecycle as a backup.
- Cold Storage used for CDN, static sites, or CORS-dependent assets.
- CDN caching personalized or authenticated responses.
- No replication or restore test for critical data.
- Bucket names with periods used with wildcard TLS.

## Review checklist

- [ ] Bucket purpose, data class, region, owner, and retention are documented.
- [ ] Access keys are scoped, rotated, stored securely, and not in URLs/code.
- [ ] Bucket policy is least privilege; public access is intentional and read-only.
- [ ] CORS allows only required origins, methods, and headers.
- [ ] CDN cache keys, TTLs, invalidation, and CORS behavior are correct.
- [ ] Lifecycle rules cover expiration and incomplete multipart uploads.
- [ ] Versioning is intentional; retention and noncurrent-version costs are known.
- [ ] Critical data is replicated off-bucket/account and restore is tested.
- [ ] Cold Storage use matches its feature limitations.
- [ ] Limits, endpoint region, and provider resource behavior were verified.

## Related guidance

- `references/volumes-nfs.md` for block/shared filesystem comparison.
- `references/security-identity.md` for secret and key management.
- `references/app-platform.md` for application asset storage.
- `cloud-security` and `pwa` for public asset and caching guidance.
