# Lockfiles and tooling

## Two distinct contracts

| Contract | Owner | Examples |
|---|---|---|
| Toolchain | mise | `mise.toml`, `mise.lock` |
| Application dependencies | language package manager | `uv.lock`, `go.sum`, `Gemfile.lock`, `pnpm-lock.yaml` |

Do not conflate them. A tool lockfile does not replace an application dependency
lockfile.

## Scaffold behavior

The scaffold script:

- creates `mise.toml` by default;
- leaves `[tools]` intentionally empty when versions were not confirmed;
- does not create dependency lockfiles;
- does not run `mise lock`, `uv lock`, `go mod tidy`, `bundle lock`, or package
  managers;
- does not install tools or dependencies;
- does not access the network.

Confirmed versions may be written into `mise.toml`; exact resolution still
requires the official lock command after approval.

## Generation policy

| File | Generator |
|---|---|
| `mise.lock` | `mise lock` |
| `uv.lock` | `uv lock` or `uv sync` |
| `go.sum` | Go module commands such as `go mod download`/`go mod tidy` |
| `Gemfile.lock` | Bundler |
| Maven/Gradle lock/verification | Maven/Gradle supported mechanisms only |
| Node lockfiles | pnpm/Yarn/npm install workflows |

After generation:

- review the diff;
- commit manifest and lockfile together when required;
- use locked/frozen modes in CI;
- keep platform entries current;
- never delete checksums to bypass an error.

## Local state to ignore

Ignore machine-local state:

- `.venv/`
- `.mise/` local installs/caches, except required `.mise/locks/`
- `mise.local.toml`, `mise.*.local.toml`, local lockfiles
- `__pycache__/`, `*.pyc`
- `target/`, `dist/`, `build/`
- `.godot/`, exported builds
- `.bundle/`
- OS junk files

Do not blanket-ignore required lockfiles or required `.mise/locks/` sidecars.

## Reproducible commands

Use stack commands through mise tasks where possible:

- Python: `uv run ...`
- Go: `go test ./...`, `go build ./...`
- Gradle: `gradle ...`
- Maven: `mvn ...`
- Ruby: `bundle exec ...`
- Shell: `sh -n`, ShellCheck where available
- Godot: `godot --headless ...`

`ci` is a local verification graph, not deployment.

## Review checklist

- [ ] Tool and dependency locks distinct.
- [ ] No fabricated lockfiles.
- [ ] Local state ignored.
- [ ] Required lock sidecars preserved.
- [ ] Lock commands explicit in docs/tasks.
- [ ] CI uses locked/frozen installs.
