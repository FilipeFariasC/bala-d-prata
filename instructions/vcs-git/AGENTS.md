# VCS: Git (GitLab Flow)

This rule applies to Git repositories when no stricter repository-specific
standard overrides it. It extends `project-discipline` with Git and GitLab
conventions.

## Remotes

- Configure at least two remotes: `gitlab` pointing to GitLab (the primary
  source of truth) and `github` pointing to GitHub.
- Also configure `origin` with push URLs for both GitLab and GitHub, so
  `git push origin` updates both destinations.
- Push every change to both destinations; do not leave either behind.
- Do not force-push shared branches without explicit approval.

## Pull order

- Do not pull on every change: pull only when the user asks or when a push is
  rejected because the remote has diverged.
- When the trigger occurs, apply this order only if the local repository has
  both remotes configured.
- If they are not configured, configure them only when the user asks; do not
  assume or create remotes silently.
- Pull from `gitlab` first; resolve any conflicts and verify the result.
- Then pull from `github`, even if only one remote rejected the push; resolve
  any conflicts and verify again.
- Treat GitLab as the priority when the two remotes disagree.
- After resolving, push the result to both destinations.

## Commit messages

- Use the format `${type}: ${description}`.
- Use only these types: `feature`, `fix`, `docs`, `testing`, `perf`, `cicd`.
- Keep the `${type}: ${description}` message within 50 characters.
- Put detailed explanations in additional `-m` arguments, not in the subject.

## GitLab Flow (environment branches)

- Use `main` as the integration branch; do not use a `develop` branch.
- Use these branch prefixes only: `feature/`, `fix/`, `docs/`, `testing/`,
  `perf/`, `cicd/`, `release/`, `hotfix/`.
- Name branches as `<prefix>/<short-description>` and delete them after merge.
- Create `feature/`, `fix/`, `docs/`, `testing/`, `perf/`, and `cicd/` branches
  from `main` and merge them back into `main` through a merge request with
  review and passing CI.
- Create `release/<version>` branches from `main` when stabilizing a version;
  apply only release-related fixes there and merge them back into `main`.
  Do not promote environment branches from a release branch.
- Maintain `pre-production` and `production` as environment branches.
- Promote changes upstream-first: `main` -> `pre-production` -> `production`.
  Do not skip an environment unless an emergency hotfix explicitly requires it.
- For hotfixes, create a `hotfix/<description>` branch from the affected
  environment branch, merge it into that environment, then merge it back
  upstream (`production` -> `pre-production` -> `main`) so `main` stays the
  source of truth.
- Do not commit directly to `main` or to environment branches; integrate every
  change through the branch type that matches its purpose.
- Resolve conflicts locally, verify after each merge, and push the result to
  both remotes.
