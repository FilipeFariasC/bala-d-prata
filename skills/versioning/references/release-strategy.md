# Release Strategy

## Principles

- Immutable releases: once published, do not retag or overwrite.
- Reproducible builds: same source yields same artifacts when possible.
- Documented changes: changelog/release notes per release.
- Clear ownership: who can tag, publish, and approve.

## Version source of truth

- Pick one source: `package.json`, `pom.xml`, `build.gradle`, `Cargo.toml`, `pyproject.toml`, `VERSION`, git tag.
- Automate bumping to avoid drift.
- For monorepos, decide per-package vs global versioning; document it.

## Tagging

- Tag format: `v1.2.3` or `1.2.3` (be consistent).
- Annotated tags with message/release notes reference.
- Tag from the release commit on the release branch/main per project flow.

## Changelog and release notes

- Use `documentation/references/changelog.md` style (Keep a Changelog/SemVer).
- Curate user/operator-facing changes; not raw commit log.
- Include migration notes for breaking changes.

## Pre-release and hotfix

- Pre-release: `-alpha`, `-beta`, `-rc.N`; publish artifacts clearly marked.
- Hotfix: branch from release tag, minimal fix, bump PATCH, tag, merge back to main/integration branch.

## Artifacts

- Libraries/packages: publish to registry with same version as tag.
- Containers/images: tag with version and optionally immutable digest.
- Services: record deployed version (tag/sha) in release notes and observability.

## Checklist

- [ ] Version scheme and source of truth documented.
- [ ] Tag format and release process defined.
- [ ] Changelog/release notes updated.
- [ ] Breaking changes have migration notes.
- [ ] Artifacts immutable and traceable.