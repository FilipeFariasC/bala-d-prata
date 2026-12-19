# Validation and handoff

## Structural validation

Validation proves the scaffold's shape, not application correctness.

Use `scripts/validate-scaffold.sh` to check:

- common files and stack-required files exist;
- empty layout directories exist;
- `.gitignore` covers local/generated state;
- no real `.env` or secret file exists;
- `mise.toml` exists unless explicitly disabled;
- no duplicate/mixed dependency lockfiles;
- no generated artifacts introduced by templates;
- POSIX shell entry points pass `sh -n`, where applicable;
- TypeScript projects pin pnpm in `packageManager`, declare `engines`, use ESM,
  keep a strict tsconfig, pin Node in `mise.toml`, and have no
  `node_modules/` at scaffold time.

Missing dependency lockfiles are expected immediately after scaffolding. Use
`--require-lockfiles` only when a later workflow should have generated them.

## What validation does not prove

Validation does not:

- install tools or dependencies;
- run builds or tests;
- verify application behavior;
- validate generated lockfiles;
- verify cloud/deployment configuration;
- replace code review;
- guarantee the selected stack is correct.

Report those as not run.

## Evidence

Capture:

- target path;
- stack/variant/version/module;
- dry-run manifest;
- write mode used;
- files created;
- validator output;
- warnings and failures;
- partial failure state where applicable.

Redact secrets and personal paths.

## Handoff

After a successful scaffold:

1. `dev` owns application implementation, tests, and stack-specific code.
2. `sysadmin` owns CI/CD, containers, infrastructure, and deployment.
3. `dba` owns schemas, migrations, and database operations.
4. `sec`/`privacy` perform independent review when risk warrants it.
5. Lockfile generation is an explicit follow-up using the official tool.
6. Tool installation and `mise install` are explicit user/developer actions.

## Acceptance criteria

- [ ] Manifest approved and dry-run verified.
- [ ] Only approved files/directories created.
- [ ] No application source or behavior introduced.
- [ ] No secrets or generated artifacts.
- [ ] Validator run and evidence reported.
- [ ] Build/test/task execution reported as not run.
- [ ] Lockfile generation and implementation handed off explicitly.
