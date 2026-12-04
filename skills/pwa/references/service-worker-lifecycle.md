# Service Worker Lifecycle

## Registration

- Register on secure context. Scope defaults to SW file directory.
- Register after load for baseline apps, or earlier with care for offline-first apps. Handle failure.
- One SW controls clients within scope; avoid overlapping scopes accidentally.

```js
if ("serviceWorker" in navigator) {
  window.addEventListener("load", async () => {
    try {
      const reg = await navigator.serviceWorker.register("/sw.js");
      // monitor updates
    } catch (err) {
      // report, do not block app
    }
  });
}
```

## Install

- Precache only versioned, critical shell assets. Large precaches slow install and consume storage.
- `event.waitUntil(caches.open(VERSION).then(c => c.addAll(CORE)))`.
- If critical precache fails, let install fail; do not activate broken shell.

## Activate

- Delete old versioned caches. Keep only current/compatible versions.
- `clients.claim()` only when safe; it can make existing tabs controlled by new SW with old page JS.
- Navigation preload: enable in activate if used.

## Updates

- Browser checks SW updates on navigation/register/periodic checks (browser heuristics). `update()` can be used carefully.
- New SW becomes waiting while old controls clients. Do not force activation silently.
- Safe pattern: detect `waiting` worker, show "Update available" UI, on user confirm post message `{type:"SKIP_WAITING"}`, then reload once on `controllerchange`.
- Guard reload: track a flag to avoid infinite reload loops.

## Kill switch / rollback

- Keep ability to deploy a no-op SW that clears caches and unregisters/uncontrols as emergency rollback.
- Version caches (`app-shell-v3`, `runtime-v3`).
- Do not serve stale SW script from HTTP cache; set `Cache-Control: no-cache` or short max-age as appropriate for `sw.js`.

## Scope and headers

- `Service-Worker-Allowed` header can widen scope only up to allowed limits; avoid unless necessary.
- Same-origin only. SW cannot be loaded cross-origin.
