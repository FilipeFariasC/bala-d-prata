# Spring Batch and messaging

## Spring Batch

- Use chunk-oriented steps: reader -> processor -> writer with explicit commit interval.
- Jobs must be restartable and idempotent; persist state in the job repository.
- Partitioning/scaling only after measuring bottlenecks; avoid premature parallelism.
- Validate input, count records, handle skips/listeners deliberately, and record rejects.
- Separate job configuration from business logic; test with deterministic fixtures.

## Messaging subframeworks

- Spring Integration: explicit channels, adapters, transformers, routers; keep flows readable and bounded.
- Kafka / AMQP / JMS: explicit serializers, partitions/queues, consumer groups, acknowledgements, DLQ.
- Define ordering and delivery guarantees per channel; do not assume exactly-once unless verified.
- Transactional outbox for reliable publish; inbox/dedupe for consumers.
- Idempotent consumers; retries with backoff/jitter; poison-message handling.

## Reliability

- Timeouts on brokers and clients; bounded listeners/concurrency; backpressure.
- DLQ with alerting and replay procedure; no silent drops.
- Schema evolution for messages/events; versioned payloads and compatibility tests.
- No live third-party brokers in default local tests; use Testcontainers/fakes per `local-first`.

## Security and data

- Authenticated broker connections; scoped credentials from secret manager.
- No secrets/PII in message payloads or logs; redact.
- Data retention and deletion rules for queues/topics and batch artifacts.
