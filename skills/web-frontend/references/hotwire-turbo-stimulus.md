# Hotwire, Turbo, and Stimulus

For Rails/Hotwire frontends. Also load `web-backend/references/rails.md` for server-side Rails behavior.

## Turbo Drive

- Full-page navigation with partial replacement; preserve progressive enhancement.
- Ensure pages work with normal navigation; Turbo enhances UX.
- Manage focus on navigation; announce page changes for screen readers.
- Avoid relying on JS-only initialization without Turbo lifecycle hooks.

## Turbo Frames

- Scope navigation/updates to a frame; keep URLs and back button behavior intentional.
- Provide fallback content and loading states.
- Ensure frame updates maintain heading structure and focus.

## Turbo Streams

- Use for targeted DOM updates after form submits or broadcasts.
- After stream replace/append, manage focus and use `aria-live` where users need notification.
- Do not replace focused elements without moving focus safely.
- Authorize stream subscriptions and targets server-side.

## Stimulus

- Small controllers for behavior; keep state in DOM/values where appropriate.
- Use actions for keyboard/mouse events; ensure keyboard parity.
- Cleanup listeners, timers, observers in `disconnect()`.
- Manage ARIA state (`aria-expanded`, `aria-invalid`, dialog visibility) consistently.

## Forms

- Accessible labels/errors; server returns proper status codes (422 for invalid).
- Preserve input on validation failure; focus first invalid field or error summary.
- Disable submit during in-flight to prevent double submit; re-enable on completion.

## Progressive enhancement

- Core flows should work without JS where reasonable.
- Use Turbo/Stimulus to enhance, not to gate basic access.
