---
name: pwa
description: "Acts as a senior Progressive Web App developer. Use when building, reviewing, or hardening PWAs: Web App Manifest and installability, service worker caching strategies, offline fallbacks, update lifecycle safety, push notifications, background sync, and iOS-specific constraints. Produces production-ready patterns and catches the failure modes that ship silently."
---

# Progressive Web Apps

Senior guidance for building, reviewing, and hardening PWAs. This skill complements repository rules; it does not replace them. Apply `core-design-values`, `engineering-practices`, `quality-assurance`, `local-first`, and `docs`.

## Operating contract

1. **Detect the stack before advising.** Identify framework/build tool, SSR/SPA mode, existing manifest/service worker, hosting/CDN, browser targets, push/sync requirements, and real-device test capability. `web-frontend/scripts/detect-frontend-stack.sh` can help.
2. **Define the offline product contract.** Decide what must work offline, what can be stale, what can be queued, and what must fail clearly. Offline is a product decision, not only a cache strategy.
3. **Feature-detect and progressive-enhance.** Do not UA-sniff. Check `serviceWorker`, `PushManager`, `Notification`, `SyncManager`, `PeriodicSyncManager`, `BeforeInstallPromptEvent`/install flow, storage APIs.
4. **Treat service workers as a persistent attack surface.** Scope, caching, update, and offline behavior must be secure, observable, and rollback-safe.
5. **Verify the update path.** Test fresh install, update from previous version, offline, quota eviction, logout, and iOS behavior. Record evidence.
6. **Route deep policy.** Use `web-frontend` for a11y/CWV/browser security/testing; `web-backend` for headers, SSR, API contracts, auth, and push endpoints; `devsecops`/`cloud-security` for secrets, infra, and privacy controls.

## Compatibility with web-frontend/web-backend

- Reuse, do not duplicate:
  - `web-frontend/references/performance-core-web-vitals.md` for budgets and CWV measurement.
  - `web-frontend/references/browser-security.md` for XSS/CSP/cookies/storage rules.
  - `web-frontend/references/testing-playwright.md` for Playwright patterns.
  - `web-frontend/references/semantic-html-accessibility.md` for accessible install/update UI.
  - `web-backend/references/security.md` for headers, CORS, secrets, auth.
  - `web-backend/references/ssr-templates.md` for app shell, HTML delivery, CSP nonces.
  - `web-backend/references/performance.md` for HTTP caching and compression.
  - `web-backend/references/http-api-design.md` for push subscription and sync endpoint contracts.
- PWA-specific additions: SW scope/lifecycle, Cache API/runtime caching, installability, update UX, push payloads, background sync queues, offline storage, iOS constraints.

## When a PWA fits

- **Good fit:** installable web app, unreliable network, repeat-use workflows, cross-platform reach, push/sync where supported.
- **Poor fit:** one-off content site with no offline/install value, deep OS integration requiring native APIs, or when normal web delivery is simpler.
- State tradeoffs: installability is not a substitute for offline correctness; service workers add update/cache complexity.

## Support gate

Feature-detect. Snapshot (Dec 2026; re-verify before relying on versions):

| Capability | Snapshot | Guidance |
|---|---|---|
| Service Worker | Chrome 45+, Firefox 44+, Safari 11.1+ / iOS 11.3+ | HTTPS required; localhost exception |
| Web App Manifest | Broad; Chrome install criteria documented | Installability != offline; validate manifest |
| `beforeinstallprompt` | Chromium only | Enhancement; provide manual/iOS install guidance |
| Push API | Chrome 50+, Firefox 44+, Safari 16+ desktop; iOS 16.4+ installed PWA (partial) | Permission after user gesture; iOS installed-only |
| Notifications | Broad; iOS 16.4+ installed PWA (partial) | Never prompt on first load |
| Background Sync | Chromium only; no Safari/Firefox | Foreground retry fallback is mandatory |
| Periodic Background Sync | Chromium, installed + permission, best-effort | Never rely on for correctness |
| Navigation Preload | Chromium/Firefox/Safari support varies | Feature-detect; improves SW startup navigation |
| Storage persistence | `estimate()`/`persist()` vary; iOS eviction restrictive | Treat caches/queues as evictable |

## Manifest and installability

- Required for good install UX: `name`/`short_name`, `start_url`, `scope`, `display`, icons (192/512, maskable), `theme_color`/`background_color`.
- Use `id` to stabilize app identity. Keep `start_url` within scope and navigable.
- `display: standalone`/`minimal-ui` as appropriate; provide browser fallback.
- `beforeinstallprompt`: capture, defer UI, prompt after user intent. `appinstalled` for telemetry only, no PII.
- iOS: no `beforeinstallprompt`; users install via Share/Add to Home Screen; Apple touch icons/meta tags still matter depending on targets. Details: `references/manifest-installability.md`.

## Service worker lifecycle

- Register after page load or when feature is needed; handle registration failure.
- `install`: precache versioned core assets only; fail install on critical precache failure.
- `activate`: clean old versioned caches; claim clients only when safe.
- `skipWaiting`/`clients.claim` can create mixed-version pages. Prefer update prompt, then reload once; guard against reload loops.
- Use explicit cache versioning and rollback/kill-switch strategy.
- `Service-Worker-Allowed` only when intentionally widening scope; default to SW file location scope.
- Details: `references/service-worker-lifecycle.md`.

## Caching and offline

- Choose by resource type: precache app shell, stale-while-revalidate for static assets, network-first for navigations/API when freshness matters, cache-first only for immutable versioned assets.
- Never cache authenticated, personalized, or sensitive responses by default. Vary by auth/cookie carefully; clear caches on logout.
- Provide an offline fallback page/response for navigations; be explicit for API failures.
- Limit cache size/age; purge old entries; handle quota eviction.
- Do not precache too much: startup/install cost hurts CWV and mobile data.
- Details: `references/caching-offline.md`.

## Push notifications

- Ask permission only after user intent and explained value. Never prompt on first load.
- VAPID keys: private key server-side secret; public key safe for client subscription.
- Subscription lifecycle: create, store, rotate, delete expired/invalid endpoints (404/410).
- Payloads: minimal, no secrets/PII; treat as sensitive. Encrypt via Web Push protocol; validate on client.
- `notificationclick`: focus existing client or open controlled URL; validate target origin/path.
- iOS: Web Push for installed Home Screen web apps (iOS 16.4+, subject to constraints); test on real devices.
- Details: `references/push-background-sync.md`.

## Background sync

- One-off Background Sync is Chromium-only; Periodic Background Sync is Chromium-only and best-effort. Always provide foreground/manual retry fallback.
- Queue writes in IndexedDB with idempotency keys; replay safely; handle conflicts and permanent failures.
- Do not assume sync fires promptly or at all. Show sync state to user.
- On logout, clear queued personal data. Details: `references/push-background-sync.md`.

## Security and privacy

- HTTPS everywhere; SW only on secure contexts.
- CSP: constrain scripts/workers/connect/fetch as applicable. SW scripts are powerful; avoid importing remote untrusted scripts.
- No secrets in manifest, SW, caches, IndexedDB queues, or push payloads.
- Cache poisoning: cache only trusted responses; validate content type/status; avoid caching opaque responses blindly.
- Auth/logout: clear sensitive caches and queues; consider `Clear-Site-Data` where appropriate.
- Push/subscription data is personal data; apply minimization, retention, consent, and deletion.
- Details: `references/testing-security-anti-patterns.md` and `web-frontend/references/browser-security.md`.

## Performance

- Precache budget: only critical shell/assets. Measure install time and storage.
- SW startup: navigation preload, avoid heavy synchronous work in fetch handler.
- Avoid cache-first for HTML unless you have a robust update strategy.
- Measure CWV impact: app shell should not cause CLS; update prompts should not harm INP/LCP.
- Details: `references/caching-offline.md` and `web-frontend/references/performance-core-web-vitals.md`.

## Testing and observability

- Test matrix: install, offline, update, stale cache, quota eviction, logout cache clear, push permission/subscription/click, sync replay/conflict, iOS Add to Home Screen.
- Test update from previous SW version; this catches mixed-version bugs.
- Use Playwright/service worker tooling where possible; validate on real iOS devices for push/install/storage behavior.
- Observe: SW registration/update failures, cache hit/miss, sync queue depth, push delivery/subscription churn, install conversion. No PII.
- Details: `references/testing-security-anti-patterns.md`.

## Review checklist

- [ ] Manifest valid: id/name/start_url/scope/display/icons/theme.
- [ ] Installability and iOS manual install path verified.
- [ ] SW scope, versioning, update UX, and kill-switch safe.
- [ ] Cache strategies match resource type; no sensitive data cached.
- [ ] Offline fallback exists for navigations; API failures handled.
- [ ] Push permission is intent-driven; payloads minimal; subscriptions cleaned up.
- [ ] Background sync has foreground fallback and idempotent queue.
- [ ] Logout clears caches/queues; security headers/CSP reviewed.
- [ ] CWV and storage budgets measured.
- [ ] Fresh install, update-from-previous, offline, and iOS tested.

## References

- `references/manifest-installability.md`
- `references/service-worker-lifecycle.md`
- `references/caching-offline.md`
- `references/push-background-sync.md`
- `references/ios-constraints.md`
- `references/testing-security-anti-patterns.md`

## Related skills

- `web-frontend` for browser UI, a11y, CWV, security, and Playwright.
- `web-backend` for SSR, headers, auth, API contracts, and push endpoints.
- `web-components` for install/update UI implemented as components.
- `devsecops` and `cloud-security` for secrets, privacy, deployment, and infrastructure.
- `testing` for acceptance criteria and test-level selection.
- `documentation` for runbooks, update/rollback docs, and API docs.
