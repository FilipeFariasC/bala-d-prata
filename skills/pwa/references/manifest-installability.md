# Manifest and Installability

## Core fields

| Field | Guidance |
|---|---|
| `id` | Stable app identity; independent of `start_url` query params when possible |
| `name`, `short_name` | Clear, localized where appropriate; `short_name` for home screen |
| `start_url` | Within scope; include UTM only intentionally; stable landing |
| `scope` | Narrowest scope that owns app navigation; default is manifest dir |
| `display` | `standalone`/`minimal-ui`/`browser`; provide fallback behavior |
| `display_override` | Progressive enhancement; validate browser support |
| `background_color`, `theme_color` | Match app shell; avoid jarring launch |
| `icons` | 192x192 and 512x512 PNG minimum; include `purpose: "any maskable"` or separate maskable icon |
| `screenshots` | Helpful for richer install UI; keep current |
| `shortcuts` | Optional; only for stable, valuable destinations |
| `categories`, `description` | Metadata; keep accurate |

## Installability

- Current Chrome install criteria (re-verify): served over HTTPS/localhost, valid manifest with required identity/start_url/display/icon fields, and user engagement signals as applicable. A service worker is not a blanket installability requirement in current criteria, but offline capability still requires SW.
- Do not conflate "installable" with "works offline."
- `beforeinstallprompt`: Chromium enhancement. Prevent default mini-infobar only if you provide a clear install UI. Store event, show button on user intent, call `prompt()`, handle choice.
- `appinstalled`: telemetry only; no PII.

## iOS install path

- No `beforeinstallprompt`. Provide user guidance ("Share > Add to Home Screen").
- Use `apple-touch-icon`, status bar meta tags, and startup images only as needed for targets.
- `display-mode: standalone` media query and `navigator.standalone` for iOS-specific behavior.
- Test installed launch, scope navigation, auth/session, and status bar/safe areas.

## Validation

- Serve manifest with correct MIME (`application/manifest+json`).
- Validate JSON, paths, icon sizes, and scope.
- Check DevTools Application manifest panel and Lighthouse/installability checks.
- Test install on Android Chrome, desktop Chromium, and iOS Safari.
