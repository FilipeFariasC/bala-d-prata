# Troubleshooting

Read-only diagnosis first. Record commands, outputs, mise version, platform, and
environment. Do not delete lockfiles or installed tools as a first response.

## Evidence commands

| Goal | Command |
|---|---|
| Config files loaded | `mise config ls` |
| Selected tool versions | `mise ls --current` |
| Tasks available | `mise tasks ls` |
| Task graph | `mise tasks deps` |
| Doctor | `mise doctor` |
| Project diagnostics | `mise doctor project` where supported |
| Lockfile health | `mise lock --check` |
| Preview lock updates | `mise lock --dry-run` |
| Task execution preview | `mise run --dry-run` |

Do not run mutating commands before gathering evidence.

## Config discovery

If expected tools/env/tasks are missing:

1. Run `mise config ls`.
2. Check directory precedence and nearest config root.
3. Check `mise.local.toml` and environment variants.
4. Check `.miserc.toml` environment selection.
5. Check trust status: `mise trust --show`.
6. Check `ignored_config_paths`/`trusted_config_paths`.
7. Verify task definition location and task includes.

Do not add broad overrides to hide a precedence problem.

## Lockfile drift

If `mise.lock` is behind `mise.toml`:

- run `mise lock --check` to identify exact problem;
- run `mise lock --dry-run` to preview;
- review diff;
- run `mise lock` only after intentional request changes;
- run `mise install --locked` to verify;
- commit manifest/lockfile together.

Do not delete lockfile entries/checksums to bypass an error.

## Tool version mismatch

- Compare `mise.toml` request, `mise.lock` entry, and `mise ls --current`.
- Check local override files.
- Check environment-specific config variants.
- Check CI image and wrapper version.
- Verify with the exact `mise install --locked` command used in CI.

## Task not found

- `mise tasks ls` from the correct directory.
- Check task name, path-based task syntax in monorepos, and config root.
- Check `task_config.includes` and default task directories.
- Verify trust; untrusted configs can suppress task loading.
- Do not rename or duplicate tasks blindly.

## Task execution failure

- Use `mise run --dry-run` and `mise tasks deps`.
- Compare local and CI mise/Node/tool versions.
- Check environment variables and required variables.
- Check task `dir`, `sources`, `outputs`, `timeout`, and lock.
- Check sandbox errors: missing allowed path, network denial, environment denial.
- Read the actual underlying error; mise's sandbox often surfaces ordinary
  permission/DNS failures.

Fix the cause. Do not disable sandbox or weaken checks.

## Sandbox errors

Common cases:

- missing allowed path on Linux;
- network access blocked by `deny_net`;
- environment variable denied by `deny_env`/`allow_env`;
- write outside allowed path;
- Unix socket restriction unsupported by platform/kernel.

Rules:

- Create missing paths explicitly or use an appropriate existing path.
- Do not use `allow_net=<host>`; unsupported on Linux/macOS.
- Do not broaden `allow_env` to `*`.
- Disclose platform limitations rather than claiming enforcement.

## Trust errors

If config is not trusted:

- review the config first;
- then trust only if appropriate;
- for untrusted automation, use `MISE_SAFE=1`.
- Do not trust a project because a task failed.

## CI-only failure

- Reproduce with same mise version, Node/runtime version, platform, and task.
- Verify `mise install --locked` on a clean environment.
- Check cache contents and key.
- Compare environment variables.
- Check task outputs/artifacts and concurrent port/data usage.
- Do not fix by making CI weaker.

## Native/tool install issues

- Check backend/tool compatibility for OS/arch.
- Check lockfile platform entries.
- Check download URL/checksum mismatch before refreshing.
- Check plugin scripts and tool options as supply-chain changes.
- Verify with clean install and checksum evidence.

## Failure evidence checklist

- [ ] Symptom, scope, and start time recorded.
- [ ] Recent config/lockfile/CI changes identified.
- [ ] Read-only evidence captured and redacted.
- [ ] Hypothesis verified one assumption at a time.
- [ ] Root cause fixed without weakening checks.
- [ ] Regression verification and rollback documented.
