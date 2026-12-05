# Container Registry (DOCR)

Guidance for DigitalOcean Container Registry: image storage, CI integration,
DOKS pulls, retention, and supply-chain controls.

## When to use DOCR

Use DOCR for private OCI images consumed by DOKS, Droplets, or CI in the same
DigitalOcean account and region. Use an external registry when you need
multi-cloud replication, advanced scanning/signing, geo-distribution, or
features DOCR does not provide. State the tradeoff; do not run a private registry
on a Droplet unless that operational burden is justified.

## Registry model

- DOCR is a private, regional registry. Images are addressed as
  `registry.digitalocean.com/<registry-name>/<repository>:<tag>`.
- The registry is tied to a DigitalOcean account/team and region. Keep consumers
  in the same region to avoid cross-region pull latency and transfer cost.
- Plan tiers differ in storage and repository limits. Verify current limits
  before a large migration.
- One registry can hold many repositories and tags; use a naming scheme that
  encodes service and environment.
- Registry credentials are separate from API tokens and Spaces keys. Treat them
  as secrets with their own rotation schedule.

## Authentication and CI

- Authenticate with `doctl registry login` for local use, or the documented
  Docker credential flow in CI.
- Prefer short-lived CI credentials or a dedicated robot/service identity over a
  human's personal token.
- Never echo registry passwords or Docker config files in CI logs.
- Store credentials in the CI secret store; do not bake them into images.
- For DOKS, create an image pull secret or use the supported cluster integration.
  Scope pull credentials to read-only where possible.
- Rotate credentials after team changes or suspected exposure. Removing a user
  does not automatically revoke a copied token.

## Image lifecycle

- Tag immutably in production: use a digest or a unique build ID, not `latest`.
  Mutable tags make rollback and incident diagnosis ambiguous.
- Keep a retention policy for old tags and untagged manifests. Registry storage
  grows silently and costs money.
- Enable garbage collection where available, and verify it does not remove
  images still referenced by running workloads.
- Promote images by digest through environments; rebuild only when necessary.
- Keep build metadata (commit, build ID, SBOM) attached to the image or in an
  external artifact store.
- Do not store secrets in image layers or build history; deleting a file in a
  later layer does not remove it from the image.

## Security and supply chain

- Scan images in CI with a scanner you trust; do not assume DOCR performs
  vulnerability scanning.
- Generate an SBOM and retain it with the release record.
- Sign images and verify signatures at admission where your toolchain supports
  it. Pin the verification policy to trusted identities.
- Use minimal base images, run as non-root, and drop unnecessary capabilities.
- Rebuild regularly to pick up base-image and dependency patches, not only when
  application code changes.
- Restrict who can push to production repositories. A compromised push credential
  can ship malware to every cluster.
- Review pull credentials and cluster image policies after any registry change.

## DOKS integration

- DOKS clusters can pull from DOCR using an image pull secret or the supported
  registry integration.
- Create the secret in the workload namespace; avoid cluster-wide credentials
  when namespace-scoped ones suffice.
- Ensure nodes can reach the registry. Isolated/private clusters need an egress
  path through the NAT Gateway or a registry endpoint that is reachable.
- Pin image digests in pod specs; use `imagePullPolicy: IfNotPresent` or `Always`
  deliberately.
- Monitor image pull failures, authentication errors, and pull latency during
  scaling events.
- Keep a fallback image or cached copy for critical workloads if the registry is
  unavailable; do not assume pulls always succeed.

## Droplets and App Platform

- Droplets authenticate with Docker credentials and pull over the network; use a
  read-only credential and restrict egress where possible.
- App Platform can deploy from a container image. Verify the current supported
  registry integration and authentication flow.
- Do not copy registry credentials onto every host; use a controlled bootstrap
  or instance identity mechanism where available.
- Cache images locally only when the cache can be invalidated and patched.

## Retention, quotas, and cost

- Registry billing depends on plan tier and storage. Deleting tags and running
  garbage collection reduces storage but can break consumers still using them.
- Define retention by environment: production releases longer, preview builds
  shorter.
- Monitor storage growth and repository count; alert before the plan limit.
- Cross-region pulls may incur transfer cost and latency; keep consumers close.
- Deleting a registry is destructive. Confirm no cluster, deployment, or rollback
  path depends on it.

## Terraform/OpenTofu

Typical resources: `digitalocean_container_registry` and
`digitalocean_container_registry_docker_credentials`, plus data sources for
credentials.

- Pin the provider and review plans for registry replacement/deletion.
- Do not write registry passwords to outputs or state if avoidable; mark them
  sensitive and store them in a secret manager.
- Import an existing registry before managing it.
- Keep the registry name and region stable; renaming is usually replacement.

## Anti-patterns

- `latest` tags in production and no digest pinning.
- Registry credentials in Git, Dockerfiles, image layers, or CI logs.
- Personal tokens used by shared automation.
- No retention or garbage collection; unbounded storage growth.
- Assuming the registry scans images when it does not.
- Cluster-wide push credentials used for pulls.
- Private/isolated clusters with no egress path to the registry.
- Deleting old images without checking running workloads and rollback plans.
- One registry shared by production and disposable preview environments without
  access separation.

## Review checklist

- [ ] Registry region matches consumers; cross-region pulls are intentional.
- [ ] Authentication uses scoped, rotatable credentials, not personal tokens.
- [ ] CI does not expose credentials; logs and artifacts are clean.
- [ ] Images are pinned by digest or immutable tag.
- [ ] Scanning, SBOM, signing, and admission policy are defined.
- [ ] DOKS pull secrets are namespace-scoped and monitored.
- [ ] Private/isolated clusters have a registry egress path.
- [ ] Retention and garbage collection are configured and safe.
- [ ] Storage, repository, and cost limits are monitored.
- [ ] Registry deletion has a migration and rollback plan.

## Related guidance

- `references/kubernetes-doks.md` for image pull and admission controls.
- `references/security-identity.md` for token and secret handling.
- `containers` for Dockerfile, image, and registry security.
- `ci-cd-security` for pipeline credential and supply-chain controls.
