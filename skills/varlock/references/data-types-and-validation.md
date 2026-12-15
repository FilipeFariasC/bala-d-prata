# Data Types and Validation

`@type` controls coercion, validation, generated types, and how values appear in
`process.env`. Use explicit types whenever inference could be ambiguous.

## Type system

- Without `@type`, Varlock infers static values where possible and defaults to
  `string`.
- Quoting matters: `123` infers `number`, while `"123"` stays a string unless
  `@type=number` is set.
- Values that would lose precision or formatting (leading zeros, very large
  integers) stay strings unless explicitly typed as numbers.
- Type options accept static values or resolver functions, so validation can
  vary by environment.
- Dynamic validation must generate the same TypeScript type in every
  environment. Switching `string` to `url` is fine; switching `string` to
  `number` is a schema error.

## Built-in types

| Type | Use for | Important options |
|---|---|---|
| `string` | Text, tokens, PEM keys | `minLength`, `maxLength`, `isLength`, `startsWith`, `endsWith`, `matches=regex(...)`, `trim`, case conversion, `allowEmpty` |
| `number` | Numeric config | `min`, `max`, `precision`, `isInt`, `isDivisibleBy`, `coerceToMinMaxRange` |
| `boolean` | Flags | Accepts `true/false`, `yes/no`, `on/off`, `1/0`, `t/f` |
| `url` | Absolute URLs | `allowedProtocols`, `allowedDomains`, `prependHttps`, `allowNoHost`, `noTrailingSlash`, `matches` |
| `domain` | Bare hostnames | `allowWildcard`, `allowSingleLabel`, `allowIp`, `allowIpV6`, `normalize` |
| `enum` | Fixed allowed values | Requires members; can reference an array item |
| `email` | Email addresses | `normalize`, `allowedDomains` |
| `port` | TCP/UDP ports | `min`, `max` |
| `ip` | IP addresses | `version=4\|6`, `normalize` |
| `semver` | Semantic versions | None |
| `isoDate` | ISO 8601 date/time | None |
| `timeZone` | IANA time zone names | None |
| `uuid` | UUIDs | `version=1-8` |
| `md5` | MD5 hashes | None; normalizes to lowercase |
| `duration` | Human durations | `output` unit, `min`, `max` |
| `array` | Lists | Element type, `separator`, `format=json`, length bounds, `unique` |
| `record` | keyed objects | Value type, `keyType`, entry count bounds |

`simpleObject` is a deprecated alias for a bare `record`. Numeric/boolean
overrides still match enum members after coercion.

## Examples

```env-spec
# @type=string(minLength=32, trim=true) @sensitive
SESSION_SECRET=

# @type=url(allowedProtocols=[postgres, postgresql])
DATABASE_URL=postgres://user:pass@localhost:5432/app

# @type=domain(allowWildcard=true)
COOKIE_DOMAIN=.example.com

# @type=enum(development, preview, production, test)
APP_ENV=development

# @type=port(min=1024, max=65535)
PORT=3000

# @type=duration(output="seconds", min="5s", max="5m")
REQUEST_TIMEOUT=30s

# @type=array(email, minLength=0, unique=true)
ALERT_EMAILS=[]

# @type=record(number, keyType=enum(us, eu))
REGION_LIMITS={us=100, eu=50}
```

Use `regex("pattern", "flags")` for `matches`; do not use bare `/pattern/flags`
strings (deprecated). Use `ref()`/`$KEY` or string expansion to compose values
from other items.

## Coercion and whitespace

- Every built-in type except `string` trims leading/trailing whitespace before
  validation. This is useful for CI values and command output that include a
  trailing newline.
- `string` preserves whitespace by default because PEM keys and signatures may
  depend on it. Add `trim=true` when whitespace is accidental.
- A value that is only whitespace counts as empty; `@required` reports it as
  missing.
- `array` values can be native literals (`[a,b]`), separator-joined strings, or
  JSON strings. Empty strings resolve to `undefined`, not `[]`; use `[]` with
  `minLength=0`.
- An item with no value resolves to `undefined` and is not injected by default.
  `@injectUndefinedAsEmpty` restores dotenv-style empty strings.

## Required/optional semantics

- `@defaultRequired=infer` makes items with a value in the same file required
  and empty items optional.
- `@defaultRequired=true` makes all items required unless marked `@optional`.
- `@defaultRequired=false` makes all items optional unless marked `@required`.
- Defaults apply per file. Items defined only in `.env.local` or imported files
  need their own `@optional` or a local default if they should not be required.
- `forEnv(production)` and boolean expressions make requirements dynamic.

## Generated types

- `@generateTsTypes(path=./env.d.ts)` types the `ENV` proxy and by default
  augments `process.env` and `import.meta.env`.
- `@generatePythonEnv`, `@generateGoEnv`, `@generateRustEnv`,
  `@generatePhpEnv`, `@generateJavaEnv`, `@generateCsharpEnv`, and
  `@generatePwshEnv` emit language-specific loaders with sensitivity metadata.
- Use `exposeEnv=local` in monorepos where packages have different schemas.
- Set `icons=false` when generated files must be byte-identical without network
  access.
- Watch for conflicts with `worker-configuration.d.ts` produced by Wrangler;
  Varlock may skip its `process.env` augmentation to avoid duplicate interface
  declarations. Set `processEnv=strict` only when you intend to resolve it.

## Review checklist

- [ ] Every item has an appropriate explicit type.
- [ ] Patterns use `regex()` and are tested against representative values.
- [ ] Required/optional behavior is correct in every environment.
- [ ] Public/internal/sensitive flags match data classification.
- [ ] Empty vs undefined semantics match application assumptions.
- [ ] Generated types are regenerated and committed after schema changes.
