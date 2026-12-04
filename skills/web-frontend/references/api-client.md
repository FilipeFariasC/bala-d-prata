# Frontend API Client

## Boundary

Treat all API responses as untrusted. Parse with Zod/contract schemas before use.

```ts
const UserSchema = z.object({ id: z.string().uuid(), name: z.string() });
const res = await fetch("/api/users/1", { signal });
if (!res.ok) throw await parseApiError(res);
const user = UserSchema.parse(await res.json());
```

## Practices

- Centralize fetch wrapper: base URL, headers, auth, CSRF token, timeout, error parsing.
- Use `AbortController` for cancellation on navigation/unmount/stale requests.
- Handle 401/403/409/422/429/5xx explicitly; show safe user messages.
- Idempotency keys for unsafe operations where supported.
- Do not cache sensitive responses in shared caches; respect `Cache-Control`.
- Retries only for idempotent GETs or explicitly idempotent operations, with backoff.
- Use typed query keys/cache (TanStack Query/SWR/Apollo) when project uses them.
- Avoid leaking tokens in URLs; prefer Authorization header or `HttpOnly` cookies as backend design dictates.
- For SSR, ensure server and client use compatible API base/credentials and avoid double-fetching without intent.
