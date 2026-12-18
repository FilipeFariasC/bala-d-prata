# Language and async patterns

## Coercion and equality

| Expression | Result | Guidance |
|---|---|---|
| `0 == ""` | `true` | Use `===` |
| `null == undefined` | `true` | Only intentional exception |
| `NaN === NaN` | `false` | Use `Number.isNaN` |
| `[] == false` | `true` | Never compare arrays to booleans |
| `"1" + 1` | `"11"` | `+` concatenates with strings |
| `"2" * "3"` | `6` | Explicit `Number()` is clearer |

## Modules

```js
// feature/user.js
export const USER_ROLES = Object.freeze(["admin", "member"]);

export function canEdit(user, resource) {
  return user.role === "admin" || resource.ownerId === user.id;
}

// app.js
import { canEdit } from "./feature/user.js";
const { default: plugin } = await import("./plugin.js");
```

- Use file extensions where the runtime requires them.
- Avoid circular imports; extract shared types/data if needed.
- Keep side-effect imports explicit (`import "./polyfill.js"`).
- Do not rely on bundler-only resolution rules in libraries.

## Event loop

Order for a common tick:

1. Run synchronous code.
2. Drain microtasks (promise callbacks, `queueMicrotask`).
3. Run one macrotask (timer, I/O callback, event).
4. Drain microtasks again.
5. Repeat.

Consequences:

- A resolved promise callback runs before `setTimeout(0)`.
- Long synchronous work blocks rendering and I/O.
- `await` yields to microtasks; it does not guarantee a paint.

## Promise patterns

```js
// Bounded concurrency
async function mapLimit(items, limit, worker) {
  const results = new Array(items.length);
  let index = 0;
  async function next() {
    while (index < items.length) {
      const current = index++;
      results[current] = await worker(items[current], current);
    }
  }
  await Promise.all(Array.from({ length: Math.min(limit, items.length) }, next));
  return results;
}
```

- `Promise.all` fails fast and leaves others running.
- `Promise.allSettled` for independent tasks.
- `Promise.race` for timeouts; clean up the losers.
- `Promise.any` for first success.
- Always return or await promises inside array callbacks.

## AbortController

```js
function watch(target, signal) {
  const onKey = (event) => {
    if (event.key === "Escape") target.close();
  };
  target.addEventListener("keydown", onKey, { signal });
}
```

- Pass the same signal to `fetch`, listeners, and observers.
- Call `controller.abort(reason)` on teardown.
- Distinguish `AbortError` from real failures.

## DOM lifecycle

```js
const observer = new IntersectionObserver((entries) => {
  for (const entry of entries) {
    if (entry.isIntersecting) loadMore();
  }
});

observer.observe(sentinel);
// teardown
observer.disconnect();
```

- Keep a teardown function next to the setup.
- Batch DOM reads and writes.
- Avoid forcing layout inside loops (`offsetHeight` after writes).
- Use `DocumentFragment` for many nodes.

## Safe HTML

```js
// safe text
element.textContent = userValue;

// sanitized rich text
import DOMPurify from "dompurify";
container.innerHTML = DOMPurify.sanitize(userHtml);
```

Never interpolate untrusted values into template strings that become HTML,
attributes, URLs, or script.

## postMessage

```js
// sender
iframe.contentWindow.postMessage({ type: "resize" }, "https://embed.example");

// receiver
window.addEventListener("message", (event) => {
  if (event.origin !== "https://embed.example") return;
  if (event.data?.type !== "resize") return;
  // handle
});
```

Validate `origin`, `source`, and message shape.

## Error handling

```js
try {
  return await risky();
} catch (error) {
  if (error instanceof ValidationError) {
    return fallback;
  }
  throw new Error("Loading settings failed", { cause: error });
} finally {
  cleanup();
}
```

Use `cause` for context without losing the original.

## Testing async code

- Use fake timers and advance them explicitly.
- Await the promise under test; flush microtasks when needed.
- Assert rejection with a matcher, not a `try`/`catch` that can pass falsely.
- Reset modules, DOM, and globals between tests.
