# npm

## Scope

This reference exists to work safely in workspaces that already use npm. The
skill does not recommend npm for new projects.

Use npm when:

- `package-lock.json` is the committed lockfile;
- `packageManager` names npm;
- the documented workflow and CI use npm;
- or the user explicitly asks for npm.

## Core practices

- Commit `package-lock.json`.
- Use `npm ci` in CI and for clean reproducible installs.
- Use `npm install` only when intentionally updating the manifest/lockfile.
- Pin npm and Node versions with `packageManager`, `engines`, `.nvmrc`, or CI
  images as appropriate.
- Use `npm exec` for local binaries; avoid global installs for project tools.
- Run scripts with `npm run <script>`.

## Workspaces

npm workspaces are declared in the root `package.json`:

```json
{
  "workspaces": ["packages/*"]
}
```

- Keep internal dependency versions compatible with npm's local workspace
  resolution rules.
- Use `--workspace <name>` or `--workspaces` deliberately.
- Verify the selected package set before broad recursive operations.
- Do not assume pnpm/Yarn workspace protocols are understood by npm.

## Dependency resolution

- Prefer exact versions for applications; use ranges deliberately for libraries.
- Use `overrides` sparingly and document why each override exists.
- Treat peer dependency errors as information, not obstacles; do not disable
  strict peer resolution reflexively.
- Fix missing or incompatible dependencies in manifests rather than relying on
  hoisted transitive packages.
- Review `package-lock.json` diffs for integrity, resolved URLs, and new scripts.

## Security

- Never commit credentials to `.npmrc`; reference environment-provided tokens.
- Use HTTPS registries and scoped registry configuration deliberately.
- Run `npm audit` or equivalent SCA as a review signal, not as the sole security
  control.
- Review lifecycle scripts and native build dependencies before approval.

## Migration boundary

Do not silently create `package-lock.json` in a pnpm/Yarn workspace. Do not
remove npm metadata while converting managers. Follow
`references/migration-and-compatibility.md` and require explicit approval.

## Review checklist

- [ ] npm is genuinely the workspace manager.
- [ ] One committed `package-lock.json`.
- [ ] CI uses `npm ci`.
- [ ] Workspace commands target intended packages.
- [ ] `overrides` are justified and reviewed.
- [ ] No credentials in config and no unnecessary global tools.
