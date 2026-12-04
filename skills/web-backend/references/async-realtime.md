# Async and Realtime

## Background jobs

- Jobs must be idempotent; retries will happen.
- Retries with exponential backoff + jitter; cap attempts; dead-letter/quarantine poison messages.
- Store enough context to replay safely; avoid embedding secrets in payloads.
- Set timeouts, visibility/lease, and concurrency limits.
- Monitor queue depth, age, failure/retry rate.

## Outbox/inbox

- Use transactional outbox for DB + message consistency where needed.
- Inbox/deduplication for at-least-once delivery.

## WebSockets/SSE

- Authenticate and authorize connections and subscriptions.
- Validate message schemas; enforce size/rate limits.
- Heartbeats, reconnect, backpressure, and cleanup.
- Do not trust client-supplied room/channel IDs without authorization.

## Framework notes

- **NestJS:** RxJS streams, interceptors, WebSocket gateways; handle errors and unsubscribe/complete.
- **Rails:** Active Job (Solid Queue/Sidekiq), Action Cable/Turbo Streams; `perform_later` idempotent; authorize subscriptions.
- **Express:** use queues (BullMQ/etc.) for background work; avoid long-lived in-process state as source of truth.
