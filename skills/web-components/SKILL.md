---
name: web-components
description: "Senior custom Web Component developer guidance for building, reviewing, or refactoring framework-agnostic Web Components with Shadow DOM, strict encapsulation, CSS custom properties/parts, ARIA accessibility, i18n, slots, and custom events. Produces production-ready patterns and catches anti-patterns early. Use for custom elements, Shadow DOM, slots, design-system components, and component libraries."
---

# Web Components

Senior guidance for framework-agnostic Web Components. This skill complements repository rules; it does not replace them. Apply `core-design-values`, `engineering-practices`, `quality-assurance`, `local-first`, and `docs`.

## Operating contract

1. **Detect the stack before advising.** Identify native vs library (Lit, Stencil, FAST, etc.), browser targets, bundler, SSR/DSD usage, and test tooling. `web-frontend/scripts/detect-frontend-stack.sh` can help.
2. **Contract first.** Define the public API: tag name, attributes, reflected properties, methods, events, slots, CSS custom properties, and `::part` names before implementation.
3. **Progressive enhancement.** Components degrade gracefully without JS where content matters; use Declarative Shadow DOM or light-DOM fallback for SSR-critical content.
4. **Verify in real browsers.** Test keyboard, screen reader, focus, upgrade, SSR/no-JS, dark mode, RTL, and reduced motion. Record evidence.
5. **Route deep policy.** Use `web-frontend` for general a11y/i18n/CWV/security/testing; `web-backend` for SSR delivery; `versioning` for public API changes.

## When to use

- **Good fit:** design-system primitives, cross-framework widgets, long-lived embeds, incremental enhancement, micro-frontend boundaries.
- **Poor fit:** page-specific UI, heavy app state/routing, SEO-critical content without SSR, or when a framework component is simpler and stays in one framework.
- State the tradeoff when choosing Web Components over native/framework elements.

## Support gate

Feature-detect; do not UA-sniff. Snapshot (Dec 2026, re-verify):

| Capability | Support | Guidance |
|---|---|---|
| Custom Elements v1 / Shadow DOM v1 | Widely available | Baseline; still detect |
| `ElementInternals` / form-associated | Chrome 77+, Firefox 93+, Safari 16.4+ | Fallback for older targets |
| `adoptedStyleSheets` | Chrome 73+, Firefox 101+, Safari 16.4+ | Fallback to `<style>` |
| `::part()` / `exportparts` | Chrome 73+, Firefox 72+, Safari 13.1+ | Stable styling API |
| Declarative Shadow DOM | Chrome 111+, Firefox 123+, Safari 16.4+ | SSR enhancement; light-DOM fallback |
| `delegatesFocus` | Chrome 53+, Firefox 94+, Safari 13.1+ | Use for focus delegation |
| Customized built-ins (`is=`) | Safari unsupported | Avoid for cross-browser components |
| `:host-context()` | Firefox/Safari unsupported | Avoid for critical theming |

## Public contract and lifecycle

- Tag names: lowercase, at least one hyphen, no reserved names; guard registration with `customElements.get()`.
- Constructor: no attributes, children, DOM reads/writes, or innerHTML; set up shadow root and state only.
- Lifecycle: `connectedCallback` for setup/listeners; `disconnectedCallback` for cleanup; `attributeChangedCallback` for reflected attributes; `adoptedCallback` when needed.
- Reflect attributes to properties only for appropriate primitive/enum values; document which attributes reflect.
- Handle upgrade: properties set before definition must be captured and reapplied.
- Keep rendering idempotent; avoid layout thrash; batch DOM updates. Details: `references/authoring-patterns.md`.

## Shadow DOM and encapsulation

- Use `open` shadow root by default; `closed` is not a security boundary.
- Expose styling only through custom properties, `::part`, and `exportparts`; document the styling contract.
- Do not reach into another component's shadow root. Communicate via attributes, properties, events, or context patterns.
- Slots are for composition; shadow DOM is for encapsulation. Keep slot contracts explicit and document fallback content.
- Prefer `<slot>` over imperative child moving. Details: `references/authoring-patterns.md`.

## Styling

- CSS custom properties are the theme/token API; provide sensible defaults with `var(--token, fallback)`.
- Use `::part` for intentional styling hooks; avoid exposing internals as parts by accident.
- Use `adoptedStyleSheets` for shared styles when supported; fallback to `<style>`.
- Respect `prefers-reduced-motion`, `prefers-contrast`, `forced-colors`, and `color-scheme`/`light-dark()`.
- Use `@supports` for progressive enhancement. Do not use `:host-context()` for critical behavior.
- Details: `references/styling-accessibility-i18n.md`.

## Accessibility and forms

- Prefer native elements inside shadow DOM before ARIA. Follow `web-frontend/references/semantic-html-accessibility.md`.
- Use `ElementInternals` for default ARIA and form association; do not duplicate implicit semantics badly.
- `delegatesFocus` helps composite widgets; manage focus order across shadow boundaries carefully.
- IDREF ARIA attributes (`aria-labelledby`, `aria-describedby`) do not cross shadow boundaries reliably; use `ElementInternals` or keep relationships inside the same root.
- Form-associated custom elements: `static formAssociated = true`, `attachInternals()`, `setFormValue()`, `setValidity()`, `formResetCallback`, `formDisabledCallback`, `formStateRestoreCallback`.
- Label association, keyboard operability, visible focus, and error reporting are mandatory. Details: `references/styling-accessibility-i18n.md`.

## i18n

- Honor host `lang`/`dir`; do not hardcode direction or locale.
- Use `Intl` for dates/numbers/plurals. Keep user-visible strings externalizable/injectable.
- Use logical CSS properties. Mirror directional icons only when appropriate.
- Details: `references/styling-accessibility-i18n.md` and `web-frontend/references/i18n.md`.

## Events and slots

- Events: use `CustomEvent` with a clear name, minimal plain-data `detail`, and explicit `bubbles`/`composed`/`cancelable`.
- `composed: true` only when the event is part of the public contract; understand retargeting.
- Document event names, detail shape, timing, and cancelability.
- Slots: named slots for explicit composition; default slot for primary content; fallback content where useful.
- Use `slotchange` sparingly; avoid expensive work on every slotchange. Details: `references/authoring-patterns.md`.

## SSR and performance

- Use Declarative Shadow DOM (`<template shadowrootmode="open">`) for SSR when supported; provide fallback content.
- Use `:not(:defined)` to prevent layout flash; keep fallback accessible.
- Lazy-register non-critical components; avoid heavy constructor/connected work.
- Share styles with `adoptedStyleSheets`/CSS modules where appropriate; avoid duplicating large style strings per instance.
- Measure CWV impact; components must not cause avoidable CLS/INP regressions. Details: `references/ssr-and-testing.md`.

## Security

- Shadow DOM is encapsulation, not a security boundary. Follow `web-frontend/references/browser-security.md`.
- Never use `innerHTML` with untrusted input; sanitize rich text with maintained libraries.
- Validate attribute/property/event inputs at boundaries; treat slotted content as untrusted.
- Do not expose secrets in attributes, events, or DOM. Audit third-party custom elements as dependencies.
- Details: `references/anti-patterns.md`.

## Testing

- Test the public contract: attributes, properties, events, slots, parts, and form behavior.
- Playwright: pierce open shadow roots with `locator piercing`/role locators where appropriate; wait for `:defined`.
- Cover keyboard, focus, screen reader semantics, reduced motion, RTL, dark mode, SSR/no-JS, and upgrade cases.
- Include accessibility checks. Details: `references/ssr-and-testing.md`.

## Review checklist

- [ ] Public API documented: tag, attrs/props, events, slots, CSS vars, parts.
- [ ] Lifecycle is clean: no constructor DOM side effects; listeners cleaned up.
- [ ] Encapsulation intentional; no shadow-root reaching; closed mode not used as security.
- [ ] A11y verified: keyboard, focus, labels, ARIA, form behavior.
- [ ] i18n/RTL/lang/dir and reduced motion/contrast handled.
- [ ] Styling API uses custom properties/parts; no fragile deep selectors.
- [ ] Events/slots have explicit contracts; `composed` used intentionally.
- [ ] SSR/no-JS/upgrade/fallback behavior covered where relevant.
- [ ] No unsafe HTML sinks; inputs validated; no secrets in DOM/events.
- [ ] Tests cover contract, a11y, and browser behavior with evidence.

## References

- `references/authoring-patterns.md`
- `references/styling-accessibility-i18n.md`
- `references/ssr-and-testing.md`
- `references/anti-patterns.md`

## Related skills

- `web-frontend` for general browser UI, a11y, i18n, CWV, security, and testing.
- `web-backend` for SSR/template delivery, CSP, and headers.
- `versioning` for public component API deprecation and compatibility.
- `documentation` for component docs, README, and API reference.
- `testing` for acceptance criteria and test-level selection.
