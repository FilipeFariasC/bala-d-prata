# Yarn

## Classic versus Berry

| Aspect | Classic 1.x | Berry 2+/4+ |
|---|---|---|
| Config | `.yarnrc` | `.yarnrc.yml` |
| Runtime | often committed `yarn-1.x.js` or global Yarn | `.yarn/releases/` with `packageManager` |
| Lockfile | `yarn.lock` | `yarn.lock` with different format |
| Workspaces | `workspaces` in root `package.json` | same, plus richer tooling |
| Immutable install | `yarn install --frozen-lockfile` | `yarn install --immutable` |
| Linking | node_modules | Plug'n'Play or `nodeLinker` |

Never mix Classic and Berry commands/config in the same workspace. Detect the
version before advising or editing.

## Berry defaults

- Commit `yarn.lock` and `.yarn/releases/` when using zero-install-style pinned
  releases; decide deliberately whether `.yarn/cache` is committed.
- Pin Yarn via `packageManager`.
- Use `yarn install --immutable` in CI.
- Prefer Plug'n'Play when the toolchain supports it; choose
  `nodeLinker: node-modules` only with a documented compatibility reason.
- Use `yarn workspaces focus` for production/focused installs when appropriate.
- Use constraints to enforce consistent dependency versions and policies across
  workspaces instead of repeated manual checks.

## Workspaces

- Declare workspaces in the root `package.json`.
- Use explicit internal versions/protocols supported by the installed Yarn version.
- Use `yarn workspaces foreach` for scoped operations; verify package selection.
- Keep scripts at the package that owns the behavior; root scripts orchestrate.
- Avoid reaching into sibling `node_modules` paths.

## Constraints and resolutions

- Constraints are preferred for policy: version consistency, required fields,
  dependency direction, and metadata.
- `resolutions` are targeted overrides. Use them only when a constraint cannot
  express the need, document the reason, and monitor upstream fixes.
- Review lockfile changes caused by constraints/resolutions as dependency changes.

## Plug'n'Play

- Do not assume `require.resolve`, direct file paths into dependencies, or
  hand-written `node_modules` access work under PnP.
- Use Yarn-aware tooling commands (`yarn <script>`, `yarn dlx`, SDK/plugins).
- If a tool cannot run under PnP, record the incompatibility before switching
  linker modes.
- Verify editor, test runner, bundler, and native addon support.

## Classic compatibility

For existing Classic workspaces:

- Preserve `yarn.lock` and existing scripts.
- Use `--frozen-lockfile` in CI.
- Do not introduce Berry-only config or commands.
- Plan migration separately with Node/toolchain compatibility evidence.

## Review checklist

- [ ] Classic or Berry identified from config/version.
- [ ] One committed lockfile and pinned manager.
- [ ] CI uses the correct immutable flag.
- [ ] Linker choice documented.
- [ ] Constraints/resolutions reviewed and minimal.
- [ ] Workspace scripts/filters target the intended packages.
- [ ] Editor, tests, builds, and native modules verified with chosen linker.
