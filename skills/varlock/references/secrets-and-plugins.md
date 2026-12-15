# Secrets, Plugins, and Leak Detection

Varlock calls any value that must not be exposed *sensitive*. Sensitivity is
declared, not guessed from prefixes or naming conventions.

## Sensitivity model

- `@sensitive` marks a value that cannot be exposed to the public. `@public` is
  the explicit inverse. `@defaultSensitive` sets the file-level default.
- Explicit item decorators always beat inherited defaults.
- A value that must stay server-side should be sensitive even when it is not a
  classic secret.
- `@internal` items are resolved by Varlock but excluded from injected env
  vars, the serialized graph, generated types, and framework integrations.
  Use them for secret-zero credentials.
- Plugin data types such as `opServiceAccountToken` may be sensitive/internal by
  default. Override deliberately with `@public` or `@internal=false`.

## Values Varlock cannot protect

Redaction replaces exact strings, so some values cannot be meaningfully hidden:

| Value | Behavior |
|---|---|
| Under 12 characters | Warning |
| Under 3 characters | Error when explicitly `@sensitive`; warning when inherited |
| Boolean | Error when explicit; warning when inherited |
| Number | Error when explicit; warning when inherited |
| Array/record with non-string elements | Error when explicit; warning when inherited |
| `@currentEnv` item | Error when explicit; warning when inherited |
| Secret embedded in a non-sensitive item | Warning on that item |

Fix these by using `@sensitive=false`/`@public`, making numeric secrets quoted
strings, or accepting short-value collision risk with
`@sensitive={allowShortValue=true}`. Under three characters cannot be accepted
that way.

## Local encryption

Use device-local encryption for gitignored local overrides:

```env-spec
# @sensitive
API_KEY=varlock("local:<encrypted-payload>")

# @sensitive
NEW_SECRET=varlock(prompt)
```

- `varlock encrypt --file .env.local` encrypts all sensitive plaintext values in
  place.
- `varlock encrypt` creates a single encrypted line interactively.
- `varlock reveal [KEY]` shows a value in an alternate screen buffer;
  `--copy` clears the clipboard after a short interval.
- `varlock lock` invalidates a biometric session cache when stepping away.
- Backends: macOS Secure Enclave, Windows TPM/Hello with DPAPI fallback, Linux
  TPM2/Secret Service with file fallback, and a file-based fallback elsewhere.
- Encrypted payloads are bound to a device and must not be committed or shared.
  On headless hosts, TPM unsealing may be unattended; this protects at rest, not
  against code already running as the user.

## Plugins

Plugins add root/item decorators, data types, and resolver functions. Official
providers include 1Password, AWS Secrets Manager/Parameter Store, Azure Key
Vault/App Configuration, Bitwarden, Google Secret Manager, HashiCorp Vault, and
Infisical.

```env-spec
# @plugin(@varlock/1password-plugin)
# @initOp(token=$OP_TOKEN, allowAppAuth=forEnv(dev))
# ---
# @type=opServiceAccountToken @internal @sensitive
OP_TOKEN=

# @required @sensitive
DATABASE_URL=op(op://app/prod/database/url)
```

Rules:

- In JS/TS projects, install the plugin as a dependency and declare
  `@plugin(@varlock/name)` without a version, or with a semver range that must
  match the installed version.
- With the standalone binary, use an exact fixed version:
  `@plugin(@varlock/name@1.2.3)`. CI can pre-download with
  `varlock install-plugin <name@version>`.
- Pre-download or install plugins before non-interactive runs; third-party
  plugins otherwise prompt for confirmation.
- Local plugins must be self-contained bundles.
- Initialize separate plugin instances for dev and prod where the provider
  supports least-privilege segments.
- Pass plugin auth values via `$ITEM` references, never inline literals.

Use `@setValuesBulk()` with `pick`/`omit` for bulk injection. Declare expected
keys in the schema; avoid `createMissing=true` because dynamically created keys
do not appear in generated types.

## exec() fallback

```env-spec
# @internal @sensitive
VAULT_TOKEN=varlock("local:<encrypted>")

# @sensitive
API_KEY=exec(`./scripts/fetch-secret.sh prod/api-key`)
```

Prefer a plugin when one exists. `exec()` trims trailing newlines, but the
script must not print diagnostics to stdout, must use least privilege, and must
not embed secrets in source. Keep the script reviewed and pinned.

## Redaction and leak prevention

- Varlock CLI redacts sensitive values in its own output; `varlock explain`
  and `varlock load --agent` are safe for exploration.
- `varlock run` redacts piped/redirected child stdout and stderr. Interactive
  TTY output passes through to preserve interactive tools.
- JS runtime integrations patch `console` methods by default. `@redact={stdout=true}`
  also patches stream writes; opt in deliberately because stdout may be a data
  channel.
- `@preventLeaks` scans outgoing HTTP response bodies for sensitive values in
  JS integrations. It does not cover headers, WebSockets, files, or arbitrary
  sockets.
- Use item-level opt-outs sparingly: `@sensitive={preventLeaks=false}` only when
  the value is intentionally returned, and `@sensitive={redact=false}` only when
  the value is intentionally printed.
- If a redaction warning says a value was split across writes, treat it as
  partly exposed and rotate it if the output was persisted.

## varlock scan

```sh
varlock scan
varlock scan --staged
varlock scan --include-ignored
varlock scan ./dist ./public
varlock scan --install-hook
```

`varlock scan` resolves sensitive values and searches files for plaintext
occurrences. Exit `0` means no leak; `1` means a leak was found. Use it as a
pre-commit hook and as a build-output gate. Explicit paths bypass git filtering
and include normally skipped build directories.

Scanning finds exact strings only. Transformed values (base64, hashes, URL
encoding) are outside its guarantee.

## Credential proxy and AI tools

- `@proxy(domain=..., path=..., method=...)` keeps real secrets out of an
  untrusted child process. The child sees `@placeholder`; the proxy substitutes
  the real value only in matching outbound requests.
- Use `@proxyConfig={egress="strict", reload="manual"}` for tighter control.
- Prefer per-item `@proxy` rules over disabling leak prevention globally.
- Run AI CLIs with `varlock run -- <tool>` and use `varlock load --agent` for
  redacted inspection.
- Allow schema files in AI tooling (for example `!.env.schema`) while keeping
  value files ignored.

The proxy, scan, and redaction are guardrails against accidental exposure by
trusted code. They are not a sandbox for malicious code.

## Review checklist

- [ ] Sensitivity classification explicit and reviewed.
- [ ] No unsupported short/boolean/number secrets marked sensitive.
- [ ] Provider plugins chosen over `exec()` where available.
- [ ] Plugins pinned/installed in lockfile and auth values referenced, not inline.
- [ ] Local encrypted files gitignored and never shared.
- [ ] Redaction and leak prevention enabled; opt-outs justified per item.
- [ ] `varlock scan` wired into pre-commit and CI/build output checks.
- [ ] Untrusted processes use proxy placeholders rather than real secrets.
