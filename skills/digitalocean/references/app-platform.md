# App Platform

Guidance for designing, reviewing, and operating DigitalOcean App Platform.
App Platform builds and runs applications from Git repositories or container
images and manages ingress, TLS, scaling, and underlying hosts.

## When to use App Platform

Use it for HTTP services, static sites, background workers, scheduled or
deploy-triggered jobs, and small teams that value low operational overhead. It
fits stateless applications with external data stores.

Do not use it when you need host access, privileged containers, custom
DaemonSets, persistent local disk, arbitrary protocols, or runtime features the
platform does not expose. Use DOKS or Droplets instead and state the tradeoff.

## App spec anatomy

An app spec is the declarative contract. It contains metadata and one or more
components:

| Component | Serves traffic | Typical use |
|---|---|---|
| `services` | HTTP/HTTP2 | APIs, web apps, gRPC-Web via supported paths |
| `static_sites` | HTTP static | SPAs, docs, marketing sites |
| `workers` | no ingress | queues, background processing |
| `jobs` | no ingress | migrations, deploy hooks, scheduled tasks |
| `functions` | where available | small event-driven functions |

Common fields include `name`, `region`, `source` (Git or image), `build_command`,
`run_command`, `environment_slug`, `instance_size_slug`, `instance_count`, and
component-specific settings.

```yaml
name: example
region: nyc
services:
  - name: api
    instance_size_slug: <verify-current-catalog>
    instance_count: 2
    http_port: 8080
    health_check:
      http_path: /health/ready
    envs:
      - key: DATABASE_URL
        scope: RUN_TIME
        type: SECRET
        value: ${db.DATABASE_URL}
```

Do not copy plan slugs from old examples. Use the current catalog and verify
availability in the target region.

## Builds and deployments

- Git sources support buildpacks or Dockerfiles. Pin the runtime/buildpack
  version where the application depends on it.
- Set `source_dir`, `dockerfile_path`, and `build_command` explicitly for
  monorepos; do not rely on auto-detection for production.
- Build-time and run-time environments are different. A dependency needed only
  at build time should not be exposed at run time.
- Keep builds reproducible: lock dependency files, pin base images by digest,
  and avoid fetching mutable artifacts.
- Deployments replace instances. Local filesystem writes are lost, and the local
  filesystem is size-limited; use Spaces, NFS, or a database for persistence.
- Use jobs for migrations and one-off tasks rather than running them during
  every container start. Make jobs idempotent and safe to retry.
- Configure termination drain time longer than the slowest in-flight request.

## Environment variables and secrets

- `GENERAL` variables are plain text and visible in the spec. `SECRET`
  variables are encrypted and should be used for credentials.
- Scopes: `RUN_TIME`, `BUILD_TIME`, or `RUN_AND_BUILD_TIME`. Grant the minimum
  scope; build logs and build environments are a common leak path.
- Use bindable database variables such as `${db.*}` instead of copying hosts,
  passwords, or public DNS names. The platform injects the correct private
  connection details when VPC access is enabled.
- Do not set `DB_HOST` or similar variables to a literal database name or public
  hostname when a private path is intended.
- Store long-lived secrets in Secrets Manager or an external manager and inject
  references at deploy time. Rotate them with a documented procedure.
- Never commit app specs containing secret values. Keep environment-specific
  values in CI or a secret store.
- Avoid putting secrets in build arguments or image layers; they persist in
  metadata and caches.

## Networking and VPC

App Platform apps in all regions can attach to a VPC network, enabling private
access to Managed Databases, Droplets, and DOKS.

- The VPC must be in the datacenter that maps to the app's region. A mismatch is
  rejected; peer VPCs if resources are in another datacenter.
- Set the app spec `vpc` field to the VPC ID, or enable it in the control panel.
- Database trusted sources must include the app's VPC egress private IP. Find it
  in the app's networking settings or the API `app.vpc.egress_ips` field.
- VPC attachment and dedicated egress IPs are mutually exclusive. Choose private
  VPC connectivity or stable public egress, not both.
- Function components are not supported on the VPC path.
- Connections through the platform-managed NAT gateway can expire when idle.
  Configure client timeouts and connection pool recycling; do not assume
  long-idle connections remain usable.
- Ingress is public by default. Use ingress rules, authentication at the app or
  edge, and rate limiting where needed; the VPC does not protect public routes.

## Ingress, routes, and CORS

- Define explicit ingress rules: match path/authority, target component, and
  path rewrite or prefix preservation.
- Avoid overlapping paths with ambiguous precedence. Test routing for `/`,
  `/api`, and static assets.
- CORS belongs in the app spec or application, not in ad-hoc proxy changes.
  Allow only required origins, methods, and headers; avoid `*` with credentials.
- Redirect HTTP to HTTPS and define canonical hosts. Avoid duplicate content and
  cookie-domain mistakes across custom domains.
- Managed certificates cover configured domains; wildcard behavior depends on
  DNS and domain setup. Verify custom domains before launch.
- Preserve client IP and protocol only through trusted hops; do not trust
  forwarded headers from arbitrary clients.

## Health checks and scaling

- Point health checks at a readiness endpoint that verifies critical
  dependencies or reports degraded state intentionally. Do not make liveness
  depend on a flaky downstream unless restarting actually helps.
- Tune initial delay, period, timeout, and success/failure thresholds to the
  application's real startup and recovery time.
- Autoscaling supports CPU, requests per second, and request duration metrics;
  CPU-based autoscaling requires a dedicated CPU plan. Combine metrics only when
  each reflects a real bottleneck.
- Set minimum instances for availability and maximum instances for cost and
  dependency protection. A maximum that exceeds database capacity is unsafe.
- Scale on the constraint: CPU-bound services scale on CPU, I/O-bound services
  may scale on request duration, and queue workers need a queue-depth signal
  from the application.
- Verify that new instances can start without a warm local cache and that they
  do not stampede the database on boot.

## Instance sizing and limits

- Instance sizes trade CPU, memory, and cost. Shared CPU is suitable for bursty,
  low-duty-cycle services; dedicated CPU is appropriate for sustained load and
  CPU-based autoscaling.
- Size from measurements and load tests, not from the smallest plan that boots.
- Memory pressure can cause restarts that look like application bugs; alert on
  restarts and memory usage.
- Instance count has a platform maximum; beyond it, increase instance size or
  redesign. Confirm current limits.
- Local disk is ephemeral and limited; filling it marks the container unhealthy.
- Build and deploy concurrency, component counts, and domain limits are
  platform-controlled. Check current limits before a large migration.

## Workers, jobs, and functions

- Workers have no ingress; expose health and progress through metrics or a
  separate admin service.
- Jobs should be idempotent, bounded, and observable. A failed migration must
  not leave the schema half-applied without a recovery plan.
- Scheduled jobs need overlap protection and a dead-letter path.
- Functions are suitable for small, short-lived handlers where available; they
  have runtime, dependency, and networking constraints. Do not assume the same
  behavior as services.

## Observability and operations

- Ship application logs to a durable destination; platform logs are for
  diagnosis, not long-term retention.
- Emit structured logs with request IDs, latency, status, and dependency
  outcomes. Never log secrets, tokens, or personal data.
- Track request rate, error rate, duration, instance count, restarts, and
  database pool saturation.
- Alert on health check failures, deploy failures, autoscale maximums, and
  certificate/domain problems.
- Keep a rollback path: previous image or commit, database migration reversal,
  and a tested redeploy procedure.
- Use separate apps or environments for production and non-production.

## Terraform/OpenTofu

Use `digitalocean_app` with a `spec` block. Keep the spec in version control,
pin the provider, and pass environment-specific values as variables.

- Do not put secret values in the spec; reference secret stores or CI-provided
  variables with appropriate sensitivity.
- Review plans for component replacement, instance size changes, and route
  changes that can cause downtime.
- Import an existing app before managing it, and avoid recreating domains and
  certificates accidentally.

## Anti-patterns

- Persistent uploads or sessions stored on the local filesystem.
- Secrets in `GENERAL` variables, build args, or committed specs.
- Public database hostnames used from an app that could use VPC access.
- VPC attachment plus dedicated egress IPs expected to work together.
- Health checks that hit `/` and always return 200 regardless of dependencies.
- Autoscaling to a maximum the database cannot absorb.
- One instance in production with no readiness or drain configuration.
- Running schema migrations on every container start.
- Assuming functions, workers, and services share identical networking.
- Ignoring platform limits until a migration fails.

## Review checklist

- [ ] Component types and count match the workload; no unnecessary services.
- [ ] Build is reproducible and does not depend on mutable tags.
- [ ] Secrets are `SECRET`, minimally scoped, and not in source or logs.
- [ ] Bindable database variables and VPC egress are configured correctly.
- [ ] Ingress routes, domains, TLS, redirects, and CORS are intentional.
- [ ] Health checks test readiness and thresholds fit startup behavior.
- [ ] Autoscaling metrics, minimums, maximums, and database capacity align.
- [ ] Local disk is not used for durable state; persistence has an owner.
- [ ] Logs, metrics, alerts, and rollback are in place.
- [ ] Current regional and platform limits were verified.

## Related guidance

- `references/networking-vpc.md` for VPC peering, trusted sources, and egress.
- `references/managed-databases.md` for connection pools and TLS.
- `references/spaces-object-storage.md` for persistent assets.
- `web-backend`, `web-frontend`, and `cloud-security` for application controls.
