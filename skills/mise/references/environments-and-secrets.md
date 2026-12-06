# Environments and secrets

## Environment layers

mise supports project environment variants:

- `mise.toml` — shared base configuration.
- `mise.<env>.toml` — shared environment variant.
- `mise.local.toml` — personal override.
- `mise.<env>.local.toml` — personal environment override.

Use explicit environments for machine/platform/test variants rather than
scattering environment checks through scripts. Keep the base `mise.toml`
stack-agnostic where possible.

## Local overrides

Use `mise.local.toml` for:

- developer-specific cache paths;
- personal port choices;
- personal flags;
- local backend/runtime variants not shared with the team.

Rules:

- Do not commit local files or local lockfiles.
- Do not use local overrides to bypass required tests/checks.
- Document any local override that materially changes behavior.
- Prefer explicit named environments over ad-hoc local hacks.

## Non-secret environment

In shared config, only include values that are safe to commit:

- development mode flags;
- project-local cache directories;
- non-secret default URLs;
- documentation/test configuration.

Avoid:

- credentials/tokens/passwords;
- signed URLs;
- personally identifying values;
- secrets read from external files in a way that bypasses redaction;
- secret-shaped values in logs/task output.

## Required variables

Use mise's required-variable semantics where supported so failures are early and
clear. Do not silently default required variables to fake values.

```toml
[env]
DATABASE_URL = { required = true }
```

If the installed mise version does not support the form, verify and use the
project's documented setup workflow instead.

## `.env` and local files

If a project already uses `.env`, respect that workflow and integrate it
explicitly.

- Never commit real `.env` values.
- Keep `.env` out of version control.
- Keep `.env.example` placeholder-only.
- Do not print environment values in task output.
- Do not add real secret files to the mise config.
- Avoid `.env` changes that cause silent divergence from CI.

## Secrets providers

mise supports secret providers and task-level secrets. Rules:

- Only grant secret access to tasks that need it.
- Prefer provider-backed secrets over plaintext.
- Redact secrets in task output where supported.
- Do not cache tasks that receive secrets.
- Treat `MISE_SAFE=1` workflows as non-secret resolution contexts.
- Never include secret names or values in shared config, `.env.example`, logs,
  prompts, or reports.

## Redaction and logs

When task output may include environment values or secrets:

- enable redaction where supported;
- prefer quiet/silent output for secret-bearing steps;
- avoid echoing variables in shell commands;
- never use broad wildcard allowlists such as `*` for secrets;
- review task logs before sharing them externally.

## Environment variable policy

For sandboxed tasks:

- list the exact variables the task needs;
- avoid broad wildcard patterns unless the variable family is non-secret;
- use `pass_through_env` only for short-lived credentials that must not affect
  cache keys;
- do not use broad allowlists to simplify failing configurations.

## Checklist

- [ ] Shared config contains no secret values.
- [ ] Local overrides ignored.
- [ ] `.env` and real secret files ignored.
- [ ] Placeholder-only `.env.example` if applicable.
- [ ] Required variables explicit.
- [ ] Secret access task-scoped.
- [ ] Redaction reviewed where task output may expose values.
