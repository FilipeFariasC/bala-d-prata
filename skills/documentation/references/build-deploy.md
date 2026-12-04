# Build and Deploy Guide

## Purpose

A build/deploy guide documents how software is built, released, deployed, verified, and rolled back. It is a developer/operator handoff document.

## When to use

- New service/app/package with build or deploy workflow
- CI/CD pipeline changes affecting operators or developers
- Release handoff to humans or pipelines

## Required sections

| Section | Content |
|---|---|
| Overview | What is built/deployed and by whom |
| Prerequisites | Tools, access, credentials model, env |
| Build | Commands, artifacts, outputs |
| Configuration | Env vars, secrets source, feature flags |
| Deploy | Environments, steps, approvals, ordering |
| Verification | Smoke checks, health, dashboards, alerts |
| Rollback | Triggers, steps, data considerations |
| Troubleshooting | Common failures and fixes |
| Ownership | Team, on-call, escalation |

## Template

```markdown
# Build and Deploy: <service>

- Owner: <team>
- Last reviewed: YYYY-MM-DD
- Environments: dev/staging/prod

## Overview

## Prerequisites

## Build

```sh
# build command
```

Artifacts:
- ...

## Configuration

| Name | Required | Source | Description |
|---|---|---|---|

## Deploy

1. Pre-deploy checks
2. Deploy command/pipeline step
3. Post-deploy verification

## Verification

- [ ] Health endpoint
- [ ] Key metrics/logs
- [ ] Smoke test

## Rollback

- Trigger:
- Steps:
- Data/migration note:

## Troubleshooting

## Ownership / Escalation
```

## Guidelines

- Separate local build from remote deploy. Never include secrets.
- Document approvals/gates and who can execute.
- For CI/CD, link pipeline config and runbook.
- For IaC/K8s deploys, cross-reference `sysadmin`, `ci-cd-security`, `infrastructure-as-code`.
- Include expected artifact names and versions.

## Checklist

- [ ] Build command and artifact clear.
- [ ] Deploy steps and approvals explicit.
- [ ] Verification and rollback documented.
- [ ] No secrets or unsafe commands.
- [ ] Ownership/escalation present.
