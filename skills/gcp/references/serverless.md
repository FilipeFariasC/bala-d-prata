# GCP Serverless

Serverless shifts operational work to the platform but not design responsibility:
identity, idempotency, concurrency, timeouts, retries, and cost still belong to
the application. Verify current runtime support and limits in Google Cloud docs.

## Cloud Run

- **Services** handle requests; **jobs** run to completion. Do not use a service
  for long batch work or a job for request/response APIs.
- Build stateless containers; write only to external storage; handle SIGTERM and
  in-flight requests during shutdown.
- Set concurrency to match CPU/memory and downstream capacity; cap max instances
  to protect dependencies and cost; use min instances only when latency justifies
  idle cost.
- CPU allocation: request-based for bursty request work; instance-based when
  background/CPU outside requests is required (verify billing behavior).
- Use startup CPU boost for slow initialization; reduce cold starts with smaller
  images, lazy initialization, and min instances.
- Revisions are immutable; use traffic splitting for canary/gradual rollout and
  roll back by shifting traffic.
- Ingress: public (`all`), internal, or internal-and-cloud-load-balancing; pair
  with Cloud Armor at the external LB. IAM invoker (`roles/run.invoker`) for
  private services; avoid `allUsers` unless intentionally public.
- Networking: Direct VPC egress where supported; otherwise Serverless VPC Access
  connectors. Choose private-ranges-only vs all-traffic egress deliberately.
- Secrets: mount from Secret Manager or inject at runtime; never bake into
  images. Use a dedicated runtime service account with least privilege.
- Persistence: Cloud Storage/NFS/Secret volumes; no local state across instances.
- Probes: startup/liveness where supported; health endpoints should reflect
  dependency readiness without causing cascading restarts.

## Cloud Run functions / Cloud Functions

- Cloud Run functions is the current branding for functions on Cloud Run;
  Cloud Functions 1st/2nd gen remain relevant in existing estates. Verify
  generation/runtime support before choosing.
- 2nd gen is built on Cloud Run/Eventarc and gives more control over concurrency,
  traffic, and eventing; 1st gen has legacy constraints.
- Design for at-least-once event delivery: idempotency keys, deduplication,
  transactional writes, or upserts.
- Configure timeout, memory, concurrency, min instances, retries, and dead-letter
  handling explicitly; do not rely on defaults for production.
- HTTP functions: authenticate callers (IAP/IAM/OIDC), validate input, limit
  payloads, and return safe errors. Event functions: validate event schema and
  ignore duplicates.
- Runtime lifecycle: initialize clients outside the handler, reuse connections,
  and avoid work after the response.

## Eventarc

- Routes events from Google Cloud sources (Audit Logs, Cloud Storage, Pub/Sub,
  and others) to Cloud Run, GKE, or Workflows; filters reduce volume and cost.
- Use trigger conditions carefully; broad Audit Log triggers can create loops and
  high cost. Exclude the service's own writes where appropriate.
- Configure retries and dead-letter handling; event delivery is at-least-once.
  Make handlers idempotent and log event IDs.
- Authenticate push destinations with OIDC/OAuth service accounts.
- Eventarc is routing, not durable business state; use Pub/Sub for buffering and
  replay.

## Cloud Tasks

- Queues for deferred HTTP work with rate, concurrency, retry, and max-attempt
  controls; suitable for per-item background jobs and throttled integrations.
- Target Cloud Run/HTTP endpoints with OIDC/OAuth tokens; verify audience and
  service account on the receiver.
- Make tasks idempotent; use task names/dedup keys where appropriate; handle
  permanent failures with a dead-letter path.
- Not for broadcast fan-out (Pub/Sub) or long multi-step orchestration
  (Workflows).

## Workflows and Scheduler

- Workflows: YAML/JSON steps, connectors, retries, error branches, parallel
  steps, subworkflows, and callbacks. Keep payloads small and steps idempotent;
  use compensation for partial failure.
- Scheduler: cron with timezone, retry policy, and OIDC/OAuth authentication to
  HTTP targets or Workflows. Alert on missed/failed jobs.
- Avoid embedding business logic in workflow YAML; call services with clear
  contracts and test the workflow definition.

## Security

- Dedicated runtime service accounts; least privilege; no default compute SA.
- Ingress private/internal by default; public only through an authenticated edge
  (Cloud Armor/IAP/API gateway) with rate limits.
- Validate/authenticate every request; do not trust headers added by proxies
  unless the path is controlled.
- Store secrets in Secret Manager; rotate; never log tokens, PII, or full event
  payloads.
- Use VPC-SC/private egress for sensitive services; restrict outbound internet.
- Scan images/functions dependencies; use Binary Authorization where supported.

## Observability and cost

- Structured logs with request/trace IDs; Cloud Trace/Error Reporting; metrics
  for latency, errors, concurrency, instance count, and throttling.
- Alert on 5xx/latency SLO burn, max-instance saturation, queue backlog, retries,
  and dead-letter growth.
- Cost drivers: request count, vCPU/memory-seconds, min instances, concurrency,
  egress, logs, and build storage. Cap max instances and retention; review idle
  min instances and over-provisioned memory.
- Load test with realistic concurrency and cold starts; watch downstream
  connection pools and quotas.

## Failure modes

- 403 from invoker IAM/audience mismatch; 429 from concurrency/quota; 503 from
  no capacity or downstream; 504 from timeout.
- Cold-start latency from large images, heavy init, or VPC connector setup.
- Event loops from broad Eventarc filters; duplicate side effects from retries.
- Connection exhaustion from per-instance pools scaled too high.
- Egress failures from missing VPC route/NAT/PSC/DNS.
- Background work lost after response; in-memory state lost on scale-in.

## Anti-patterns

- Public `allUsers` invoker on internal services.
- No max instances, unbounded concurrency, or no downstream backpressure.
- Long-running batch in a request service; background threads after response.
- Secrets in environment variables baked into images or committed YAML.
- Retrying non-idempotent writes; no dead-letter path.
- Using Eventarc/Pub/Sub as a database or Workflows for heavy data processing.
- Ignoring cold starts in latency SLOs and load tests.

## Review checklist

- [ ] Service/job/function choice matches request vs batch semantics.
- [ ] Concurrency, min/max instances, CPU, memory, and timeout justified.
- [ ] Invoker IAM/ingress/edge auth correct; no unintended public access.
- [ ] VPC egress, NAT/PSC/DNS, and private API access validated.
- [ ] Secrets from Secret Manager; runtime SA least privilege.
- [ ] Idempotency, retries, DLQ, and event schema validation implemented.
- [ ] Graceful shutdown and no post-response work.
- [ ] Logs/metrics/traces/SLO alerts and cost caps configured.
- [ ] Cold starts and downstream quotas load-tested.
