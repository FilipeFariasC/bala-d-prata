# Anti-Patterns

| Anti-pattern | Why it hurts | Fix | Detection |
|---|---|---|---|
| Work in constructor beyond shadow/state setup | Attributes/children unavailable; breaks `createElement`/upgrade | Move DOM/listener work to `connectedCallback` | Review constructor; test `document.createElement` |
| `innerHTML` with untrusted content | XSS; shadow DOM is not a security boundary | DOM APIs, templates, or maintained sanitizer | Grep for `innerHTML`, `insertAdjacentHTML` |
| Reaching into another component's shadow root | Breaks encapsulation; brittle | Use attrs/props/events/parts/custom properties | Grep for `shadowRoot.querySelector` across components |
| `closed` shadow root for security | JS can still access; false confidence | Treat as encapsulation choice, not security; use `open` by default | Grep for `mode: "closed"` |
| `:host-context()` for critical theming | Unsupported in Firefox/Safari | Use custom properties, attributes, or class on host | Grep for `:host-context` |
| Customized built-ins (`is=`) | Unsupported in Safari | Use autonomous custom elements | Grep for `extends`, `is=` |
| IDREF ARIA across shadow roots | Labels/descriptions break | Keep IDs in same root; use `ElementInternals`/ARIA properties | Manual a11y test; code review |
| `composed: true` on all events | Leaks internal events across boundaries | Use `composed: true` only for public contract events | Review event dispatch |
| No listener cleanup | Memory leaks, duplicate handlers on reconnect | Remove listeners/observers/timers in `disconnectedCallback` | Reconnect tests; heap/profile |
| Syncing every property as attribute | Invalid values, serialization bugs, noisy DOM | Reflect only appropriate primitive/enum attributes; document | Review attribute/property API |
| Monolithic rerender on every change | INP/CLS regressions | Idempotent targeted updates; batch work | Profile; test interaction latency |
| No `:not(:defined)` / fallback | FOUC or blank content before upgrade | Reserve space, fallback content, DSD where appropriate | No-JS/slow-network test |
| Secrets or PII in attributes/events/DOM | Data exposure | Keep secrets server-side; sanitize event detail; no PII in logs | Review attrs/events; security review |
| Third-party custom element trusted blindly | Supply-chain/XSS risk | Pin version, audit, SRI/CSP, review behavior | Dependency review |
| No tests for upgrade/reconnect/SSR | Silent regressions | Add lifecycle and SSR/no-JS test cases | Test matrix review |
