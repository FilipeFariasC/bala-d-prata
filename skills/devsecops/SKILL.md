---
name: devsecops
description: "Senior DevSecOps guidance for secure SDLC, threat modeling, risk management, supply chain security, secrets, identity, privacy by design, rootless-by-default policy, incident response, and compliance. Use when designing, reviewing, or operating secure software delivery across containers, Kubernetes, IaC, cloud, CI/CD, or zero-trust access."
---

# DevSecOps

Senior guidance for security engineering across the delivery lifecycle. This
skill complements repository rules; it does not replace them. Apply
`core-design-values`, `engineering-practices`, `project-discipline`,
`quality-assurance`, `local-first`, and `docs`.

## Operating contract

1. **Discover before advising.** Identify stack, versions, trust boundaries,
   data flows, identities, secrets, supply chain, deployment targets, and
   regulatory constraints. Read existing IaC, pipelines, manifests, and runtime
   configuration.
2. **Model threats and risk.** State assets, actors, entry points, abuse cases,
   and impact. Use STRIDE/attack trees where useful. Record assumptions and
   unknowns.
3. **Design secure defaults.** Prefer least privilege, deny by default, zero
   trust, isolation, short-lived credentials, defense in depth, and fail secure.
4. **Implement as code.** Encode controls in IaC, policy, pipelines, and tests.
   Pin dependencies, sign artifacts, generate SBOMs, and keep secrets out of Git.
5. **Verify with evidence.** Run applicable SAST/DAST/SCA/secret/IaC/container
   scans, tests, and policy gates. Report commands, results, and what was not
   checked. Never claim unchecked security.
6. **Operate and respond.** Define logging, alerts, patching, rotation, drift
   detection, backup/DR, incident response, and postmortems.
7. **Control cost.** Apply `project-discipline` FinOps for costly deployed
   services (AWS, Cloudflare, DigitalOcean, Teleport, managed K8s/logging):
   estimate before deploy, set budgets/alerts, tag/own resources, right-size,
   set retention/quotas, and clean up idle/orphaned resources.
8. **Rootless by default.** Prefer rootless execution wherever possible.
   Document exceptions with compensating controls, owner, expiry, and rollback.

## Skill routing

Load the focused skill when the task is specific:

| Task | Skill | Key references |
|---|---|---|
| Docker/Podman/Compose/Swarm images, runtime, registry | `containers` | `containers/references/*.md` |
| Kubernetes clusters, workloads, RBAC, admission, GitOps | `kubernetes` | `kubernetes/references/*.md` |
| OpenTofu/Terraform state, modules, plan/apply, policy | `infrastructure-as-code` | `infrastructure-as-code/references/*.md` |
| AWS/Cloudflare/DigitalOcean identity, network, logging, WAF | `cloud-security` | `cloud-security/references/*.md`, including `ministack.md` |
| GitLab CI, runners, SAST/DAST/SCA/secret scanning, SBOM/signing | `ci-cd-security` | `ci-cd-security/references/*.md` |
| Teleport, short-lived access, RBAC, audit, machine identity | `zero-trust-access` | `zero-trust-access/references/*.md` |

## Secure SDLC

- **Requirements:** data classification, security requirements, abuse cases,
  compliance obligations, and acceptance criteria.
- **Design:** threat model, trust boundaries, identity model, secret handling,
  logging, failure modes, and rollback.
- **Implementation:** secure coding, dependency hygiene, code review, no secrets
  in code/logs/tests, and minimal permissions.
- **Verification:** unit/integration/security tests, scanners, policy gates, and
  manual review for high-risk changes.
- **Release:** signed artifacts, SBOM/provenance, immutable builds, approvals for
  protected environments, and rollback plan.
- **Operate:** monitoring, alerting, patching, rotation, incident response, and
  lessons learned. Details: `references/secure-sdlc.md`.

## Privacy by design

- **Identify data.** Inventory personal and special-category data (health,
  biometric, genetic, children's, financial, precise location, racial/ethnic,
  political, religious), purposes, flows, processors, transfers, and retention.
- **Minimize and limit purpose.** Collect only what is necessary for an explicit,
  legitimate purpose; no incompatible reuse without a new lawful basis.
- **Lawful basis and consent.** Define basis before collection. When consent is
  used, require freely given, specific, informed, unambiguous consent and easy
  withdrawal; no dark patterns.
- **Rights and lifecycle.** Design access, rectification, erasure, restriction,
  portability, objection, and consent withdrawal flows. Define retention,
  deletion/anonymization, backup handling, and processor deletion.
- **Sharing and transfers.** Assess subprocessors, DPAs, breach notification,
  audit/deletion rights, and cross-border transfer mechanisms; respect
  localization constraints.
- **Tracking and telemetry.** Gate non-essential analytics/tracking behind valid
  consent where required; minimize identifiers; no PII/secrets in logs,
  traces, metrics, or analytics.
- **Verify.** Test consent gating, retention/deletion, DSR flows, tenant
  isolation, redaction, and third-party sharing. High-risk processing needs
  privacy review/DPIA and recorded residual risk. Not legal advice.
  Details: `references/privacy.md`.

## Threat modeling and risk

- Identify assets, trust boundaries, entry points, dependencies, and privileged
  identities.
- Use STRIDE for common threats: spoofing, tampering, repudiation, information
  disclosure, denial of service, elevation of privilege.
- Rate risk by likelihood and impact; prioritize by exploitability and blast
  radius.
- Record mitigations, residual risk, owner, and review date. Risk acceptance must
  be explicit, time-bounded, and approved.
- Revisit the model when architecture, data flow, auth, dependencies, or
  exposure changes. Details: `references/threat-modeling.md`, `references/risk.md`.

## Identity, secrets, and supply chain

- **Identity:** least privilege, separation of duties, short-lived credentials,
  MFA where applicable, no shared accounts, auditable access.
- **Secrets:** never in Git, images, logs, artifacts, or URLs. Use secret
  managers/vaults, rotation, scoped tokens, and immediate revoke/rotate on
  exposure. Details: `references/secrets.md`.
- **Supply chain:** pin versions/digests, commit lockfiles, verify provenance,
  generate SBOMs, sign artifacts/images, use trusted registries, and patch known
  vulnerabilities. Details: `references/supply-chain.md`.

## Rootless policy

Rootless is the default for local tools, CI jobs, containers, and build
runners. Use rootful execution only when the tool or kernel capability requires
it and a rootless alternative is not viable.

| Area | Default | Common exception | Compensating controls |
|---|---|---|---|
| Container build/run | Rootless Podman/Docker | Privileged build, host networking | No socket mount, isolated VM, minimal caps, scan/sign |
| Docker Swarm | Rootful only | Swarm orchestration | mTLS, node hardening, least privilege, prefer K8s/k3s |
| Kubernetes | Pod Security `restricted` | CNI/CSI/ingress/system components | Namespace isolation, audit, RBAC, admission, node hardening |
| CI runners | Rootless/ephemeral | Legacy privileged Docker executor | Isolated runner, no shared runners, no socket, short-lived creds |
| Host access | Non-root agent where possible | Host SSH/bootstrap | MFA, short TTL certs, audit, break-glass, minimal sudo |

Details: `references/rootless-matrix.md`.

## Incident response and compliance

- **Detect:** centralized logs, metrics, traces, audit events, runtime alerts.
- **Contain:** revoke credentials, isolate workloads, block indicators, preserve
  evidence.
- **Eradicate/recover:** patch root cause, rotate secrets, restore from trusted
  state, verify integrity.
- **Learn:** postmortem, corrective actions, owner, deadline, regression tests.
- Map controls to applicable frameworks (CIS, SOC 2, ISO 27001, PCI, HIPAA) only
  when relevant; collect evidence as part of normal delivery.
  Details: `references/incident-response.md`, `references/compliance.md`.

## Anti-patterns

- Long-lived cloud keys in CI or developer machines.
- Secrets in Git, container layers, Terraform state in plaintext, logs, or chat.
- `latest` images, unpinned actions/modules, unsigned artifacts, no SBOM.
- Privileged containers, Docker socket mounts, hostPath abuse, broad RBAC.
- Rootful CI runners shared across trust boundaries.
- Scanners enabled but ignored; blanket `allow_failure`; no triage owner.
- "Emulator passed" treated as proof of IAM/KMS/network/WAF security.
- Risk acceptance without owner, expiry, compensating control, or evidence.
