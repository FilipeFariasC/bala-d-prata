# Manifest and file taxonomy

## Exact manifest

Every scaffold plan must enumerate each artifact:

| Field | Meaning |
|---|---|
| Path | Relative path from the target root. |
| Category | Documentation, metadata, build manifest, tooling config, or lockfile generation. |
| Purpose | Why the file exists. |
| Source | Template path or generated-by command. |
| Status | New file, directory, or generated-after-approval. |
| Validation | How existence/content is checked. |
| Owner | Agent or workflow responsible after scaffolding. |

Approval binds to the exact manifest. Any material target/path/content change
invalidates approval and requires a new plan.

## Allowed categories

- Project documentation: `README.md`, `docs/architecture.md`, `docs/testing.md`,
  `docs/adr/`.
- Non-secret metadata: `.gitignore`, `.gitattributes`, `.editorconfig`.
- Placeholder-only `.env.example`.
- Build and dependency manifests: `pom.xml`, `build.gradle.kts`,
  `settings.gradle.kts`, `gradle/libs.versions.toml`, `go.mod`, `pyproject.toml`,
  `Gemfile`, `project.godot`, `package.json`, `tsconfig.json`,
  `tsconfig.base.json`, `turbo.json`, `pnpm-workspace.yaml`.
- Tooling configuration: formatter, linter, type-check, and test-tool config.
- Local tooling: `mise.toml`.
- Empty layout directories via `.gitkeep`.

## Generated lockfiles

Lockfiles may appear in the manifest only as generated-after-approval artifacts:

- `mise.lock`
- `uv.lock`
- `go.sum`
- `Gemfile.lock`
- Gradle lock/verification files
- package-manager lockfiles

They are never written by templates or hand-crafted by the scaffold script. The
plan must name the exact command and approval boundary for generation.

## Forbidden artifacts

- Application code of any kind. Sole exception: the reviewed TypeScript
  `--baseline` modules (`env.ts`, `logger.ts`, `security-headers.ts`,
  `health.ts`, entry points) and their tests, approved as a separate manifest
  group. See `javascript-typescript.md`.
- “Hello World” entry points.
- Routes, controllers, serializers, DTO source files, business rules, UI
  components, game scenes, or GDScript source.
- Database schemas, migrations, seeds, or behavioral tests.
- CI/CD pipeline YAML or deployment manifests.
- Real `.env` files, credentials, tokens, keys, or certificates.
- Generated build outputs, caches, virtual environments, and downloaded tools.
- VCS remotes, commits, or history changes.
- Machine-specific paths and personal configuration.

## Empty directories

Empty directories express architecture but cannot be committed by Git. Use
`.gitkeep` only where the directory is intentionally tracked. Do not add
placeholder source modules merely to populate a directory.

## Conflict policy

Before writing:

1. Check every manifest path.
2. Stop at the first existing path unless it is explicitly generated/managed by
   the approved run.
3. Never merge generated content into user files.
4. Do not use `--force`.
5. On mid-run failure, report created, failed, and pending paths; do not silently
   delete partial results.
