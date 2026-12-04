# Push and Background Sync

## Push notifications

### Permission and UX

- Request permission only after user action with clear value explanation.
- Handle `default`, `granted`, `denied`. Never block core features on permission.
- Provide in-app notification settings and unsubscribe.

### VAPID and subscriptions

- Generate VAPID key pair. Private key is a secret; store in secret manager/env.
- Client: `registration.pushManager.subscribe({ userVisibleOnly: true, applicationServerKey })`.
- Send subscription to backend; store endpoint, keys, user association, created/updated time, user agent metadata minimally.
- Handle expiration/invalidity: remove on 404/410 responses from push service.

### Payloads and handling

- Keep payload minimal; no secrets, no sensitive PII. Assume payload may be visible on lock screen.
- In SW `push` event: parse safely, show notification, handle missing data.
- `notificationclick`: `event.waitUntil(...)`; focus existing window or open safe URL within scope; validate URL.

### iOS constraints

- Web Push available for installed Home Screen web apps on iOS/iPadOS 16.4+ (re-verify). Not for ordinary Safari tabs.
- Permission UX and delivery behavior differ; test on real devices.

## Background Sync

### One-off sync

- `SyncManager` is Chromium-only. Feature-detect: `'serviceWorker' in navigator && 'SyncManager' in window`.
- On failed write, store request in IndexedDB with idempotency key, timestamp, retry count. Register sync.
- In SW `sync` event, replay queue. Use `event.waitUntil(replay())`.
- If sync unsupported, replay on `online` event, app resume, or explicit user retry.

### Periodic Background Sync

- Chromium-only, installed PWA, permission-dependent, best-effort. Never required for correctness.
- Use for refreshable content (news/feed) not critical transactions.

### Queue design

- Idempotency key per mutation; server must handle duplicates safely.
- Retry with backoff; cap retries; surface permanent failures to user.
- Conflict resolution: last-write-wins only if acceptable; otherwise version/ETag/conflict UI.
- Clear queue items containing personal data on logout.

## Contracts

- Push subscription API: authenticated, CSRF-protected as applicable, idempotent create/delete.
- Sync replay endpoints: accept idempotency keys, return stable error codes, avoid duplicating side effects.
