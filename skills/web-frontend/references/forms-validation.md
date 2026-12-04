# Forms and Client Validation

## Rules

- Client validation improves UX; server validation is authoritative. Always do both.
- Validate at boundaries with Zod: form input, URL params, local storage, `postMessage`, API responses.
- Parse once, then pass typed data inward. Infer TS types with `z.infer<typeof Schema>`.

## Zod patterns

```ts
import { z } from "zod";

const SignupSchema = z.object({
  email: z.string().trim().toLowerCase().email().max(254),
  name: z.string().trim().min(1).max(100),
  age: z.coerce.number().int().min(13).max(130),
}).strict();

type Signup = z.infer<typeof SignupSchema>;
```

- Use `.strict()` or explicit object shapes to reject unknown keys.
- Use size limits (`max`, `min`, length, array size) on all external input.
- Normalize before validation (trim, case, unicode normalization as needed).
- Coerce only when intentional (`z.coerce.number()`); avoid silent coercion.

## UX

- Inline field errors near the field; error summary at top on submit.
- Associate errors with inputs via `aria-describedby` and `aria-invalid`.
- Preserve user input on error; do not clear passwords unnecessarily.
- Disable submit during in-flight request; prevent double submit; show progress.
- Use appropriate input types/autocomplete attributes for mobile and password managers.

## File uploads

- Check file type, size, and count client-side for UX.
- Never trust client file type; server must verify content type/magic bytes and scan as needed.

## Security

- Do not expose schema internals or stack traces to users.
- Do not put secrets in hidden fields or client state.
- Validate redirect targets and external URLs against allowlists.
