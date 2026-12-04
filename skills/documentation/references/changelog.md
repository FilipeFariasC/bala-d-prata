# Changelog

## Purpose

A changelog records notable, user-facing or operationally relevant changes per release. It is for humans, not a git log dump.

## When to use

- Projects that release versions, packages, services, or user-visible changes
- When users/operators need to understand what changed, migration impact, and risks

## Format

Follow [Keep a Changelog](https://keepachangelog.com/) and [SemVer](https://semver.org/) when applicable.

## Required sections

- `Unreleased`
- Versioned releases: `## [x.y.z] - YYYY-MM-DD`
- Categories as needed: `Added`, `Changed`, `Deprecated`, `Removed`, `Fixed`, `Security`

## Template

```markdown
# Changelog

All notable changes to this project will be documented in this file.

## [Unreleased]

### Added

- ...

### Changed

### Fixed

### Security

## [1.2.0] - 2026-12-03

### Added

- Added ...

### Changed

- Changed ...
```

## Entry style

- Write from user/operator perspective.
- Start with verb: Added, Fixed, Changed, Removed, Deprecated, Secured.
- Include migration/impact note when relevant.
- Link issue/PR/ADR when useful.
- Group by release, not by commit.

## Checklist

- [ ] Entries are notable and understandable.
- [ ] Breaking changes clearly marked.
- [ ] Security fixes described safely (no exploit recipe before remediation).
- [ ] Dates/versions correct.
- [ ] Unreleased section maintained.
- [ ] Not a raw commit log.

## Anti-patterns

- Dumping every commit message.
- Missing migration notes for breaking changes.
- Vague entries like "misc fixes".
- Publishing security details unsafely.
