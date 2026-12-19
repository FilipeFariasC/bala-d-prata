---
name: javascript
description: "Senior JavaScript and ECMAScript guidance for language semantics, modules, scope and closures, objects and prototypes, iterators, promises and async/await, event loop behavior, error handling, DOM and browser APIs, fetch and AbortController, security primitives, memory, and runtime differences. Use when writing or reviewing JavaScript for browsers, Node.js, or edge runtimes."
---

# JavaScript

Language and runtime guidance for JavaScript and ECMAScript. Framework
mechanics belong to Angular/Vue/Svelte/NestJS/React skills; HTML/CSS structure
belongs to `html`/`css`; browser UX policy to `web-frontend`; backend policy to
`web-backend`.

## Scope and boundaries

- **Owns:** ECMAScript language semantics, modules, async behavior, browser and
  Node runtime APIs, error handling, DOM interaction, fetch/cancellation,
  memory, and JavaScript security primitives.
- **Does not own:** TypeScript type-system policy, CSS/HTML semantics, framework
  lifecycle rules, or server authorization.
- **Version language.** "ES6" is ECMAScript 2015, not the current language.
  State the edition or feature baseline plus the runtime target; check support
  before using newer syntax.

## Operating contract

1. **Target the runtime.** Detect browser support, Node version, or edge
   runtime before using syntax/APIs. Do not assume the latest engine.
2. **Prefer standards.** Use ECMAScript and WHATWG/W3C APIs over ad-hoc shims.
3. **Modules, not globals.** Use ESM (`import`/`export`); avoid polluting global
   scope. Respect the bundler and `package.json` `type`.
4. **Explicit data flow.** Pure functions first; side effects at the edges.
5. **Immutability by default.** Return new values; mutate only locally and
   deliberately.
6. **Handle every promise.** `await` or return; no floating promises; catch and
   surface errors.
7. **Cancel async work.** Use `AbortController` for fetch, listeners, and
   long-running work tied to UI.
8. **Equality and coercion.** Prefer `===`; be explicit about conversions; know
   the falsy set.
9. **Security at boundaries.** Validate and encode; never trust DOM, URL,
   `postMessage`, storage, or third-party data.
10. **Test behavior.** Unit tests for logic; browser tests for DOM; record what
    was not tested.
11. **Stdlib first.** Prefer language and runtime built-ins (`fetch`,
    `node:test`, `crypto.randomUUID`, `structuredClone`) over packages; reuse
    existing dependencies; justify each new third-party library in one line.

## Language fundamentals

- `const` by default, `let` when reassigned, never `var` in new code.
- Block scope and TDZ are real; declare before use.
- Arrow functions inherit `this`; use them for callbacks, not object methods
  that need dynamic `this`.
- Destructure with defaults; rest/spread create shallow copies.
- Optional chaining `?.` and nullish coalescing `??` are not interchangeable
  with `&&`/`||`.
- Template literals for interpolation; avoid building HTML from untrusted data.
- Know truthiness: `0`, `""`, `NaN`, `null`, `undefined`, `false` are falsy.
- `Number.isNaN` vs global `isNaN`; `Object.is` edge cases.
- Avoid `==` except explicit `null` checks.

## Objects, arrays, and prototypes

- Prefer object/array literals and `Object.create(null)` for maps of untrusted keys.
- Use `Map`/`Set` when key identity or non-string keys matter.
- Avoid mutating shared objects; copy explicitly (`structuredClone` where safe).
- Understand prototype lookup; do not extend built-ins in application code.
- Use `Object.freeze` for true constants only when it helps.
- Iterate with `for...of`; `for...in` is for enumerable keys and needs
  `Object.hasOwn`.
- Use `Array.prototype.at`, `flatMap`, `find`, `some`, `every` deliberately.

## Functions and modules

- One responsibility per function; name by intent.
- Default parameters instead of `||` defaults that break on `0`/`""`.
- Avoid hidden global state; pass dependencies.
- ESM is static: no conditional imports in the same way as CommonJS; use dynamic
  `import()` for lazy loading.
- Be explicit about CommonJS interop in Node.

## Async and the event loop

- `async` functions always return a promise; errors become rejections.
- `await` sequentially only when order matters; otherwise `Promise.all` with
  bounded concurrency.
- Use `Promise.allSettled` when partial failure is expected.
- Avoid `await` inside loops when it creates N+1 latency.
- Never mix unhandled callbacks with promises; promisify or wrap.
- Microtasks run before macrotasks; do not assume timers drain promises.
- `queueMicrotask`, `setTimeout(0)`, and `requestAnimationFrame` have different
  semantics.
- Always attach handlers; `unhandledrejection` is a safety net, not a strategy.

```js
const controller = new AbortController();
try {
  const response = await fetch(url, { signal: controller.signal });
  if (!response.ok) throw new Error(`HTTP ${response.status}`);
  return await response.json();
} finally {
  // abort when the owner is disposed
}
```

## DOM and browser APIs

- Query once, reuse; avoid layout thrash (read then write).
- Use event delegation for dynamic lists; remove listeners on teardown.
- `addEventListener` with `{ once: true }`, `AbortSignal`, or explicit cleanup.
- Prefer `textContent` over `innerHTML`; sanitize when HTML is unavoidable.
- Use `dataset` for data, not for styling hooks.
- `localStorage` is synchronous and untrusted; never store secrets.
- `postMessage` needs an explicit `targetOrigin` and origin validation on receipt.
- Use `IntersectionObserver`/`ResizeObserver` instead of scroll/resize thrash.
- Respect `prefers-reduced-motion` in JS-driven animation.

## Fetch and networking

- Check `response.ok` and handle non-2xx explicitly.
- Set timeouts with `AbortSignal.timeout` where supported, or `AbortController`.
- Parse only expected content types; validate JSON shape at the boundary.
- Retry only idempotent operations with backoff and a cap.
- Do not leak tokens into URLs, logs, or error messages.
- CORS is enforced by the browser; server authorization is still required.

## Errors

- Throw `Error` (or subclass), not strings.
- Catch only where you can act; otherwise rethrow with context.
- Distinguish expected domain failures from programmer errors.
- Do not swallow errors with empty `catch`.
- Clean up in `finally`.
- Report actionable messages; keep stack traces out of user output.

## Security

- Treat all input as untrusted: DOM, URL, storage, `postMessage`, JSON, third-party APIs.
- Contextual output encoding for HTML/attribute/URL/JS contexts.
- Avoid `eval`, `new Function`, `document.write`, and string timers.
- Validate URL schemes before navigation or assignment.
- Use `HttpOnly` cookies for sessions; no secrets in `localStorage`.
- Enable CSP and Trusted Types where possible.
- Sanitize rich HTML with a maintained library.

## Memory and performance

- Measure before optimizing (Performance panel, `performance.mark`).
- Remove listeners, observers, intervals, and big caches on teardown.
- Avoid retaining DOM nodes in closures longer than needed.
- Use streaming for large responses; do not parse huge JSON synchronously.
- Debounce/throttle only with a measured reason.
- Prefer `requestAnimationFrame` for visual updates.

## Testing

- Unit tests for pure logic and edge cases.
- DOM tests with jsdom/happy-dom or real browser.
- E2E for critical journeys.
- Fake timers for time-dependent code; reset state between tests.
- Test failure paths, cancellation, and malformed input.

## Review checklist

- [ ] Runtime target detected; syntax/APIs supported.
- [ ] ESM used consistently; no global leakage.
- [ ] Functions pure where possible; state flow explicit.
- [ ] Promises awaited/handled; cancellation implemented.
- [ ] Errors specific, surfaced, and cleaned up.
- [ ] DOM sinks safe; external data validated.
- [ ] Listeners/observers/timers cleaned up.
- [ ] Performance measured where relevant.
- [ ] Tests cover failures and edges.
- [ ] No secrets in client code or storage.

## Anti-patterns

- `var`, `==`, implicit globals.
- Floating promises and empty `catch`.
- `innerHTML` with untrusted data.
- Storing tokens in `localStorage`.
- Mutating shared objects across modules.
- Assuming timers drain promises.
- Feature-detecting nothing and targeting "the latest browser".
- Using `for...in` on arrays.
- Keeping listeners or intervals alive after teardown.

## References

- `references/language-and-async.md` - coercion, modules, event loop, promises,
  cancellation, DOM lifecycle, and security patterns.
- `html` and `css` for markup and styling.
- `web-frontend` for browser UX policy.
- `testing` for test strategy.
- `consortium` for ECMAScript/WHATWG status.
