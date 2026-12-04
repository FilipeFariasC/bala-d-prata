# Testing, Security, and Anti-Patterns

## Test matrix

| Case | What to verify |
|---|---|
| Fresh install | Manifest, icons, install flow, SW registration, first offline load |
| Update from previous version | New SW installs, waiting state, update prompt, reload once, no mixed-version break |
| Offline navigation | Offline fallback page, no broken shell, clear messaging |
| Offline API/mutation | Failure handled or queued; no silent data loss |
| Cache clear/logout | Sensitive caches/queues removed; re-auth required |
| Push | Permission intent, subscribe/unsubscribe, display, click routing, expired endpoint cleanup |
| Background sync | Queue, replay, idempotency, conflict, unsupported-browser fallback |
| Storage eviction | App recovers; critical data not assumed persistent |
| iOS | Add to Home Screen, standalone, push installed-only, no background sync, safe areas |

## Playwright / tooling notes

- Test service worker behavior with browser context support and explicit waits; assert visible outcomes, not implementation timing.
- Use offline emulation/network routing for deterministic tests.
- Test update by serving new SW/assets in controlled environment.
- Real-device testing required for iOS install/push/storage quirks.

## Security checks

- SW served over HTTPS with safe cache headers.
- No secrets in manifest/SW/cache/IndexedDB/push payloads.
- Cache only safe responses; validate status/content type.
- CSP reviewed for scripts, workers, connect, images.
- Logout clears sensitive data; auth responses not cached.
- Push endpoints authenticated and rate-limited.

## Anti-patterns

| Anti-pattern | Why it hurts | Fix |
|---|---|---|
| Blind `skipWaiting()` + `clients.claim()` | Mixed old/new JS and assets | User-prompted update, controlled reload |
| Precache everything | Slow install, storage pressure, stale risk | Budget critical shell; runtime cache rest |
| Cache-first HTML without update strategy | Users stuck on old app | Network-first/SWR + update flow |
| Caching authenticated responses | Data leak on shared device/logout | Network-only or carefully keyed + clear on logout |
| Push permission on page load | Low trust, high denial | Request after user intent with value explanation |
| Background sync as only path | Unsupported browsers lose writes | Foreground retry/fallback |
| No idempotency on sync replay | Duplicate orders/messages | Idempotency keys and server dedupe |
| Treating iOS like Android | Install/push/sync/storage surprises | Real-device iOS test matrix |
| No kill switch for bad SW | Broken app stuck offline | No-op recovery SW and cache versioning |
