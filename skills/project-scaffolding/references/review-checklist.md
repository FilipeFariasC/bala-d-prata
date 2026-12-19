# Project scaffolding review checklist

Use during implementation and PR review. Apply relevant items only.

## Contract

- [ ] Goal, stack, variant, target, version, and module path confirmed.
- [ ] No guessed technical decisions treated as facts.
- [ ] Current directory is project-empty or a new child target is used.
- [ ] Mixed managers and conflicting files resolved before writing.
- [ ] Exact manifest approved.

## Artifacts

- [ ] Only non-application files created.
- [ ] No source stubs, routes, models, migrations, scenes, or behavioral tests.
- [ ] Common docs/metadata present.
- [ ] Stack-specific build/config files present.
- [ ] Empty architecture directories intentional.
- [ ] No real `.env`, credentials, or secrets.
- [ ] `.env.example` placeholder-only.
- [ ] TypeScript: pnpm pinned, Node pinned, ESM, strict tsconfig, baseline group approved separately.

## Tooling and lockfiles

- [ ] `mise.toml` present unless `--no-mise` explicitly approved.
- [ ] No fabricated dependency lockfiles.
- [ ] Tool and dependency lock responsibilities distinct.
- [ ] Local state and generated artifacts ignored.
- [ ] Required lock sidecars not blanket-ignored.
- [ ] Lockfile generation handed off explicitly.

## Safety

- [ ] Dry-run verified before `--write`.
- [ ] No absolute/`..`/external/symlink targets.
- [ ] No overwrite or `--force`.
- [ ] Inputs validated; no `eval`.
- [ ] Template content treated as data.
- [ ] No network, install, build, test, VCS, cloud, or deploy actions.
- [ ] Partial failure reporting verified.

## Validation and handoff

- [ ] Structural validator passed or failures explained.
- [ ] Build/test/task execution reported as not run.
- [ ] Implementation, infrastructure, and database handoffs explicit.
- [ ] Evidence recorded with commands/results.
- [ ] Rollback implications documented.
