# CLI and Runtime

Use the CLI deliberately: choose redacted output for agents/CI, raw output only
when a human intentionally needs values.

## Init

```sh
varlock init
varlock init --agent
```

`init` installs Varlock as a dependency when appropriate, scans `.env` files,
and creates `.env.schema`. Agent mode skips prompts and uses deterministic
defaults. Review the result before continuing.

## Load and validate

```sh
varlock load
varlock load --env production
varlock load --agent
varlock load --agent --format json-full --summary-stderr
varlock load --show-all
varlock load --filter="STRIPE_*,!STRIPE_DEBUG_KEY"
varlock load --frozen
```

- Exit `0` means all config is valid; non-zero means a missing required value,
  failed coercion, or resolver error.
- `--format pretty|json|env|shell|json-full` selects output. `env` and `shell`
  contain **raw** values; `json-full` also contains raw values unless combined
  with `--agent`.
- `--agent` implies redacted JSON and is incompatible with `env`/`shell`.
- `--summary-stderr` keeps stdout clean JSON and puts a redacted human summary
  on stderr.
- `--path`/`-p` selects a file or directory entry point; later paths have higher
  precedence. `--clear-cache` and `--skip-cache` control resolution caching.
- `@currentEnv` overrides `--env`.
- `--frozen` shows values from a `varlock freeze` file and ignores schema
  resolution.

Do not treat pretty output as a machine contract. Branch on exit codes and use
redacted JSON.

## Run

```sh
varlock run -- node app.js
varlock run --path .env.prod -- node app.js
varlock run --inject vars -- claude
varlock run --filter="API_*" -- node app.js
varlock run --redact-stdout -- node app.js > log.txt
```

- Resolves and validates config before starting the child; if resolution fails,
  the command never runs.
- Forwards terminating signals to the child and propagates its exit code, so it
  is safe in scripts and as a container entrypoint.
- Default injection includes individual variables plus `__VARLOCK_ENV`. Use
  `--inject vars` for long-lived/interactive/untrusted processes so the full
  serialized graph is not inspectable by subprocesses.
- `--inject blob` injects only the serialized graph; `--inject all` is the
  default.
- `--include-internal` is only for a nested `varlock run` that needs a
  secret-zero value.
- Redacts piped/redirected stdout and stderr automatically; `--redact-stdout`
  forces it and errors on an interactive TTY; `--no-redact-stdout` disables it.
- Shell expansion happens before Varlock runs. Use
  `varlock run -- sh -c 'echo "$MY_VAR"'` or `varlock printenv MY_VAR`.

## Single values and debugging

```sh
varlock printenv API_KEY
varlock printenv --template '{"Authorization": "Bearer {{TOKEN}}"}' --escape json
varlock explain DATABASE_URL
```

`printenv` resolves only the requested item and its dependencies. It prints the
raw value to stdout; keep it out of logs. `--template` supports multiple keys
and JSON escaping. `explain` shows definitions, sources, overrides, and a
redacted final value; use it to understand *why* a value resolved a certain way.

## Scan

```sh
varlock scan
varlock scan --staged
varlock scan --include-ignored
varlock scan ./dist
varlock scan './dist/**/*.js'
varlock scan --install-hook
```

- Default: all non-gitignored files.
- `--staged`: only staged git files; `--include-ignored`: include ignored files.
- Explicit paths bypass git filtering and include build output directories.
- `--install-hook` detects husky/lefthook or creates a plain git pre-commit hook.
- Exit `0` means no plaintext sensitive values found; `1` means a leak.

## Project utilities

| Command | Purpose |
|---|---|
| `varlock install-plugin <name@version>` | Pre-download an exact plugin version for standalone/CI use. |
| `varlock flatten --out-dir <path>` | Copy imported env files into a self-contained directory; structural only, no resolution. |
| `varlock flatten --include-local` | Include local override files in the flattened output. |
| `varlock flatten --vendor-plugins` | Copy plugins into the output for shell-less/offline images. |
| `varlock freeze --out <path>` | Resolve once and write an encrypted frozen env artifact. |
| `varlock freeze --out -` | Write the payload to stdout for platform injection. |
| `varlock codegen` | Generate configured env modules explicitly. |
| `varlock cache` | Inspect/clear the disk cache. |
| `varlock telemetry disable\|enable` | Set telemetry preference. |
| `varlock help` / `varlock <cmd> --help` | Verify current syntax and flags. |

Flatten and freeze outputs are generated artifacts: gitignore them and rerun
when env files change. Freeze requires encryption unless `--allow-plaintext` is
explicitly accepted. Frozen values do not rotate until the next deploy.

## Review checklist

- [ ] Correct command chosen: `load`, `run`, `printenv`, `explain`, `scan`, etc.
- [ ] Agents/CI use `--agent`, JSON, and exit codes, not prose parsing.
- [ ] Raw output formats never reach logs or transcripts.
- [ ] `varlock run` uses `--inject vars` for untrusted/long-lived processes.
- [ ] Redaction overrides are intentional and documented.
- [ ] Scan covers source and build output in pre-commit/CI.
- [ ] Generated/frozen/flattened artifacts are gitignored and reproducible.
