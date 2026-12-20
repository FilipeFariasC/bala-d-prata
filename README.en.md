> Language: [Português (BR)](README.md) · **English**

# Bala D. Prata

A collection of **agents**, **commands**, **instructions**, and **skills** for
[OpenCode](https://opencode.ai), written in the tool's native formats.

## Features

- **OpenCode-native.** Agents, commands, skills, instructions, and configuration
  use OpenCode V2 formats directly.
- **One source of truth.** Canonical artifacts live in this repository; entry
  points are relative symlinks in a checkout or copies in a piped install.
- **Global or project scope.** Install for the user (`~/.config/opencode`) or
  into a project (`.opencode/`).
- **Safe re-application.** Existing entry points are replaced only after one
  confirmation for the whole operation, with backups on conflict.
- **Composable skills.** Agents load only the skills a task needs instead of
  carrying the entire catalog.
- **Local-first and offline.** Development rules and tests run without external
  services; cloud behavior is validated in sandboxes, never against production.
- **User-agnostic.** No assumptions about usernames, emails, hosts, or personal
  environment configuration.

## Agent flow

```mermaid
flowchart TD
    U[User request] --> ROUTER{Select entrypoint}

    ROUTER --> AMA[ama / explore<br/>read-only exploration]
    ROUTER --> SPEC[spec<br/>requirements]
    ROUTER --> ARCH[arch<br/>architecture]
    ROUTER --> DEV[dev<br/>implementation]
    ROUTER --> START[start-project<br/>project initiation]
    ROUTER --> REVIEW0[Specialist review<br/>privacy / sec / dba / sysadmin]

    START --> A1[ama / explore]
    START --> A2[spec]
    START --> A3[arch]
    START --> A4[sec / privacy]

    A1 --> PLAN[Decision-ready plan<br/>and scaffold manifest]
    A2 --> PLAN
    A3 --> PLAN
    A4 --> PLAN

    PLAN --> APPROVAL{User approval}
    APPROVAL --> SCAFFOLD[Approved scaffold]
    APPROVAL --> DEV
    APPROVAL --> SYS[sysadmin]
    APPROVAL --> DBA[dba]

    DEV --> TESTS[Tests and verification]
    SCAFFOLD --> TESTS
    SYS --> TESTS
    DBA --> TESTS

    TESTS --> DOCS[Documentation update]
    DOCS --> REVIEW[Final review gate]
    REVIEW --> DEPLOY[Deploy via approved<br/>human or CI/CD pipeline]
    DEPLOY --> DONE[Post-deploy verification<br/>and handoff]
```

Lifecycle: **Route → Analyze → Plan → Approve → Implement/Scaffold → Test →
Document → Review → Deploy → Verify/Handoff**.

Agents do not deploy to production by default. Deployment runs through an
approved human or protected pipeline, with rollback and post-deploy checks.

## Agents

| Agent | Purpose | Command |
|---|---|---|
| `ama` | Read-only questions, code exploration, debugging by reading | `/ama` |
| `spec` | Requirements, acceptance criteria, open questions, slicing | `/spec` |
| `arch` | Architecture options, decision record, contracts, risks | `/arch` |
| `start-project` | Project plan, exact scaffold manifest, approved non-app files | `/start-project` |
| `dev` | Risk assessment, implementation, verification, documentation | `/dev` |
| `privacy` | Independent read-only privacy and data-protection review | `/privacy` |
| `sec` | Independent read-only security review | `/sec` |
| `dba` | Database review or local-only development changes | `/dba` |
| `sysadmin` | CI/CD, containers, IaC, environments, observability, releases | `/sysadmin` |

`start-project` orchestrates read-only specialists (`ama`, `explore`, `spec`,
`arch`, `sec`, `privacy`) inside its own execution. It never delegates to
writing agents; `dev`, `sysadmin`, and `dba` are separate, later handoffs.

## Skills

### Engineering and project foundations

| Skill | Focus |
|---|---|
| `git` | GitLab Flow, dual remotes, commit conventions, safe pull/push. |
| `agent-vcs-isolation` | One isolated workspace per mutating subagent (worktree/workspace). |
| `mise` | Toolchains, tasks, locked installs, trust, sandboxing. |
| `node-package-manager` | pnpm/Yarn/npm detection, lockfiles, workspaces, CI installs. |
| `varlock` | `.env.schema`, typed env validation, secret plugins, leak detection. |
| `project-scaffolding` | Multi-language repository layouts, manifests, starter configs (incl. Node.js/TypeScript). |
| `project-todo` | One task file per task under `.opencode/todo`. |
| `design-patterns` | Pattern selection, refactoring paths, over-abstraction review. |
| `consortium` | IEEE/W3C/WHATWG/IETF/Ecma/Unicode standards selection and conformance. |
| `documentation` | README, specs, ADRs, runbooks, postmortems, diagrams. |
| `openspec-setup` | OpenSpec CLI setup, specs/changes, `.agents/skills/`, upgrade/validation. |
| `testing` | Acceptance/E2E tests from criteria, isolation, anti-flakiness. |
| `versioning` | SemVer/CalVer, API/schema compatibility, deprecation, releases. |
| `shell` | POSIX `sh` scripting and read-only Unix/BSD system analysis. |

### Web, UI, and brand

| Skill | Focus |
|---|---|
| `web-frontend` | Frontend policy: accessibility, CWV, SEO, forms, Hotwire integration. |
| `web-backend` | Backend policy: validation, auth/session/CSRF, SSR, data boundaries. |
| `html` | WHATWG HTML semantics, forms, media, tables, embedding, validation. |
| `css` | Cascade, layers, Flexbox/Grid, responsive, container queries, theming. |
| `javascript` | ECMAScript, modules, async/promises, DOM APIs, browser runtime. |
| `angular` | Angular components, signals, routing, forms, SSR, testing. |
| `vue` | Vue/Nuxt, Composition API, Pinia, router, SSR/hydration. |
| `svelte` | Svelte/SvelteKit, runes/stores, load, form actions, adapters. |
| `tailwind` | Tailwind v3/v4 config, tokens, variants, purge safety, migration. |
| `i18n` | ICU messages, plurals, CLDR formatting, RTL/bidi, routing, workflows. |
| `web-components` | Shadow DOM, slots, CSS parts, ARIA, custom elements, design systems. |
| `brand-identity` | Brand source of truth, `brand/` spec package, style tiles, tokens, UI/UX, logos/SVGs, email, microcopy. |
| `pwa` | Manifest, installability, service workers, offline, push, iOS constraints. |
| `bimi` | DMARC-gated email logos, SVG Tiny PS, DNS records, VMC/CMC. |

### APIs and contracts

| Skill | Focus |
|---|---|
| `http` | Semantics, headers, caching, cookies, retries, SSRF/CORS, middleware. |
| `rest` | Resource modeling, HATEOAS, pagination, problem details, versioning. |
| `graphql` | SDL, resolvers, DataLoader, query limits, Relay connections. |
| `rpc` | gRPC/Protobuf contracts, streaming, deadlines, resilience. |
| `openrpc` | OpenRPC/JSON-RPC, ConnectRPC, tRPC, Cap'n Proto contracts. |
| `soap-xml` | WSDL/XSD, SOAP envelopes/faults, WS-Security, XXE-safe parsing. |
| `realtime-streams` | WebSocket/SSE/streaming HTTP, heartbeats, backpressure, resume. |

### Cloud, infrastructure, and operations

| Skill | Focus |
|---|---|
| `aws` | AWS architecture, IaC, Well-Architected, IAM/VPC, cost, migration. |
| `gcp` | GCP architecture, OpenTofu, GKE, serverless, data pipelines. |
| `digitalocean` | App Platform, DOKS, databases, Spaces, VPC/load balancers. |
| `cloudflare` | cf-first Workers/Pages, D1/R2/KV/DO/Queues, Zero Trust, WAF. |
| `cloud-security` | Cloud identity, network, encryption, logging, WAF/CDN, secrets. |
| `infrastructure-as-code` | OpenTofu/Terraform modules, state, workspaces, drift, policy. |
| `containers` | Docker/Podman builds, runtime, registries, Compose, Swarm. |
| `kubernetes` | Cluster/workload hardening, RBAC, network policy, GitOps. |
| `network` | VPC/VNet, routing, segmentation, DNS, load balancing, hybrid links. |
| `ci-cd-security` | Pipeline hardening, OIDC, SAST/DAST/SCA, SBOM, signing. |
| `zero-trust-access` | Teleport access for SSH, Kubernetes, databases, apps. |
| `incident` | Outage triage, RCA, logs/metrics/traces, postmortems. |

### Security, privacy, and identity

| Skill | Focus |
|---|---|
| `devsecops` | Secure SDLC process, risk governance, control evidence, routing across security skills. |
| `security` | Threat modeling, hardening, cryptography, secrets, runtime defense, vulnerability triage. |
| `privacy` | Personal data governance: classification, minimization, consent, retention/erasure, DSRs, PII redaction. |
| `identity-auth-architect` | OAuth/OIDC/SAML, SSO, JWT, passkeys/WebAuthn, IdPs. |

### Languages, frameworks, and application architecture

| Skill | Focus |
|---|---|
| `java` | Vanilla Java 8–25, JDK patterns, concurrency, JVM diagnostics. |
| `spring` | Spring Framework/Boot, Web, Data, Security, Cloud, Batch, messaging. |
| `gradle` | Kotlin DSL, Version Catalogs, build-logic, toolchains, Configuration Cache. |
| `golang` | Idiomatic Go services, libraries, CLIs, concurrency, error handling. |
| `python` | Senior Python 3: typing, architecture, concurrency, security, testing. |
| `godot` | Godot 4.x, typed GDScript, composition, game patterns, performance. |
| `nestjs` | Modules/DI, controllers, DTO validation, guards, interceptors, testing. |
| `ruby` | Language idioms, gems/Bundler, RSpec/Minitest, RuboCop, security. |
| `rails` | MVC, Active Record, migrations, jobs, mailers, Cable, Hotwire, upgrades. |
| `reactive` | RxJS and WebFlux/Reactor streams, backpressure, schedulers. |
| `multitenant` | Tenant isolation, data partitioning, control/application planes. |

### Data and databases

| Skill | Focus |
|---|---|
| `dba` | Schema/migrations, indexes and plans, locking, RLS, operational health. |

### Read-only exploration

| Skill | Focus |
|---|---|
| `ama` | Ask Me Anything: explain code and debug by reading, never editing. |

## Development rules

The `instructions/` files are the main rules of development. They are loaded
through `instructions` in `config/opencode.jsonc`:

| Instruction | Role |
|---|---|
| `core-design-values` | Clean code, architecture boundaries, SOLID, DRY, API fluency, design patterns. |
| `engineering-practices` | Security, privacy, standards, troubleshooting, scalability, testing, CS fundamentals. |
| `project-discipline` | Scope, ownership, change control, reversibility, delivery, collaboration. |
| `docs` | Documentation is mandatory for every change, with a pattern per case. |
| `local-first` | Applications and tests run locally and offline without external dependencies. |
| `quality-assurance` | Tests, self review, design review, risk management, observability per change. |
| `agent-orchestration` | Contract-first fan-out, vertical slices, ownership, handoff, integration. |

The Git/GitLab workflow lives in the `git` skill and loads on demand.

## Installation

Requires OpenCode V2. The installer never uses `sudo`.

```sh
./install.sh            # global (default)
./install.sh --project  # project-local .opencode/
./install.sh --copy     # copy instead of symlink
./install.sh --help     # all options
```

Or through npm:

```sh
npm install --global @filipefariasc/silver-bullet
silver-bullet install --project
```

OpenSpec is optional and installed separately. The `openspec-setup` skill uses
the official OpenSpec CLI and does not bundle it.

For this repository's own checkout:

```sh
./setup/opencode.sh
./setup/opencode.sh --clean   # remove managed dangling symlinks
```

## Usage

| Command | What it does |
|---|---|
| `/ama <question>` | Read-only answer or exploration. |
| `/spec <request>` | Turn an ambiguous request into requirements with testable criteria. |
| `/arch <request>` | Compare options and propose a decision, contracts, risks, slicing. |
| `/start-project <request>` | Plan a project and scaffold only approved non-application files (opt-in TS baseline modules). |
| `/dev <request>` | Assess risk, implement, verify, document, report evidence. |
| `/todo <task>` | Add or move a task file under `.opencode/todo`. |
| `/privacy <diff>` | Independent privacy review. |
| `/sec <diff>` | Independent security review. |
| `/dba <review\|develop>` | Database audit or local-only database changes. |
| `/sysadmin <request>` | Prepare CI/CD, containers, IaC, observability, and releases without remote deploys. |

`@ama` (and other skill names) loads a skill explicitly in any session.

## License

Mozilla Public License 2.0 (MPL-2.0). See [LICENSE](LICENSE).
