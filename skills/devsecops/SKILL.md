---
name: devsecops
description: "Senior DevSecOps guidance for the secure SDLC: threat-modeling process, risk governance, control evidence, compliance mapping, and routing across the focused security skills. Use when coordinating security work across application, infrastructure, and CI/CD; detailed control design lives in `security`, privacy engineering in `privacy`, identity in `identity-auth-architect`, and platform mechanics in the focused skills."
---

# DevSecOps

Senior guidance for security engineering across the delivery lifecycle. This
skill is the process coordinator: it owns the secure SDLC workflow, risk
governance, and control evidence. Detailed control design belongs to focused
skills. It complements repository rules; it does not replace them. Apply
`core-design-values`, `engineering-practices`, `project-discipline`,
`quality-assurance`, `local-first`, and `docs`.

The authoritative boundary contract is `config/skill-boundaries.json`.

## Operating contract

1. **Discover before advising.** Identify stack, versions, trust boundaries,
   data flows, identities, secrets, supply chain, deployment targets, and
   regulatory constraints. Read existing IaC, pipelines, manifests, and
   runtime configuration.
2. **Coordinate the right skill.** Route each concern to its owner (see
   Skill routing); do not duplicate detailed guidance here.
3. **Design secure defaults at process level.** Require least privilege,
   deny by default, zero trust, isolation, short-lived credentials, defense
   in depth, and fail secure as acceptance criteria for every change.
4. **Implement as code.** Encode controls in IaC, policy, pipelines, and
   tests. Pin dependencies, sign artifacts, generate SBOMs, and keep
   secrets out of Git.
5. **Verify with evidence.** Run applicable SAST/DAST/SCA/secret/IaC/
   container scans, tests, and policy gates. Report commands, results, and
   what was not checked. Never claim unchecked security.
6. **Operate and respond.** Define logging, alerts, patching, rotation,
   drift detection, backup/DR, incident response, and postmortems.
7. **Control cost.** Apply `project-discipline` FinOps for costly deployed
   services (AWS, Cloudflare, DigitalOcean, Teleport, managed K8s/logging):
   estimate before deploy, set budgets/alerts, tag/own resources,
   right-size, set retention/quotas, and clean up idle/orphaned resources.
8. **Rootless by default.** Prefer rootless execution wherever possible.
   Document exceptions with compensating controls, owner, expiry, and
   rollback.

## Skill routing

Load the focused skill when the task is specific:

| Task | Skill | Notes |
|---|---|---|
| Threat modeling content, app hardening, crypto, secrets, runtime/audit, vuln triage | `security` | Control design owner |
| Personal data, minimization, consent, retention/erasure, DSRs, de-identification, redaction | `privacy` | Privacy engineering owner |
| Authentication, authorization, IAM, federation, tokens, sessions | `identity-auth-architect` | Identity owner |
| Docker/Podman/Compose/Swarm images, runtime, registry | `containers` | Platform mechanics |
| Kubernetes clusters, workloads, RBAC, admission, GitOps | `kubernetes` | Platform mechanics |
| OpenTofu/Terraform state, modules, plan/apply, policy | `infrastructure-as-code` | IaC mechanics |
| AWS/Cloudflare/DigitalOcean identity, network, logging, WAF | `cloud-security` | Cross-cloud baseline |
| GitLab CI, runners, SAST/DAST/SCA/secret scanning, SBOM/signing | `ci-cd-security` | Pipeline implementation |
| Teleport, short-lived access, RBAC, audit, machine identity | `zero-trust-access` | Teleport implementation |
| Outage, RCA, recovery, postmortems | `incident` | Operational response |

## Secure SDLC

- **Requirements:** data classification, security requirements, abuse cases,
  compliance obligations, and acceptance criteria.
- **Design:** threat model, trust boundaries, identity model, secret
  handling, logging, failure modes, and rollback.
- **Implementation:** secure coding, dependency hygiene, code review, no
  secrets in code/logs/tests, and minimal permissions.
- **Verification:** unit/integration/security tests, scanners, policy gates,
  and manual review for high-risk changes.
- **Release:** signed artifacts, SBOM/provenance, immutable builds,
  approvals for protected environments, and rollback plan.
- **Operate:** monitoring, alerting, patching, rotation, incident response,
  and lessons learned. Details: `references/secure-sdlc.md`.

## Threat modeling process

- Inventory assets, trust boundaries, entry points, dependencies, and
  privileged identities; use STRIDE and abuse cases; rate risk by
  likelihood and impact.
- The threat-modeling workflow, STRIDE checklist, and abuse-case method are
  owned by `security` (`security/references/threat-modeling.md`); this
  skill requires a current model as an SDLC gate.
- Risk rating, acceptance, and residual-risk governance: `references/risk.md`.

## Privacy in the SDLC

- Privacy engineering (classification, minimization, consent, retention,
  DSRs, de-identification, redaction, vendor/AI boundaries) is owned by
  `privacy`; require its checklist for changes touching personal data.
- This skill schedules the privacy review in the SDLC and records residual
  risk alongside security risk.

## Rootless policy

Rootless is default for local tools, CI jobs, containers, and build runners.
Rootful only when required by tool/kernel capability with no viable rootless
alternative; document exception with compensating controls, owner, expiry,
rollback.

- **Defaults:** rootless Podman/Docker; Pod Security `restricted` in K8s;
  rootless/ephemeral CI runners; non-root host agents where possible.
- **Common exceptions:** privileged build/host networking, Swarm
  orchestration, CNI/CSI/ingress/system components, legacy privileged
  Docker executor, host SSH/bootstrap. Apply compensating controls (no
  socket mount, minimal caps, mTLS/RBAC/admission/audit, isolated runners,
  short-lived creds/MFA).
- Details: `references/rootless-matrix.md`.

## Incident response and compliance

- **Detect/contain:** centralized logs/metrics/traces/audit/runtime alerts;
  revoke credentials, isolate workloads, block indicators, preserve
  evidence.
- **Eradicate/recover/learn:** patch root cause, rotate secrets, restore
  from trusted state, verify integrity; postmortem with corrective actions,
  owner, deadline, regression tests. Operational flow: `incident`.
- **Compliance:** map controls to applicable frameworks (CIS, SOC 2, ISO
  27001, PCI, HIPAA) only when relevant; collect evidence as normal
  delivery.
- Details: `references/incident-response.md`, `references/compliance.md`.

## Anti-patterns

- Long-lived cloud keys in CI or developer machines.
- Secrets in Git, container layers, Terraform state in plaintext, logs, or
  chat.
- `latest` images, unpinned actions/modules, unsigned artifacts, no SBOM.
- Privileged containers, Docker socket mounts, hostPath abuse, broad RBAC.
- Rootful CI runners shared across trust boundaries.
- Scanners enabled but ignored; blanket `allow_failure`; no triage owner.
- "Emulator passed" treated as proof of IAM/KMS/network/WAF security.
- Risk acceptance without owner, expiry, compensating control, or evidence.
- Security or privacy detail re-implemented here instead of routed to the
  owning skill.

## References

- `references/secure-sdlc.md` - SDLC stages and artifacts.
- `references/risk.md` - risk rating, acceptance, and registers.
- `references/rootless-matrix.md` - rootless defaults and exceptions.
- `references/incident-response.md` - IR process and evidence.
- `references/compliance.md` - framework mapping and evidence.
- `config/skill-boundaries.json` - boundary contract for all skills.
