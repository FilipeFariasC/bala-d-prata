# Caching and Offline

## Strategy selection

| Resource | Strategy | Notes |
|---|---|---|
| Versioned static assets (`app.abc123.js`) | Cache-first | Immutable; long TTL |
| App shell / HTML navigation | Network-first or SWR with update flow | Avoid stale HTML with old JS |
| API reads, freshness important | Network-first + offline fallback | Clear stale/auth risks |
| API reads, stale ok | Stale-while-revalidate | Show freshness indicator |
| Auth/personalized/sensitive | Network-only (default) | Do not cache unless explicitly safe |
| Images/media | Stale-while-revalidate with limits | Cap size/count/age |

## Precache

- Only critical app shell and offline page. Budget strictly.
- Use build manifest with hashed filenames. Do not hand-maintain volatile lists.
- Precache failure should be visible in build/test.

## Runtime caching

- Name caches by version. Purge on activate.
- Cap entries (`maxEntries`) and age (`maxAgeSeconds`) where using Workbox or custom logic.
- Check `response.ok`/status; avoid caching error responses unless intentional.
- Opaque responses: be cautious; they inflate quota and cannot be inspected.

## Offline fallback

- Navigation: return cached page or offline fallback page. Keep fallback accessible and lightweight.
- API/mutations: return clear error or queue if background sync/fallback is designed. Never silently drop writes.
- Show user state: offline, stale, queued, synced.

## Storage and eviction

- Storage is best-effort and evictable by browser. iOS is especially aggressive.
- Use `navigator.storage.estimate()` to observe. `persist()` is a hint, not a guarantee.
- Keep queues small; store minimal data; clean up after replay/logout.

## Auth and sensitive data

- Never cache authenticated responses in shared caches without careful keying and logout clearing.
- Clear caches/IndexedDB on logout. Consider `Clear-Site-Data: "cache", "storage"` on logout endpoint where compatible.
- Do not cache CSRF tokens, session tokens, or personal data unnecessarily.
