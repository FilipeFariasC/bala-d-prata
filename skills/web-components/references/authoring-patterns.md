# Authoring Patterns

## Class skeleton

```js
class MyWidget extends HTMLElement {
  static formAssociated = false; // true only for form controls
  static observedAttributes = ["value", "disabled"];

  #internals;
  #value = "";

  constructor() {
    super();
    this.#internals = this.attachInternals?.();
    this.attachShadow({ mode: "open", delegatesFocus: true });
    // No attributes/children/DOM side effects here.
  }

  connectedCallback() { /* add listeners, upgrade properties, initial render */ }
  disconnectedCallback() { /* remove listeners, abort async, cleanup */ }
  attributeChangedCallback(name, oldValue, newValue) { /* sync reflected state */ }
  adoptedCallback() { /* re-evaluate document-dependent state if needed */ }
}

if (!customElements.get("my-widget")) customElements.define("my-widget", MyWidget);
```

## Properties and attributes

- Attributes are strings for initial/serialized state; properties are the live JS API.
- Reflect only appropriate values (string/enum/boolean/number); document reflection.
- Boolean attributes: presence true, absence false; do not use `="false"`.
- Handle properties set before upgrade:
  ```js
  #upgradeProperty(name) {
    if (Object.hasOwn(this, name)) { const v = this[name]; delete this[name]; this[name] = v; }
  }
  ```
- Validate at boundary; reject invalid values with clear errors or safe defaults.

## Rendering

- Keep renders idempotent; update only changed parts.
- Avoid `innerHTML` with untrusted data. Prefer DOM APIs/templates.
- Do not layout-thrash; batch reads/writes. Use `requestAnimationFrame` only when needed and cancel on disconnect.

## Events

- Public events: `new CustomEvent("my-change", { detail, bubbles: true, composed: true, cancelable })`.
- `detail` must be plain serializable data; no DOM nodes/secrets.
- `composed: true` only for public contract events; internal events stay inside shadow root.
- Document name, detail shape, when fired, bubbles/composed/cancelable.

## Slots

- Default slot for primary content; named slots for explicit composition.
- Provide fallback content when it improves UX; keep it accessible.
- `slot.assignedNodes({ flatten: true })` for effective content; use `slotchange` sparingly.
- Do not mutate slotted user content unexpectedly.

## Form-associated custom elements

- `static formAssociated = true`; call `attachInternals()` in constructor.
- Implement `formAssociatedCallback`, `formResetCallback`, `formDisabledCallback`, `formStateRestoreCallback` as needed.
- `setFormValue(value, state?)` for submission; `setValidity(flags, message, anchor)` for constraints.
- Keep label association, keyboard behavior, and error messages accessible.

## Cleanup

- Remove event listeners, observers, timers, animation frames, and abort controllers on disconnect.
- Avoid global side effects. Reconnect should be safe and idempotent.
