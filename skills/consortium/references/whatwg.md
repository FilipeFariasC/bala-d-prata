# WHATWG

## Scope

The Web Hypertext Application Technology Working Group maintains living web
platform standards, including:

- HTML Living Standard.
- DOM Living Standard.
- Fetch Living Standard.
- URL Living Standard.
- Streams Standard.
- Storage Standard.
- Encoding Standard and Infra Standard.

These specifications define browser-observable behavior and authoring
requirements. They change continuously rather than being released as fixed
editions.

## Authoritative sources

- WHATWG standards: <https://whatwg.org/standards>
- HTML Living Standard: <https://html.spec.whatwg.org/multipage/>
- DOM Living Standard: <https://dom.spec.whatwg.org/>
- Fetch Living Standard: <https://fetch.spec.whatwg.org/>
- URL Living Standard: <https://url.spec.whatwg.org/>
- Web Platform Tests: <https://web-platform-tests.org/>

Use the specification's current multi-page or single-page view and record the
retrieval date. Prefer a commit or snapshot identifier where available.

## Publication and status model

WHATWG standards are **living standards**: they have no final edition number
and are updated when consensus and implementation experience support a change.
Editor's drafts, commit history, and published snapshots are not the same as
stable platform support.

Browser implementations may lag or differ. Test the supported browser matrix;
do not infer current behavior solely from the text.

## Version and citation rules

Cite:

```text
WHATWG <title> Living Standard, <section>, retrieved <date>, commit/snapshot
if available.
```

Because there is no version number, include retrieval date and section anchor
for audit trails. If compatibility depends on a change, pin a commit or use a
machine-readable snapshot and record its hash.

## Common mistakes

- Treating a living standard as permanently frozen.
- Citing a blog post instead of the multi-page normative text.
- Assuming all browsers implement a newly added feature.
- Confusing Fetch API behavior with IETF HTTP wire semantics.
- Confusing the WHATWG URL Standard with IANA URI scheme registration.
- Treating W3C WCAG conformance as guaranteed by HTML validity.
- Assuming text rendering behavior is fully defined by HTML alone.

## Cross-body relationships

- IETF defines the underlying HTTP, WebSocket, and TLS wire protocols; WHATWG
  defines browser APIs and processing models.
- W3C owns accessibility guidance and some web specifications not transferred
  to WHATWG.
- Ecma defines ECMAScript; WHATWG defines the web host environment.
- Unicode defines text algorithms used by HTML, URL, and encoding behavior.
- IANA registries supply media types, URI schemes, and assigned values.
- W3C/WHATWG overlap requires explicit source selection by specification name.

## Related skills

- `web-frontend` — semantic HTML and accessible browser-facing implementation.
- `web-backend` — server behavior that must interoperate with browser APIs.
- `pwa` — service workers, caching, and installability.
- `http` — transport and message semantics behind Fetch.
- `realtime-streams` — EventSource and WebSocket API behavior.
- `testing` — browser matrix and Web Platform Tests evidence.
