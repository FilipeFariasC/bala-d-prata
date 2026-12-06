# Toolchains and lockfiles

## Requests versus resolution

`[tools]` records requests; `mise.lock` records the resolution:

```toml
[tools]
node = "24"
```

```sh
mise lock
mise install --locked
```

A request such as `"24"` is not an exact guarantee by itself. Commit both
`mise.toml` and `mise.lock` so machines use the same versions.

## Version policy

- Applications and build-critical tools: prefer exact versions.
- Broad prefix requests are acceptable when intentionally documented and locked.
- `latest` requires a documented reason and review; do not default to it.
- Avoid `ref:` and `rev:` versions unless explicitly reviewed.
- Avoid `path:` tools in shared project config; they put an unmanaged directory
  on `PATH`.
- Keep language version requests aligned with CI images and deployment targets.

## Backends

Use a backend only when its source and trust model are understood.

- Prefer core tools, aqua, GitHub releases, npm, PyPI, Go, or Cargo only when the
  organization accepts their supply-chain characteristics.
- Treat a plugin as an explicit dependency: pin its repository/ref and review its
  install scripts.
- Do not switch backends casually; verify the source, platform availability, and
  behavior.
- Record backend changes in documentation and review.

## Lockfile

Generate:

```sh
mise lock
```

Install exactly what it records:

```sh
mise install --locked
```

Check without changing it:

```sh
mise lock --check
```

Lockfile facts:

- Lock the platforms that install the tools: developer, CI, arm64/x64, and
  container targets as applicable.
- `mise.lock` records exact versions, URLs, checksums, provenance, and sidecars
  where the backend provides them.
- Dependency graphs for npm/PyPI tools may be stored in `.mise/locks/`; commit
  that directory when generated.
- `mise.lock` does not replace application dependency locks.
- Do not hand-edit generated entries; run `mise lock` after intentional requests
  change.

## Automatic lockfile behavior

Enable in shared project config:

```toml
[settings]
lockfile = true
```

Then keep `mise.toml`, `mise.lock`, and required `.mise/locks/` committed.
Environment-specific locks are separate files; do not mix them.

## Updating tools

Use intentional, reviewable updates:

```sh
mise upgrade node            # newest version within the request
mise lock --bump             # refresh lock without install
mise lock --dry-run          # preview
```

Update policy:

1. Confirm the target version and compatibility.
2. Preview and review the diff.
3. Install/verify with the project's own checks.
4. Commit `mise.toml` and/or `mise.lock` together as appropriate.
5. Document migration or API implications.

Never delete a checksum or lockfile to bypass a verification error.

## Strict locked mode

For reproducibility, prefer locked installs. In CI or shared setup, use:

```sh
mise install --locked
```

With strict policies, a missing lock entry fails rather than resolving silently.
This catches incomplete lockfiles before an environment diverges.

## Review checklist

- [ ] `mise.toml` and `mise.lock` committed.
- [ ] Exact/controlled versions documented.
- [ ] Backends/plugins pinned and reviewed.
- [ ] All relevant platforms locked.
- [ ] `mise install --locked` is the reproducible install command.
- [ ] Application dependency lockfiles remain separate.
