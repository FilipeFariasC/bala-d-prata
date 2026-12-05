# Load Balancers and DNS Integration

Guidance for DigitalOcean regional and global load balancers and their DNS
integration. For authoritative DNS record management, see `references/dns.md`.

## Regional versus global

| Type | Scope | Use when | Watch |
|---|---|---|---|
| Regional load balancer | one region, redundant within it | most single-region services | region outage is still an outage |
| Global load balancer | routes across regional backends | multi-region failover | data replication, health, cost |

- A regional load balancer removes a single Droplet/node as a single point of
  failure. It does not make the application multi-region.
- A global load balancer improves latency and failover only if the backends are
  healthy, replicated, and consistent enough for the traffic they receive.
- Do not add global load balancing to a single-region database; the data tier
  remains the constraint.

## Listener and protocol design

- Choose HTTP/HTTPS for L7 features (host/path routing, headers, redirects,
  cookies) and TCP for non-HTTP protocols or pass-through.
- Terminate TLS at the load balancer for managed certificates and simpler
  backends, or pass through when end-to-end encryption is required. Document
  where TLS terminates and who owns the certificate.
- Redirect HTTP to HTTPS at the edge and avoid serving mixed content.
- Configure supported cipher/TLS policy and certificate rotation; monitor
  expiry.
- Preserve client protocol and address through trusted proxy headers only.
  Reject or overwrite client-supplied forwarding headers at the edge.
- Set idle, connect, and response timeouts that match the application and its
  slowest legitimate request.
- Enable connection draining or configure application drain so deploys and
  scale-in do not drop in-flight requests.

## Health checks

Health checks are the contract between the load balancer and the application.

- Use a dedicated readiness endpoint that checks critical dependencies and
  reports failure when the instance cannot serve traffic.
- Do not use `/` if it returns 200 from a process that cannot reach the database.
- Tune interval, timeout, healthy threshold, and unhealthy threshold to real
  startup and recovery behavior. Too aggressive causes flapping; too slow
  extends outages.
- Ensure health checks are cheap, unauthenticated only on a private/restricted
  path if possible, and do not leak data.
- Test the behavior when a dependency is down: does the instance leave rotation,
  or does it keep serving errors?
- For DOKS, health checks can be configured through service annotations or the
  ingress controller; keep them consistent with pod readiness probes.

## Traffic distribution and sessions

- Use the supported algorithm that matches the workload (for example, round
  robin or least connections). Do not assume persistence without configuring it.
- Sticky sessions via cookies are useful for legacy stateful apps but concentrate
  load and complicate failover. Prefer stateless services with external session
  storage.
- Set cookie security attributes and scope when sticky sessions are required.
- Weight backends only when you have a deliberate canary or capacity asymmetry.
- Ensure all backends are homogeneous enough for the algorithm; one slow node
  can dominate latency.
- Scale backend capacity before increasing load balancer size; the load balancer
  is not a compute resource.

## TLS and certificates

- Prefer managed certificates for domains hosted on DigitalOcean DNS; they
  simplify issuance and renewal.
- Custom certificates are appropriate for wildcard, EV, or externally managed
  PKI requirements. Automate renewal and alert before expiry.
- DNS validation requires the domain to point at the right place; a certificate
  stuck in validation is usually a DNS or delegation problem.
- Do not disable TLS verification between the load balancer and backends unless
  the network path is truly trusted and the risk is accepted.
- Configure HSTS only after all subdomains are HTTPS-ready; it is hard to undo.
- Keep private keys in a secret manager, not in Terraform variables or Git.

## DNS integration

- When the domain is managed by DigitalOcean, the load balancer can create or
  update the DNS record. Keep the record and load balancer lifecycle aligned to
  avoid dangling DNS after deletion.
- Use A/AAAA records for apex hosts unless the provider's alias/flattening
  behavior is explicitly verified. Do not create an apex CNAME by habit.
- Point the record at the load balancer hostname or reserved IP as documented;
  avoid pointing at ephemeral backend IPs.
- Lower TTLs before a planned cutover, then restore a normal TTL after
  verification. Respect negative caching.
- For global load balancers, verify how health checks and DNS TTL affect failover
  time; DNS failover is not instantaneous.
- Keep certificate validation records and CAA records consistent with the
  certificate authority in use.

## Observability

- Monitor request rate, 4xx/5xx rate, latency percentiles, active connections,
  unhealthy backends, and TLS expiry.
- Alert on backend health changes, a sustained 5xx increase, and capacity
  saturation.
- Keep access logs where the platform supports them; redact sensitive query
  parameters and headers.
- Correlate load balancer metrics with application and database metrics before
  scaling or changing health checks.
- Test failover by removing a backend or failing a health check in a controlled
  environment.

## Terraform/OpenTofu

Typical resources: `digitalocean_loadbalancer`, `digitalocean_domain`,
`digitalocean_record`, and certificate resources supported by the provider.

- Pin the provider and review plans for listener, backend, and certificate
  replacement.
- Do not manage the same DNS record both manually and in IaC.
- Use variables for environment-specific hostnames and certificate names.
- Import existing load balancers and records before managing them.
- Keep health check paths and backend ports in one module contract.

## Anti-patterns

- A load balancer in front of one backend, described as highly available.
- Health checks that always pass because they only test process liveness.
- Sticky sessions hiding a stateful design that cannot fail over.
- Public HTTP with no redirect, or TLS terminated with an unverified backend.
- DNS pointing at backend IPs instead of the load balancer.
- Low TTLs left in place forever "just in case".
- Certificate expiry with no alert.
- Global load balancing over an unreplicated database.
- Load balancer changes made outside IaC.

## Review checklist

- [ ] Regional/global choice matches the availability and latency requirement.
- [ ] Listener protocols, TLS termination, redirects, and timeouts are explicit.
- [ ] Health checks reflect readiness and thresholds fit startup/recovery.
- [ ] Session persistence is intentional and secure.
- [ ] Certificates are managed, renewable, monitored, and not in Git.
- [ ] DNS records, TTLs, apex behavior, and CAA are correct.
- [ ] Backend capacity and drain behavior handle deploys and scale-in.
- [ ] Metrics, logs, and alerts cover errors, latency, and unhealthy backends.
- [ ] Failover has been tested, including DNS propagation behavior.

## Related guidance

- `references/dns.md` for zones, records, and cutovers.
- `references/networking-vpc.md` for backend private connectivity.
- `references/kubernetes-doks.md` for service/ingress load balancers.
- `network/references/load-balancing.md` for provider-neutral L4/L7 design.
