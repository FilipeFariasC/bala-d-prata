# IaC Documentation

## Purpose

IaC documentation explains how infrastructure modules/stacks are structured, used, secured, and operated. It complements the IaC code, not replaces it.

## When to use

- Terraform/OpenTofu modules and stacks
- Kubernetes manifests/Helm charts with operational inputs
- Any infra component others must plan, apply, review, or operate

## Required sections

| Section | Content |
|---|---|
| Purpose | What the module/stack manages |
| Requirements | Tool versions, providers, permissions |
| Inputs | Variables/parameters with type, default, description |
| Outputs | Values exposed and their consumers |
| Usage/example | Minimal working example |
| State/backend | Backend, locking, encryption, ownership |
| Security | IAM, secrets, network exposure, encryption |
| Cost/FinOps | Cost drivers, budgets/alerts, sizing notes |
| Operations | Plan/apply flow, drift, rollback, destroy cautions |
| References | Related ADRs, runbooks, diagrams |

## Template

```markdown
# <module/stack>

## Purpose

## Requirements

| Name | Version |
|---|---|

## Usage

```hcl
module "example" {
  source = "..."
}
```

## Inputs

| Name | Type | Required | Default | Description |
|---|---|---:|---|---|

## Outputs

| Name | Description | Sensitive |
|---|---|---:|

## State and Security

- Backend:
- Encryption/locking:
- IAM/permissions:
- Secrets handling:

## Cost

- Main cost drivers:
- Budgets/alerts:

## Operations

- Plan/apply workflow:
- Drift detection:
- Rollback/destroy cautions:

## References
```

## Guidelines

- Keep generated sections (inputs/outputs) in sync with `terraform-docs` if used.
- Document blast radius and destructive behavior.
- Never document real secrets; describe secret sources.
- Link to runbooks for apply/rollback/incident procedures.
- Cross-reference `infrastructure-as-code` for technical controls.

## Checklist

- [ ] Inputs/outputs accurate.
- [ ] Example is minimal and valid.
- [ ] Security/state/cost documented.
- [ ] Destructive operations warned.
- [ ] Ownership and operational links present.
