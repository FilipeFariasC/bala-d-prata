# Project setup

## Preconditions

- OpenCode V2 is installed.
- OpenSpec CLI is installed separately from Bala D. Prata.
- Node.js 22.20.0 or newer is available if using the npm CLI.
- The project root is a Git repository or intentionally outside version control.
- Bala artifacts may already exist under `.opencode/`; they are not modified by
  OpenSpec setup.

## Install the CLI

Pin the tested version. Do not rely on `latest`.

```sh
npm install --global @fission-ai/openspec@2.4.1
```

Verify:

```sh
openspec version
```

Do not install OpenSpec as a Bala dependency.

## Initialize the project

```sh
openspec init --scope project --tools opencode
```

This creates:

- `openspec/config.yaml`
- `openspec/specs/`
- `openspec/changes/`
- `.agents/skills/openspec*`
- `.openspec-target` metadata under `.agents/skills/`

Commit these paths for team projects:

```text
openspec/
.agents/skills/
```

Do not commit generated `.opencode/` symlinks. Install those with Bala's
installer or setup script.

If you do not want tool integration files, use:

```sh
openspec init --scope project --tools none
```

## Validate and inspect

```sh
openspec validate --all
openspec status --all
openspec list
openspec list --specs
```

`openspec validate --all` is not a substitute for project tests. Run both.

## CI and automation

- Pin the OpenSpec version used by CI.
- Prefer `npx --yes @fission-ai/openspec@2.4.1 validate --all` for short-lived
  jobs where global installation is undesirable.
- Do not install project skills in validation-only jobs unless the workflow
  requires them.
- Cache npm/toolchain artifacts as the pipeline supports.
- Keep OpenSpec skill updates in a separate commit from application changes.
- Avoid `--force` in automated updates; use it only with explicit review.

Example:

```sh
npx --yes @fission-ai/openspec@2.4.1 validate --all
```

## Rollback and uninstall

To remove Bala artifacts only:

```sh
silver-bullet uninstall --project
```

or the equivalent shell installer command.

OpenSpec cleanup is manual and should be reviewed:

- archive changes before removing them;
- keep `openspec/specs/` if it is still the behavior source;
- remove `.agents/skills/` only after deciding the project no longer uses
  OpenSpec;
- never delete `openspec/changes/archive/` history without owner approval.

## Version pinning

- Document the tested OpenSpec version in CI and project docs.
- Upgrade the CLI deliberately:
  ```sh
  openspec version
  openspec update --dry-run --json
  npm install --global @fission-ai/openspec@<new-version>
  openspec update
  openspec validate --all
  ```
- Commit OpenSpec skill updates separately.
- Do not upgrade OpenSpec and Bala in the same commit.
