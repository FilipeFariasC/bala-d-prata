# AWS Serverless

Serverless is an operational model: no servers to patch, but new limits,
concurrency, retry, and cost behaviors to design for.

## Fit

Use Lambda/API Gateway/Step Functions when work is event-driven, spiky, short,
or glue-like and the team wants minimal operations. Prefer containers/EC2 when
you need long-running processes, large local state, specialized runtimes,
predictable high utilization, or full network control.

## Lambda design

- Keep handlers small: validate input, call a domain service, return a typed
  result; move business logic into testable modules.
- Initialize SDK clients and connections outside the handler; reuse across
  invocations where safe.
- Set memory from measured latency/cost, not guesswork; CPU scales with memory.
- Use ephemeral storage only for scratch; never treat it as durable.
- Put functions in a VPC only when they need private resources; then provide
  NAT or endpoints for AWS/internet access.
- Use reserved concurrency to protect downstream systems; provisioned
  concurrency only for latency-critical, predictable traffic.
- Handle graceful shutdown/timeout; emit structured logs with request IDs.

## Invocation and event sources

| Source | Behavior to design |
|---|---|
| synchronous (API Gateway, ALB) | client timeout, throttling, retries at caller |
| asynchronous (S3, SNS, EventBridge) | built-in retries, DLQ/on-failure destination, idempotency |
| SQS | visibility timeout, batch size, partial batch failure, DLQ |
| Kinesis/DynamoDB Streams | shard/partition ordering, iterator age, checkpointing, partial batch |
| scheduled (EventBridge Scheduler) | time zone, retry policy, DLQ, overlap |

- Async retries are not a substitute for idempotency. Use event IDs, conditional
  writes, or a deduplication store.
- Configure DLQ/on-failure destinations and alarm on depth/age.
- For stream sources, stop processing on poison records without blocking the
  shard; use partial batch responses and a quarantine path.

## API Gateway

- HTTP API for low-cost, simple HTTP/proxy; REST API for richer auth, request
  validation, usage plans, API keys, and transformations.
- Authorize with IAM, Cognito/JWT, or a Lambda authorizer; validate JWT
  signature/issuer/audience and cache authorizer results safely.
- Enable throttling at route/stage level; protect expensive routes separately.
- Put WAF in front of public APIs; use custom domains + ACM; enforce TLS.
- Keep integration timeouts/retries explicit; map errors to stable client
  contracts; avoid leaking internal details.
- Use request validation and payload limits; do not accept arbitrary JSON into
  downstream systems without schema checks.

## Step Functions

- Standard workflows for durable, long-running, auditable orchestration;
  Express for high-volume, short-duration work.
- Use Retry with backoff/jitter and Catch for explicit failure paths; avoid
  infinite retry loops.
- Design idempotent activities and task tokens; use execution names for
  deduplication.
- Distributed Map for large S3/object processing; bound concurrency and handle
  partial failures.
- Keep state payloads small; store large artifacts in S3 and pass references.

## EventBridge, SQS, SNS

- EventBridge for routing/filtering, schema registry, archive/replay, and SaaS
  events; define event contracts and versioning.
- SQS standard for scale; FIFO for ordering/dedup with throughput tradeoffs.
  Set visibility timeout relative to consumer duration, retention, and DLQ.
- SNS for fan-out and mobile/webhook delivery; filter policies at the
  subscription; DLQ for failed deliveries.
- EventBridge Pipes for point-to-point integrations with filtering/enrichment;
  keep transformations small and tested.

## Security

- Execution role per function/workflow; least privilege; no shared admin role.
- Secrets from Secrets Manager/SSM at runtime, cached with bounded TTL; never in
  code, env plaintext, or layers.
- Validate/authorize at the edge and again in the function for defense in depth.
- Restrict outbound network access; beware SSRF from user-supplied URLs.
- Set function URLs/auth deliberately; do not expose unauthenticated admin
  operations.

## Observability and cost

- Metrics: invocations, errors, throttles, duration p50/p99, concurrent
  executions, iterator age, DLQ depth.
- Traces: X-Ray/ADOT with correlation IDs across API -> function -> queue -> DB.
- Logs: structured JSON, retention set, no secrets/PII; sample high-volume logs.
- Cost drivers: requests, GB-seconds, provisioned concurrency, API Gateway
  requests, Step Functions state transitions, data transfer, logs.
- Watch recursive loops, retry storms, and chatty per-item calls that multiply
  request cost.

## Failure modes

| Symptom | Check |
|---|---|
| throttles | concurrency limits, downstream quotas, reserved concurrency |
| timeouts | memory/CPU, downstream latency, VPC/NAT, payload size |
| duplicate side effects | missing idempotency, async retries, SQS at-least-once |
| DLQ filling | poison payload, permission, schema change, dependency outage |
| cold-start latency | package size, VPC ENIs, init work, provisioned concurrency |
| high cost at low traffic | over-provisioned memory, provisioned concurrency, log volume |

## Anti-patterns

- Lambda calling Lambda synchronously in a chain.
- Long-running polling or sleep inside a function.
- One function handling unrelated endpoints/events.
- Recursive invocation without a bound.
- Database connection per invocation without pooling/proxy.
- No DLQ, no idempotency, no alarm on errors.
- Secrets in environment variables in plaintext.

## Checklist

- [ ] Workload fits the serverless model and limits.
- [ ] Handlers small, initialized, idempotent, timeout-aware.
- [ ] Concurrency and downstream protection configured.
- [ ] DLQ/on-failure destinations alarmed and redriven.
- [ ] API auth, validation, throttling, WAF, TLS.
- [ ] Step Functions retries/catch/idempotency designed.
- [ ] Secrets from manager; least-privilege roles.
- [ ] Logs/metrics/traces and cost drivers monitored.
