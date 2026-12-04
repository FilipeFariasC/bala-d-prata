# Dockerfile / Containerfile

Senior guidance for writing, reviewing, and maintaining Dockerfiles/Containerfiles.

## BuildKit-first

- Use BuildKit (`DOCKER_BUILDKIT=1`, Docker buildx, or Podman/Buildah equivalent). Assume BuildKit unless legacy builder is required.
- Use syntax directive only when needed: `# syntax=docker/dockerfile:1`.
- Prefer `RUN --mount=type=cache,...` for package manager caches; `--mount=type=secret,...` for build-time credentials.
- Never bake secrets into layers with `ARG`, `ENV`, or `COPY`.

## Structure and layering

- **Order by change frequency:** base/OS deps → language deps → app deps → app code. Put rarely-changing steps first.
- **Combine related RUNs carefully:** install + cleanup in the same layer to avoid carrying cache. Do not merge unrelated concerns.
- **One concern per stage:** builder, test, runtime. Multi-stage by default.
- **COPY narrowly:** copy dependency manifests before source to cache dependency install. Copy only required artifacts into runtime stage.
- **Avoid ADD for remote URLs/tar magic** unless tar extraction is intentional. Prefer `COPY`; use `RUN curl/wget` with checksum verification for downloads.

## Base images

- Prefer minimal, trusted, actively maintained bases: distroless, `-slim`, UBI-micro. Use Alpine only when musl/libc compatibility is acceptable.
- Pin by digest for reproducibility/security: `FROM image@sha256:...`. Keep tag in comment for readability if desired.
- Track base image updates; rebuild regularly; patch CVEs per SLA.
- Do not use `latest`.

## Dependencies and package managers

- Pin package/app dependency versions where practical; commit lockfiles.
- Remove package manager caches in the same `RUN` layer: `apt-get clean && rm -rf /var/lib/apt/lists/*`.
- Use `--no-install-recommends` with apt.
- Verify checksums/signatures for downloaded binaries.
- Avoid installing build tools in runtime image.

## Users and permissions

- Create explicit non-root user/group with stable UID/GID (e.g., `10001:10001`).
- `RUN groupadd ... && useradd ...` or Alpine `addgroup/adduser`; keep deterministic.
- `COPY --chown=user:group` for app files where possible.
- Set `USER` before `CMD/ENTRYPOINT`.
- Make filesystem read-only friendly: writable paths should be explicit volumes/tmpfs.
- Never `chmod 777`; grant minimum permissions.

## ENV, ARG, WORKDIR

- `ARG` for build-time values; not for secrets.
- `ENV` for runtime config defaults; keep minimal and non-sensitive.
- `WORKDIR` to an explicit absolute path; avoid relying on implicit `/`.
- Do not persist sensitive ARGs into ENV or final image labels.

## ENTRYPOINT/CMD and signals

- Use exec form: `ENTRYPOINT ["app"]`, `CMD ["--flag"]`.
- Avoid shell form unless shell features are required; shell form breaks signal handling.
- Ensure PID 1 handles `SIGTERM`/`SIGINT` for graceful shutdown; use `tini`/`dumb-init` only when app cannot.
- `STOPSIGNAL` when non-default is needed.
- Keep startup fast; health/readiness handled by orchestrator or `HEALTHCHECK`.

## HEALTHCHECK

- For long-running services, add lightweight `HEALTHCHECK`.
- Check the actual service readiness, not just process existence.
- Avoid expensive checks; set sensible interval/timeout/retries/start-period.
- Do not expose secrets in healthcheck commands.

## .dockerignore

- Exclude `.git`, CI files, docs not needed, tests/fixtures not needed, local env files, secrets, `node_modules` when rebuilt, build outputs, editor/OS junk.
- Keep `.dockerignore` close to Dockerfile context; review when adding sensitive files.

## Metadata and labels

- Use OCI labels: `org.opencontainers.image.source`, `revision`, `version`, `created`, `title`, `description`, `licenses` as applicable.
- Do not put secrets or internal-only sensitive URLs in labels.

## Build secrets and cache mounts

```dockerfile
# syntax=docker/dockerfile:1
RUN --mount=type=cache,target=/var/cache/apt \
    --mount=type=secret,id=npmrc,target=/root/.npmrc \
    npm ci --ignore-scripts
```

- Secret mounts are not persisted in image layers.
- Cache mounts improve build speed; scope by lockfile and architecture where relevant.
- Do not use cache mounts to hide non-determinism.

## Multi-stage example (Node)

```dockerfile
# syntax=docker/dockerfile:1
FROM node:22-slim@sha256:<digest> AS deps
WORKDIR /app
COPY package.json package-lock.json ./
RUN --mount=type=cache,target=/root/.npm npm ci --ignore-scripts

FROM node:22-slim@sha256:<digest> AS build
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY . .
RUN npm run build

FROM gcr.io/distroless/nodejs22-debian12@sha256:<digest> AS runtime
WORKDIR /app
ENV NODE_ENV=production
COPY --from=build --chown=65532:65532 /app/dist ./dist
COPY --from=build --chown=65532:65532 /app/node_modules ./node_modules
USER 65532:65532
EXPOSE 8080
CMD ["dist/server.js"]
```

Adapt to project stack; verify base images/digests and runtime needs.

## Multi-stage example (Go)

```dockerfile
# syntax=docker/dockerfile:1
FROM golang:1.22-bookworm@sha256:<digest> AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN --mount=type=cache,target=/go/pkg/mod go mod download
COPY . .
RUN --mount=type=cache,target=/go/pkg/mod --mount=type=cache,target=/root/.cache/go-build \
    CGO_ENABLED=0 GOOS=linux go build -trimpath -ldflags="-s -w" -o /out/app ./cmd/app

FROM gcr.io/distroless/static-debian12:nonroot@sha256:<digest>
COPY --from=build /out/app /app
USER nonroot:nonroot
ENTRYPOINT ["/app"]
```

## Linting and review

- Lint with `hadolint`; use `checkov`/`trivy config` for security checks as applicable.
- Review for: secrets, root user, unpinned base, ADD misuse, shell form, missing .dockerignore, cache leakage, unnecessary packages, broad COPY.
- Test build, run as non-root, healthcheck, signal handling, and image size.

## Anti-patterns

- `FROM image:latest` or unpinned mutable tags.
- `COPY . .` before dependency install.
- Secrets in `ARG`/`ENV`/`COPY`/layer history.
- Running as root without justification.
- Installing curl/wget/compilers in runtime image.
- `apt-get upgrade` in Dockerfile (prefer updated base image).
- Shell form `CMD app start` for services that must handle signals.
- Missing `.dockerignore` causing huge/context-secret leaks.
- One giant RUN with unrelated concerns, or many RUNs leaving caches behind.
