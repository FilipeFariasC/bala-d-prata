# Security and sandboxing

## Security layers

mise has distinct controls:

| Control | Protects |
|---|---|
| Configuration trust | Project config that can run code. |
| Safe mode | Automated reads of untrusted project config. |
| Download verification | Tampered/replaced downloaded artifacts. |
| Minimum release age | Very newly published releases. |
| Sandboxing | Commands mise starts. |
| Secret scoping/redaction | Secret exposure in output/environment. |

Do not conflate them. Sandboxing does not make config evaluation, hooks, or tool
installation safe.

## Configuration trust

Project config can run code through templates, hooks, tool options, includes,
and `[env]`. Trust is explicit code approval.

Rules:

- Review config before trusting.
- Do not run `mise trust` automatically from an implementation agent.
- Treat CI as trusted by default only when the branch/source is controlled.
- For untrusted PR/version-resolution jobs, use `MISE_SAFE=1`.
- Use trusted/ignored config paths deliberately; they are global controls.
- Prefer pinning remote includes/plugins to exact reviewed commits/digests.

## Safe mode

Use `MISE_SAFE=1` when automation must read unreviewed project config:

```sh
MISE_SAFE=1 mise lock --bump --dry-run --json
```

Safe mode prevents untrusted config from running code or injecting environment
variables, but it does not make destructive commands read-only. Do not use it as
a substitute for sandboxing or OS isolation.

## Download verification

mise verifies checksums and provenance where the backend publishes them. Rules:

- Do not disable verification to fix an install failure.
- Investigate checksum mismatches before refreshing entries.
- Review lockfile URLs/checksums/provenance diffs as supply-chain changes.
- Do not trust a restored installed-tools cache merely because it exists.
- Prefer lockfile-based install: `mise install --locked`.

## Minimum release age

mise's default minimum release age gives time to detect compromised releases.
Raise it only when the project's risk tolerance supports it. Exact locked
versions still install; the cutoff governs automatic selection of new releases.

## Task sandboxing

Use task properties to restrict commands:

```toml
[tasks.build]
run = "make build"
deny_net = true
allow_write = ["."]
```

Defaults for local verification tasks:

- `deny_net = true` when the task should not access network.
- `allow_write` limited to the project and explicit output/cache directories.
- `allow_read` narrow where supported; not every platform enforces filesystem
  access identically.
- `deny_env` or narrow `allow_env` when the command does not need inherited
  environment.
- Never use `allow_net=<host>`; it is unsupported on Linux/macOS.
- Never use broad `allow_env` such as `*`.

If allowed paths must exist on Linux, create them explicitly or use a broader
existing project path. Do not silently grant broad access because a path was
missing.

## Platform limits

| Restriction | Linux | macOS | Windows |
|---|---|---|---|
| Reads/writes | Landlock | Seatbelt | Not enforced |
| Network deny | seccomp on supported arch | Seatbelt | Not enforced |
| Unix socket restriction | Linux 7.1+ | Not supported | Not enforced |
| Environment filtering | mise | mise | mise |

On Windows, filesystem/network/process restrictions are warned about and not
enforced. Do not claim sandbox enforcement on unsupported platforms.

## Secrets

- Keep secrets out of shared config and task output.
- Scope secret access to tasks that need it.
- Prefer provider-backed/redacted values over plaintext.
- Never cache tasks that receive secrets.
- Avoid broad `allow_env` patterns.
- Treat CI logs as potential secret exposure; redact deliberately.

## Trust, trust paths, and safe mode combined

When reviewing or operating mise:

- project config trusted once = code trusted repeatedly;
- safe mode protects automated reads, not human execution;
- sandbox limits command effects, not config evaluation;
- download verification validates artifacts, not upstream publisher behavior.

State the control actually in place. Never claim a stronger guarantee.

## Checklist

- [ ] Project config reviewed before trust.
- [ ] Untrusted CI uses safe mode.
- [ ] Checksum/provenance diffs reviewed.
- [ ] Verification not disabled.
- [ ] Task network/write/env restrictions set.
- [ ] Platform limitations disclosed.
- [ ] Secrets task-scoped and redacted.
