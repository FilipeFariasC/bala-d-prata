# CI/CD and Security

Varlock reduces accidental exposure, but CI identity, least privilege, and
supply-chain controls remain mandatory.

## CI authentication

- Prefer short-lived OIDC/workload identity for cloud access where supported.
- If a secret-zero is required, inject only that credential through the CI
  secret manager. Resolve the rest with plugins or a frozen env artifact.
- Scope API tokens to the minimum account/project/environment and set expiry and
  rotation policy.
- Keep `CLOUDFLARE_API_TOKEN`-style credentials and provider tokens out of
  committed files, generated types, logs, and artifacts.
- Separate plan/deploy or test/deploy credentials and require approval for
  production.
- On a headless host, device-local encryption may unseal automatically via TPM;
  protect the host and treat running code as trusted.

## Pipeline order

```sh
# 1. Install with the project's pinned lockfile
# 2. Validate/introspect without exposing values
varlock load --agent --summary-stderr

# 3. Scan source and build output
varlock scan
varlock scan ./dist

# 4. Run tests and build through Varlock
varlock run -- pnpm test
varlock run -- pnpm build

# 5. Deploy with scoped credentials
```

- Use `--agent` and exit codes; never parse prose or use raw `env`/`shell`
  output in CI logs.
- Fail the pipeline on `varlock load` or `varlock scan` errors.
- Keep secrets available only to the steps that need them. Pull-request jobs
  from forks should run without secrets where possible.
- Add `varlock scan` to pre-commit via `--install-hook` or a hook manager, and
  repeat it in CI.
- If generated types are committed, run codegen and check for drift.

## Containers

- Use `varlock run -- <app>` as the entrypoint for long-lived containers. It
  forwards signals, propagates exit codes, and redacts piped logs.
- For zombie reaping, run a minimal init above it:
  `ENTRYPOINT ["tini", "--", "varlock", "run", "--"]` or `docker run --init`.
- For partial monorepo build contexts, use `varlock flatten --out-dir dist/env`.
  It is structural and can run in CI without secrets.
- For shell-less/distroless images, use
  `varlock flatten --vendor-plugins` so plugins do not need runtime install.
- For images that must boot without resolver credentials, use `varlock freeze`
  and `_VARLOCK_USE_FROZEN_ENV=1` with the encryption key.
- Do not bake `.env.local`, plaintext values, or frozen files into image layers
  unless explicitly intended and protected.

## Frozen env

```sh
APP_ENV=production varlock freeze --out dist/env.frozen
```

- Frozen files contain resolved values in encrypted form by default.
- At runtime set `_VARLOCK_USE_FROZEN_ENV=1` and `_VARLOCK_ENV_KEY`;
  `varlock/auto-load` or `varlock run --frozen` boots from the file.
- `--allow-plaintext` exists for controlled cases and must be justified.
- Values are fixed once frozen. Rotating a secret requires a new freeze/deploy,
  not just a restart.
- Use `@dynamic=boot` for values the platform supplies per instance.
- Treat the frozen artifact as sensitive; gitignore it unless the deployment
  model intentionally embeds it.

## Supply chain

- Pin Varlock in the dependency lockfile and use the project package manager.
- Pin standalone binaries with a release version and verify
  `checksums.txt`/cosign bundle when provisioning automation.
- Install plugins as locked dependencies in JS projects; standalone mode needs
  exact versions in `@plugin(...)`.
- Review third-party plugins: source, maintainer, permissions, network calls,
  dependencies, and update policy. Avoid `latest`.
- Keep generated files from untrusted plugins out of the pipeline until
  reviewed.
- Scan dependencies and containers with the repository's standard tools;
  Varlock does not replace SCA/SAST.

## Privacy and logs

- Use redacted JSON for agents/CI; keep raw `env`, `shell`, and plain
  `json-full` out of logs.
- `--summary-stderr` keeps stdout parseable while providing a redacted summary.
- Redact or omit account IDs, customer data, tokens, and resolved values from
  diagnostics and screenshots.
- `varlock scan` findings should name the key/file, not print the secret value.
- If a value is split across writes and Varlock warns, rotate it if output was
  persisted.
- Telemetry preference should be explicit in regulated environments:
  `varlock telemetry disable` or `DO_NOT_TRACK`.

## Review checklist

- [ ] CI uses least-privilege, short-lived credentials and no interactive login.
- [ ] `varlock load --agent` and `varlock scan` gate the pipeline.
- [ ] `varlock run` used for tests/builds with correct injection mode.
- [ ] Frozen env/key handling documented and rollback path known.
- [ ] Container entrypoint handles signals and avoids plaintext layers.
- [ ] Varlock and plugins pinned; third-party plugins reviewed.
- [ ] No raw values or personal data in logs, artifacts, or reports.
