# Troubleshooting

Systematic diagnosis for common DigitalOcean failures. Reproduce, gather
evidence, form one hypothesis at a time, and fix the root cause. Do not shotgun
changes or retry identically after two failed attempts.

## Method

1. **Confirm the symptom.** What is broken, for whom, since when, and how often?
2. **Check the change history.** Deploys, DNS, firewall, certificate, database,
   and IaC changes are the usual suspects.
3. **Check platform status.** Look for a regional incident before debugging your
   configuration.
4. **Scope the failure.** One instance, one service, one region, or all traffic?
5. **Follow the path.** DNS -> TCP -> TLS -> load balancer -> app -> dependency.
6. **Collect evidence before changing.** Timestamps, source IP, error text,
   resolver answer, health-check result.
7. **State a hypothesis and test one variable.** Do not restart everything.
8. **Fix the root cause, verify, and add a regression check.**

## Quick triage

| Symptom | First checks |
|---|---|
| Site unreachable | DNS delegation/record, load balancer listener, firewall, backend health |
| 502/503 | health checks, backend port, app crash, TLS mismatch, drain |
| 504/timeout | backend latency, DB pool, NAT, security policy, DNS |
| DB connection refused | trusted sources, VPC path, port, DB running, firewall |
| DB auth/TLS failure | user/password, database name, `sslmode`, CA, IP allowlist |
| Pool timeout | pool size, client pool, long transactions, DB CPU |
| Pod pending | requests vs node capacity, autoscaler, taints, quota |
| ImagePullBackOff | registry auth, region/egress, image/tag, pull secret |
| Node NotReady | node pressure, kubelet, network, disk, platform event |
| App deploy failed | build logs, health check, port, env/secret, resource limits |
| Spaces 403 | key scope, policy/ACL, clock skew, signature, CORS (browser) |
| CDN stale/wrong | cache key, TTL, invalidation, origin headers, CORS |
| NAT egress failure | default route, gateway size, SNAT exhaustion, firewall |
| Certificate pending | DNS validation, CAA, delegation, proxy/CDN interference |

## DNS and edge

- `dig +short <name>` against the authoritative nameserver and a public resolver.
- `dig NS <zone>` and, where available, `dig +trace`.
- Confirm the record type/value and TTL; check negative caching.
- Verify the load balancer hostname/IP and certificate SAN.
- `curl -vI https://<host>` to inspect DNS, connect, TLS, and HTTP status.
- `openssl s_client -connect <host>:443 -servername <host>` for chain/expiry.
- Check CAA records if managed certificate issuance fails.
- For private names, test from the actual VPC workload, not a laptop.

## Load balancer and application

- Check backend health and the exact health-check path/port.
- Verify the app listens on the expected port and interface, not only localhost.
- Inspect 5xx logs and correlate with deploy/scale events.
- Confirm timeouts are longer than legitimate slow requests but not infinite.
- Check drain/termination settings during deploys.
- For sticky sessions, verify cookie domain/path and backend consistency.
- For WebSocket/SSE, check idle timeouts and proxy buffering.

## Managed databases

- Confirm the cluster is online and the maintenance window is not active.
- Verify trusted sources include the client's current private/public IP. App
  Platform egress IPs can change with redeploys; re-check.
- Test TCP reachability before credentials: `nc -vz <host> <port>` where
  available, or a short scripted connect.
- Test TLS separately: `psql "sslmode=verify-full ..."` and inspect the error.
- Verify user, database, and pool names; a pool uses the pool name as the
  database in some connection details.
- Check connection count, pool queue, CPU, and long-running transactions.
- If failover occurred, confirm DNS refresh and application reconnect behavior.
- For dump/migration failures, bypass transaction pooling and use the direct
  cluster endpoint.
- Do not disable TLS verification to test; use the correct CA or `require`
  temporarily with explicit risk acceptance.

## DOKS

- `kubectl get nodes,pods -A -o wide`; look for NotReady, pressure, evictions.
- `kubectl describe pod` for scheduling, image pull, probe, and mount errors.
- `kubectl logs` current and previous container; check crash loops.
- Verify requests/limits, PDBs, taints/tolerations, and node pool capacity.
- Check autoscaler events and maximum bounds; pending pods may be capped.
- For image pulls, verify registry credentials, image digest, and cluster egress.
- For isolated workers, verify NAT Gateway default route, size, and Kubernetes
  version.
- For volume mounts, check PVC/PV status, access mode, and node attachment.
- For ingress, check service annotations, controller logs, and backend endpoints.
- Check control plane reachability and recent upgrades before deep debugging.

## App Platform

- Read build logs first; most deploy failures are build, start command, port, or
  missing env.
- Confirm the service listens on `0.0.0.0` and the configured `http_port`.
- Verify secret scopes: a run-time secret missing at build time is a common
  failure.
- Check health-check path, initial delay, and status code.
- Confirm instance size/count and autoscaling limits; OOM kills look like
  restarts.
- Verify VPC attachment, database trusted sources, and bindable variables.
- Check domain/certificate status and CORS for browser errors.
- Remember local filesystem writes are lost on deploy.

## Spaces and CDN

- Distinguish API errors from browser/CORS errors.
- For 403, check key scope, bucket policy/ACL, request signature, clock skew, and
  whether the key is per-bucket (incompatible with policies).
- For 404, check region endpoint, bucket name, key encoding, and CDN origin path.
- For CORS, inspect preflight `OPTIONS` and response headers; allow the exact
  origin/method/header.
- For stale CDN content, check TTL, cache key, origin headers, and invalidation.
- For upload failures, check object size, multipart part size, and CDN presigned
  URL limits.
- For cold storage, verify the operation is supported (no CDN/static site/CORS).

## NAT and private networking

- Confirm the resource is in the expected VPC/datacenter.
- Check the default route and host routes; a NAT Gateway without a route is not
  used.
- Verify Cloud Firewall rules on both sides; they apply to VPC traffic.
- Test DNS resolution and TCP connect separately.
- Check NAT size, throughput, and connection counts for exhaustion.
- For peering, verify non-overlapping CIDRs, both-side routes, and firewall rules.
- Capture source IP and route evidence before changing rules.

## Escalation

- Open a support ticket with resource IDs, region, timestamps, reproduction
  steps, and evidence. Never include secrets.
- For account-wide or regional incidents, follow the status page and your
  incident process.
- Preserve logs and state before destructive remediation.
- After resolution, add a regression test or alert and update the runbook.

## Anti-patterns

- Restarting everything before collecting evidence.
- Changing DNS, firewall, and app config simultaneously.
- Disabling TLS verification or opening `0.0.0.0/0` to "test".
- Debugging from a laptop when the failure is inside a VPC.
- Ignoring platform status and recent changes.
- Retrying a non-idempotent operation without understanding partial success.
- Closing an incident without a root cause or prevention.

## Review checklist

- [ ] Symptom, scope, timeline, and change history recorded.
- [ ] Platform status checked.
- [ ] Path tested layer by layer with evidence.
- [ ] Only one variable changed per hypothesis.
- [ ] Root cause identified; fix verified; regression check added.
- [ ] Secrets/PII kept out of logs and tickets.
- [ ] Runbook and alerts updated.

## Related guidance

- `incident` for RCA and postmortem structure.
- `references/observability.md` for signals and alerts.
- `references/networking-vpc.md`, `references/managed-databases.md`,
  `references/kubernetes-doks.md`, and `references/app-platform.md` for
  service-specific behavior.
