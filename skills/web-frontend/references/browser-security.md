# Browser Security

## XSS

- Avoid raw HTML sinks: `innerHTML`, `outerHTML`, `document.write`, `insertAdjacentHTML`, `v-html`, `{@html}`, `dangerouslySetInnerHTML`, Angular `bypassSecurityTrust*`.
- Prefer text/DOM APIs and framework binding escaping.
- If rich HTML is required, sanitize with a maintained library (e.g., DOMPurify) and strict allowlist.
- Use CSP (nonce/hash); avoid `unsafe-inline` for scripts where possible.
- Trusted Types can reduce DOM XSS risk in supported browsers.

## CSRF

- For cookie-based auth, send CSRF token header/body as backend requires.
- Use `SameSite=Lax` or `Strict` appropriately; `Secure`; `HttpOnly`.
- Never perform state changes on GET.
- Confirm Origin/Referer checks exist server-side (backend owns enforcement).

## Auth and storage

- Prefer `HttpOnly`, `Secure`, `SameSite` cookies for session tokens.
- Do not store access/refresh tokens, secrets, or PII in `localStorage` unless threat model explicitly accepts it.
- Clear sensitive client state on logout; handle 401 globally.

## Navigation and content

- Validate/allowlist redirect URLs; prevent open redirects.
- External links: `rel="noopener noreferrer"` when using `target="_blank"`.
- Use `X-Frame-Options`/CSP `frame-ancestors` (server-set) for clickjacking defense.
- Subresource Integrity (SRI) for third-party scripts/styles where feasible.

## Dependencies and supply chain

- Pin lockfile; audit dependencies; minimize third-party scripts.
- Route deep supply-chain policy to `devsecops`.
