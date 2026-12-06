# Project configuration

## Shared project contract

Use `mise.toml` as the repository's shared source of truth for tools, non-secret
environment, and tasks:

```toml
min_version = { soft = "..." } # only when verified

[settings]
lockfile = true

[tools]
node = "24"

[env]
NODE_ENV = "development"

[tasks.ci]
depends = ["lint", "test", "build"]
```

Do not invent a tool or command. Derive configuration from the confirmed project
stack and user-provided context.

## File precedence

mise merges:

1. `/etc/mise` system config.
2. `~/.config/mise` global config.
3. Project configs from the filesystem root to the current directory.
4. Global override files such as `config.override.toml`.

Within one directory, local variants override shared variants. Environment
files load when their environment is selected; local environment variants
override those too.

## File names

| File | Use |
|---|---|
| `mise.toml` | Shared project configuration; commit. |
| `mise.<env>.toml` | Shared environment variant; commit. |
| `mise.local.toml` | Personal/machine override; do not commit. |
| `mise.<env>.local.toml` | Personal environment override; do not commit. |
| `mise.lock` | Shared resolved tool versions; commit. |
| `mise.<env>.lock` | Environment tool lock; commit. |
| `mise.local.lock` | Personal lock; do not commit. |

Dotted variants such as `.mise.toml` and `.mise.local.toml` are also supported;
choose one form consistently.

## Local overrides

- Keep developer-specific paths, ports, flags, and personal tool versions in
  `mise.local.toml`.
- Do not encode project requirements in a local file.
- Add `mise.local.toml`, `mise.*.local.toml`, and local lockfiles to `.gitignore`.
- Do not use local files as a way to disable required checks.

## Configuration roots

Relative paths resolve from the configuration root. For common project files,
the root is the project directory even when the file is in `.mise/`,
`.config/mise/`, or a `conf.d/` fragment. For large configs, use `mise/conf.d`
fragments by topic; the directory's own `config.toml` overrides fragments.

Do not use includes, fragments, or templates as a way to hide important project
requirements from review.

## Templates and includes

Templates, tool options, `[env]`, `[hooks]`, `[settings]`, and includes are
powerful configuration, not inert metadata. Review them as code.

Rules:

- Prefer plain TOML and simple paths for new projects.
- Avoid remote includes unless the organization explicitly requires them and the
  source/ref is pinned and reviewed.
- Use local includes only when the file is a first-class repository artifact.
- Record the reason and owner for every include/template abstraction.

## Free-form metadata

Use `[_]` for project-owned annotations when needed; mise ignores it. Do not use
it for secret values.

## Editing

Prefer direct, reviewed edits to committed config. `mise use` and `mise set`
write to the nearest/lowest shared project file by default, not necessarily the
intended contract. Avoid shell automation that silently changes multiple config
files.

## Checklist

- [ ] Shared requirements are in `mise.toml` or a committed variant.
- [ ] Local overrides are ignored.
- [ ] No secrets or credentials in shared config.
- [ ] File precedence is understood before edits.
- [ ] Includes/templates are justified and reviewed.
- [ ] `min_version`, when set, is verified.
