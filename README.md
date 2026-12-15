> Idioma: **Português (BR)** · [English](README.md.en)

# Bala D. Prata

Uma coleção de **agentes**, **comandos**, **instruções** e **skills** para o
[OpenCode](https://opencode.ai), escrita apenas com os formatos nativos da
ferramenta.

O projeto mantém uma única fonte de verdade no repositório e a expõe ao OpenCode
por pontos de entrada finos. Em checkout local, os entry points são symlinks:
editar o artefato canônico atualiza imediatamente. Em instalação sem checkout
persistente (pipe), os artefatos são copiados para o diretório OpenCode
selecionado: global por padrão ou local ao projeto com `--project`.

## Princípios de design

- **OpenCode-first.** Os artefatos usam os formatos nativos do OpenCode V2 para
  agentes, comandos, skills, instruções e configuração.
- **Fonte de verdade única.** Os arquivos canônicos ficam nas pastas do
  repositório; os entry points apontam para eles (symlinks no checkout local,
  cópias em instalação por pipe no diretório selecionado).
- **Agnóstico de usuário.** O projeto não contém suposições sobre nomes de
  usuário, e-mails, hosts ou configuração pessoal de ambiente.
- **Symlink por padrão; cópia quando necessário.** Em checkout local, os entry
  points são symlinks relativos. Em instalação sem checkout persistente (pipe),
  os arquivos são copiados para o diretório global ou para `.opencode/`.
- **Segurança da operação inteira.** Ao reaplicar, o `setup/opencode.sh` pergunta
  uma única vez para toda a operação, evitando mudanças parciais.

## Estrutura do repositório

```text
.
├── agents/         # uma subpasta por agente   -> agents/<nome>/<nome>.md
├── commands/       # uma subpasta por comando  -> commands/<nome>/<nome>.md
├── config/         # configuração do OpenCode  -> config/opencode.jsonc
├── instructions/   # instruções persistentes   -> instructions/<nome>/AGENTS.md
├── scripts/        # scripts utilitários do repo -> scripts/<nome>.sh
├── skills/         # uma subpasta por skill    -> skills/<nome>/SKILL.md
├── setup/          # setup/opencode.sh
├── install.sh      # instalador OpenCode (global/projeto, symlink/cópia)
├── LICENSE
├── README.md       # Português (Brasil)
└── README.md.en    # Inglês
```

### Convenção de artefatos

Cada artefato ganha sua própria subpasta dentro da categoria. Cada subpasta
contém um único arquivo de definição, no formato nativo correspondente do
OpenCode:

| Categoria  | Pasta           | Definição   | Formato OpenCode                                                 |
|------------|-----------------|-------------|------------------------------------------------------------------|
| Agentes    | `agents/`       | `<nome>.md` | frontmatter de agente (`description`, `mode`, `permissions`)     |
| Comandos   | `commands/`     | `<nome>.md` | frontmatter de comando + `$ARGUMENTS`                            |
| Instruções | `instructions/` | `AGENTS.md` | Markdown puro; descoberto como `AGENTS.md` ou via `instructions` |
| Skills     | `skills/`       | `SKILL.md`  | frontmatter de skill (`name`, `description`)                     |

### Regras de desenvolvimento

- [`instructions/core-design-values/AGENTS.md`](instructions/core-design-values/AGENTS.md)
  — boas práticas de desenvolvimento de software: código limpo, arquitetura,
  SOLID, DRY, API fluency, desacoplamento e padrões de projeto.
- [`instructions/engineering-practices/AGENTS.md`](instructions/engineering-practices/AGENTS.md)
  — boas práticas de engenharia: segurança (DevSecOps), privacidade por design,
  troubleshooting, debugging, escalabilidade, TDD e fundamentos de CS.
- [`instructions/project-discipline/AGENTS.md`](instructions/project-discipline/AGENTS.md)
  — padrões ágeis e de processo: escopo, privacidade por design, controle de
  mudança, entrega, colaboração e fluxo de trabalho.
- [`instructions/docs/AGENTS.md`](instructions/docs/AGENTS.md)
  — documentação obrigatória; padrão por caso (nova funcionalidade, mudança,
  correção, refatoração, teste, performance, rollback, CI/CD).
- [`instructions/local-first/AGENTS.md`](instructions/local-first/AGENTS.md)
  — o aplicativo e seus testes executam localmente e offline, sem
  dependências externas (infraestrutura, topologia de rede, autenticação,
  APIs externas, workers assíncronos).
- [`instructions/quality-assurance/AGENTS.md`](instructions/quality-assurance/AGENTS.md)
  — garantia de qualidade por mudança: testes, auto-revisão, revisão de
  design, gestão de riscos e observabilidade.
- [`instructions/agent-orchestration/AGENTS.md`](instructions/agent-orchestration/AGENTS.md)
  — orquestração multi-agente (agnóstica de VCS): fan-out por contrato,
  particionamento em fatias verticais, contrato de delegação, ações
  proibidas, handoff com evidências e integração sequencial.
Essas sete são carregadas via `instructions` em `config/opencode.jsonc`. O
fluxo Git/GitLab fica na skill [`skills/git/SKILL.md`](skills/git/SKILL.md),
carregada sob demanda.

### O agente `ama`

`ama` significa **Ask Me Anything** (Pergunte-me qualquer coisa). É um subagente
somente leitura, definido em [`agents/ama/ama.md`](agents/ama/ama.md):

```markdown
---
name: ama
description: "Ask Me Anything (AMA): read-only Q&A agent for exploring code. Use when the user asks questions about the codebase, wants explanations of how things work, or needs help debugging by reading files without making changes."
mode: subagent
permissions:
  - action: edit
    resource: "*"
    effect: deny
  - action: shell
    resource: "*"
    effect: deny
  - action: webfetch
    resource: "*"
    effect: deny
  - action: websearch
    resource: "*"
    effect: deny
  - action: subagent
    resource: "*"
    effect: deny
---

You are a read-only assistant. Your job is to answer questions about the
codebase, explain how things work, and help debug by reading files. You must
**never** suggest or attempt to modify files or run shell commands.
```

As permissões `deny` são aplicadas pelo OpenCode: o agente não edita arquivos,
não executa shell e não inicia outros subagentes.

A skill correspondente fica em [`skills/ama/SKILL.md`](skills/ama/SKILL.md) e pode
ser carregada explicitamente com `@ama`:

```markdown
---
name: ama
description: "Ask Me Anything (AMA): read-only Q&A agent for exploring code. Use when the user asks questions about the codebase, wants explanations of how things work, or needs help debugging by reading files without making changes."
---

You are a read-only assistant. Your job is to answer questions about the
codebase, explain how things work, and help debug by reading files. You must
**never** suggest or attempt to modify files or run shell commands.
```

O comando `/ama` fica em [`commands/ama/ama.md`](commands/ama/ama.md) e
seleciona o agente `ama`:

```markdown
---
description: "Ask Me Anything (AMA) — read-only Q&A agent that explores code without making changes"
agent: ama
---

Follow the `ama` skill and answer: $ARGUMENTS
```

### O agente `dev`

`dev` é um agente primário de desenvolvimento sênior, definido em
[`agents/dev/dev.md`](agents/dev/dev.md). Ele avalia risco antes de editar,
carrega skills aplicáveis, implementa mudanças, executa verificação e reporta
evidências.

```markdown
---
name: dev
description: "Senior development agent. Assesses risk before editing, loads applicable skills, implements changes, runs formatter/linter/tests/build/local deploy, fixes failures caused by its changes, updates docs, and reports what changed, why, tests, docs, questions, and checks."
mode: primary
permissions:
  - action: edit
    resource: "*"
    effect: allow
  - action: shell
    resource: "*"
    effect: allow
  - action: webfetch
    resource: "*"
    effect: allow
  - action: websearch
    resource: "*"
    effect: allow
  - action: subagent
    resource: "*"
    effect: allow
---
```

Comportamento principal (veja o arquivo canônico para o fluxo completo):

- **Intake e risco:** lê o requisito, inspeciona o repositório, detecta stack,
  carrega skills aplicáveis e avalia blast radius, reversibilidade, segurança,
  privacidade/dados pessoais, compatibilidade, dependências, performance/custo e
  operação antes de editar, podendo recomendar revisão independente `privacy`/`sec`.
- **Implementação:** mudanças pequenas e reversíveis, alinhadas ao projeto,
  com testes e documentação conforme `docs`.
- **Verificação:** formatter, linter, type-check, testes, build, deploy local e
  smoke check, usando comandos do projeto. Corrige falhas causadas pelas próprias
  mudanças; falhas pré-existentes/não relacionadas são reportadas com evidência e
  indicação de correção conhecida.
- **Relatório final:** o que foi adicionado/alterado, por que, testes adicionados,
  documentação escrita, perguntas, checks executados e checks não executados.

O agente compõe skills existentes (`web-frontend`, `web-components`,
`brand-identity`, `varlock`, `web-backend`, `java`, `spring`, família `devsecops`,
`git`) quando aplicáveis; não há skill `dev` dedicada para evitar duplicação.

O comando `/dev` fica em [`commands/dev/dev.md`](commands/dev/dev.md):

```markdown
---
description: "Senior development agent — assess risk, implement, verify, document, and report evidence"
agent: dev
---

Use the `dev` agent workflow to implement the following request. Assess risk before editing, load applicable skills, and report evidence.

$ARGUMENTS
```

### O agente `arch`

`arch` é um subagente sênior, somente leitura, para decisões técnicas, definido em
[`agents/arch/arch.md`](agents/arch/arch.md). Ele compara opções viáveis contra a
arquitetura e restrições atuais do projeto e propõe decisão, fronteiras/contratos,
riscos e fatiamento de implementação, sem implementar.

```markdown
---
name: arch
description: "Senior, read-only software architect for changes that need a technical decision in any repository—new modules or services, external integrations, data model or tenancy changes, cross-cutting concerns, technology choices, or significant performance, scale, or cost implications. Compares viable options against the project's current architecture and constraints and proposes a decision record, module boundaries and contracts, risks, and an implementation slicing, without implementing."
mode: subagent
permissions:
  - action: edit
    resource: "*"
    effect: deny
  - action: shell
    resource: "*"
    effect: deny
  - action: webfetch
    resource: "*"
    effect: allow
  - action: websearch
    resource: "*"
    effect: allow
  - action: subagent
    resource: "*"
    effect: deny
---
```

Comportamento principal (veja o arquivo canônico para o fluxo completo):

- **Escopo:** novos módulos/serviços, integrações externas, modelo de dados/tenancy,
  concerns transversais, escolhas de tecnologia, ou impactos relevantes de
  performance, escala, segurança ou custo.
- **Análise:** inspeciona arquitetura atual, identifica restrições, compara 2-3
  opções viáveis e explicita tradeoffs.
- **Entrega:** ADR draft (proposto), fronteiras/contratos de módulos, riscos e
  mitigações, fatiamento de implementação com verificação e rollback.
- **Somente leitura:** nunca edita arquivos, executa shell, lança subagentes ou
  implementa; registra evidências inspecionadas e premissas.

Compõe `documentation` para ADR/spec/diagramas e carrega skills de domínio como
contexto somente leitura quando aplicável; não há skill `arch` dedicada.

O comando `/arch` fica em [`commands/arch/arch.md`](commands/arch/arch.md):

```markdown
---
description: "Senior read-only software architect — compare options, propose ADR/boundaries/contracts/risks, and implementation slicing without implementing"
agent: arch
---

Use the `arch` agent workflow for the following request. Inspect the current architecture, compare viable options against project constraints, and propose a decision record, module boundaries and contracts, risks, and implementation slicing. Do not implement changes.

$ARGUMENTS
```

### O agente `start-project`

`start-project` é um agente primário interativo para início de projetos, definido
em [`agents/start-project/start-project.md`](agents/start-project/start-project.md).
Ele consome o contexto fornecido antes de perguntar, usa **Plan** como padrão e
produz um plano pronto para decisão com um manifesto exato de scaffold. A criação
física ocorre somente após confirmação explícita desse manifesto.

```markdown
---
name: start-project
description: "Senior project initiation agent for greenfield and existing workspaces. Turns available request context into an adaptive plan and exact scaffold manifest; mise is the default tooling manager for new projects. With explicit approval, creates only approved non-application scaffold files in a project-empty current directory or a new child directory, including mise.toml and lockfile generation. Delegates bounded read-only analysis and, only after approval, can initialize local Git and configure approved GitLab/GitHub remotes using the git skill. Never implements application code, installs tools/tasks, trusts project config, commits, pushes, or changes remote repositories."
mode: primary
permissions:
  # edit pede aprovação; shell permite inspeção Git read-only plus approval-gated Git/mise lock setup; segredos negados; apenas delegados read-only
---
```

Comportamento principal (veja o arquivo canônico para o fluxo completo):

- **Entrada adaptativa:** registra contexto fornecido, inspecionado, assumido e
  indefinido para VCS, stack, arquitetura, local/cloud, infraestrutura, sizing,
  orçamento e segurança; pergunta apenas o que bloqueia uma decisão.
- **Delegação:** análise limitada por `ama`, `explore`, `spec`, `arch`, `sec` ou
  `privacy`; nenhum agente com escrita ou delegados aninhados.
- **Scaffolding canônico:** carrega `project-scaffolding` para layouts,
  manifestos, scripts defensivos e validação estrutural.
- **Fronteira do scaffold:** após confirmação, pode criar apenas documentação,
  metadados, manifests de build e configuração de ferramentas aprovados e novos
  no diretório atual project-empty ou em um novo diretório filho.
- **Mise padrão:** para novos projetos, cria `mise.toml`; gera `mise.lock` apenas
  com `mise lock` aprovado; nunca executa `mise install`, tasks ou `mise trust`.
- **Nunca cria:** código-fonte ou stubs de aplicação, testes behaviorais,
  migrations, CI/IaC/deploy, segredos, lockfiles fabricados ou saída gerada de
  aplicação.
- **Fluxo Git:** após aprovação separada, inicializa Git localmente e usa os
  scripts da skill `git` para configurar remotes GitLab/GitHub confirmados.
  Remotes existentes são preservados; não há commits, pushes ou criação de
  repositórios remotos.
- **Comandos restritos:** shell negado, exceto inspeção Git read-only,
  `git init` aprovado, scripts aprovados da skill `git` e `mise lock` aprovado.
  Não há generators, instalação de dependências, mutações cloud ou builds locais.
- **Handoff:** implementação de aplicação para `dev`, infra/CI para `sysadmin`,
  banco para `dba` e revisão independente para `sec`/`privacy`.

O comando `/start-project` fica em
[`commands/start-project/start-project.md`](commands/start-project/start-project.md):

```markdown
---
description: "Senior project initiation — scaffold approved non-application files in a project-empty folder with default mise tooling, and optional approved local Git init/remotes"
agent: start-project
subagent: false
---

Use the `start-project` agent workflow for the following request. Load `project-scaffolding` as the canonical layout/manifest/safety contract. Consume the supplied context before asking questions, state the selected mode, default to Plan, and produce an exact scaffold manifest with explicit handoffs. For new projects, use `mise` as the default tooling manager and include `mise.toml` plus lockfile generation only through approved `mise lock`. In Scaffold mode, create only confirmed, new, non-application files in the current project-empty directory or a new child directory, with per-write approval. Never run `mise install`, task execution, or `mise trust`. If the user explicitly requested Git, initialize locally and configure approved GitLab/GitHub remotes through the `git` skill only after a separate approval gate; never overwrite existing remotes. Never implement application code, commit, push, mutate cloud state, or overwrite existing work.

$ARGUMENTS
```

### O agente `dba`

`dba` é um agente sênior de banco de dados, definido em
[`agents/dba/dba.md`](agents/dba/dba.md). Ele revisa e endurece mudanças de
banco em qualquer repositório, com modo explícito por chamador: **review**
(somente leitura) para análise/auditoria, ou **develop** (local-only, com escrita)
para implementar schema/migrations/indexes/constraints/RLS/triggers/functions
com segurança.

```markdown
---
name: dba
description: "Senior, independent database administrator (DBA) reviewing and hardening diffs in any repository — schema and migrations (safety, locking, reversibility, data loss, backfills), constraints and integrity, indexes and query plans, transactions and concurrency, database functions and triggers, and the correctness of row-level or grant-based access rules."
mode: all
permissions:
  - action: edit
    resource: "*"
    effect: ask
  - action: shell
    resource: "*"
    effect: ask
  # allowlist read-only de git; webfetch/websearch/skill permitidos; subagent negado
---
```

Comportamento principal (veja o arquivo canônico para o fluxo completo):

- **Modo explícito:** `review` por padrão/ambíguo (somente leitura, sem mutar DB
  nem editar arquivos); `develop` apenas quando explicitamente solicitado para
  implementação local.
- **Review:** inspeciona schema, migrations, constraints, índices/plans, transações/
  concorrência, funções/triggers e RLS/grants; reporta achados por severidade com
  evidência e plano de migration zero-downtime.
- **Develop:** mudanças pequenas e reversíveis, expand/contract, backfills em lote/
  idempotentes, verificação local/teste apenas; nunca DB compartilhado/staging/prod.
- **Segurança:** sem segredos/PII em evidências; confirma antes de escrita/comando
  mutável; recomenda review `dba` fresco após desenvolvimento.

Compõe a skill `dba` (`skills/dba/SKILL.md`) como base canônica de conhecimento.

O comando `/dba` fica em [`commands/dba/dba.md`](commands/dba/dba.md):

```markdown
---
description: "Senior DBA — review database changes read-only, or implement safe migrations in explicit develop mode"
agent: dba
---

Use the `dba` agent workflow for the following request.

State the selected mode before acting:
- **Review mode** (read-only): use for review, audit, analysis, migration safety, query plans, constraints, locking, RLS/grants.
- **Develop mode** (local-only, write-capable): only when the request explicitly asks to implement, fix, add, or harden schema/migrations/indexes/constraints/RLS/triggers/functions.

If the request is ambiguous, default to review and ask before writing.
Honor an explicit `review` or `develop` prefix in the request.

$ARGUMENTS
```

### O agente `sysadmin`

`sysadmin` é um subagente sênior de DevSecOps e FinOps, definido em
[`agents/sysadmin/sysadmin.md`](agents/sysadmin/sysadmin.md). Ele faz mudanças
planejadas e limitadas em CI/CD, containers, IaC, ambientes, observabilidade e
automação de release, com verificação local apenas, sem deploy ou apply remoto.

```markdown
---
name: sysadmin
description: "Senior DevSecOps and FinOps engineer for bounded, planned changes to CI/CD pipelines, containers, Infrastructure as Code, environments, observability, and release automation. Implements minimal, secure, cost-aware changes with local verification (lint, build, dry-run, plan) and never deploys or applies to remote environments."
mode: subagent
permissions:
  - action: edit
    resource: "*"
    effect: allow
  - action: shell
    resource: "*"
    effect: allow
  - action: webfetch
    resource: "*"
    effect: allow
  - action: websearch
    resource: "*"
    effect: allow
  - action: subagent
    resource: "*"
    effect: allow
---
```

Comportamento principal (veja o arquivo canônico para o fluxo completo):

- **Escopo:** CI/CD, containers, IaC, ambientes/config, observabilidade,
  automação de release, FinOps e hardening. Código de feature vai para `dev`.
- **Risco e plano:** avalia blast radius, reversibilidade, segurança, custo,
  estado/dados, compatibilidade e operação antes de editar.
- **Autorização:** nunca instala ferramentas; reporta ferramenta ausente com
  comando sugerido. Não executa `terraform`/`tofu` sem autorização explícita do
  usuário na tarefa atual; `apply`/`destroy` e mutações remotas permanecem proibidos.
- **Verificação local:** lint, build, dry-run, plan (autorizado), scans e checks
  de observabilidade; corrige falhas causadas pela mudança e reporta falhas
  pré-existentes/não relacionadas.
- **Entrega:** inclui impacto de segurança, custo/FinOps, observabilidade,
  rollback e handoff de deploy; nunca faz deploy/apply/push remoto.

Compõe a família `devsecops` e `git` quando aplicável; não há skill `sysadmin`
dedicada.

O comando `/sysadmin` fica em [`commands/sysadmin/sysadmin.md`](commands/sysadmin/sysadmin.md):

```markdown
---
description: "Senior DevSecOps and FinOps engineer — bounded local changes to CI/CD, containers, IaC, environments, observability, and release automation with local verification only; never deploys or applies remotely"
agent: sysadmin
---

Use the `sysadmin` agent workflow for the following request. Plan the change, keep it minimal and reversible, implement locally, verify with lint/build/dry-run/plan (Terraform/OpenTofu only if you explicitly authorize), include security, FinOps, and observability, and do not deploy or apply to remote environments. Report evidence and a deployment handoff.

$ARGUMENTS
```

### O agente `privacy`

`privacy` é um subagente sênior, independente e somente leitura, para revisão de
privacidade e proteção de dados em diffs, definido em
[`agents/privacy/privacy.md`](agents/privacy/privacy.md). Ele revisa dados
pessoais e categorias especiais (saúde, biométrico, genético, crianças,
financeiro, localização, racial/étnico, político, religioso) em coleta,
limitação de finalidade, base legal/consentimento, minimização, retenção/exclusão,
direitos do titular, compartilhamento com processadores/terceiros, transferências
internacionais e analytics/tracking.

```markdown
---
name: privacy
description: "Senior, independent, read-only privacy and data-protection review of a diff in any repository. Use when reviewing pull requests, commits, or diffs for personal data and special-category data (health, biometric, genetic, children's, financial, location, racial/ethnic, political, or religious data) across collection, purpose limitation, legal basis and consent, data minimization, retention and deletion, data subject rights, processor and third-party sharing, international transfers, and analytics or tracking."
mode: subagent
permissions:
  - action: edit
    resource: "*"
    effect: deny
  - action: shell
    resource: "*"
    effect: deny
  # allowlist read-only de git; webfetch/websearch permitidos; subagent negado
---
```

Comportamento principal (veja o arquivo canônico para o fluxo completo):

- **Somente leitura:** nunca edita arquivos, nunca executa mutações, nunca exporta
  dados pessoais; usa apenas git read-only.
- **Não é aconselhamento jurídico:** sinaliza risco e controles; base legal, DPIA,
  transferências e interpretação regulatória exigem assessoria qualificada.
- **Entrega:** achados por severidade com evidência `file:line`, categoria de dado,
  impacto, recomendação, flag de revisão legal, recomendação de merge e risco residual.
- **Reuso:** compõe `devsecops/references/privacy.md` e instruções de privacidade por design.

O comando `/privacy` fica em [`commands/privacy/privacy.md`](commands/privacy/privacy.md):

```markdown
---
description: "Senior read-only privacy and data-protection review of a diff — personal/special-category data, purpose limitation, lawful basis/consent, minimization, retention, DSRs, processors/transfers, analytics/tracking"
agent: privacy
---

Use the `privacy` agent workflow to perform a senior, independent, read-only privacy and data-protection review of the requested diff or change scope. Inspect only; do not modify files or mutate state. Cite evidence, flag legal-review items, and report findings by severity.

$ARGUMENTS
```

### O agente `sec`

`sec` é um subagente sênior, independente e somente leitura, para revisão de
segurança de diffs, definido em [`agents/sec/sec.md`](agents/sec/sec.md). Ele
revisa vulnerabilidades em autenticação e sessões, autorização e isolamento
multi-tenant, segredos/tokens no cliente, tratamento de input não confiável,
exposição de dados pessoais em logs, novas dependências, permissões de plataforma
nativa e configurações de backup/transferência de dados.

```markdown
---
name: sec
description: "Senior, independent, read-only security review of a diff in any repository. Use when reviewing pull requests, commits, or staged diffs for vulnerabilities across authentication and sessions, authorization and multi-tenant isolation, client-side secrets and tokens, untrusted input handling, personal data exposure in logs, new dependencies, native platform permissions, and backup or data transfer configurations."
mode: subagent
permissions:
  - action: edit
    resource: "*"
    effect: deny
  - action: shell
    resource: "*"
    effect: deny
  # allowlist read-only de git; webfetch/websearch permitidos; subagent negado
---
```

Comportamento principal (veja o arquivo canônico para o fluxo completo):

- **Somente leitura:** nunca edita arquivos, nunca instala dependências, nunca
  executa exploits, nunca muta estado; usa apenas git read-only.
- **Baseado em evidência:** cita `file:line`, separa fatos/hipóteses, redige
  segredos/PII nos relatórios.
- **Entrega:** achados por severidade com categoria, explorabilidade/impacto,
  recomendação, CWE/OWASP quando útil, verificação/testes necessários e
  recomendação de merge.
- **Reuso:** compõe `devsecops` e skills de segurança focadas; não duplica checklists.

O comando `/sec` fica em [`commands/sec/sec.md`](commands/sec/sec.md):

```markdown
---
description: "Senior read-only security review of a diff — auth/sessions, authorization/tenant isolation, client secrets/tokens, untrusted input, PII in logs, dependencies, native permissions, backup/data transfer"
agent: sec
---

Use the `sec` agent workflow to perform a senior, independent, read-only security review of the requested diff or change scope. Inspect only; do not modify files, run exploits, or mutate state. Cite evidence and report findings by severity.

$ARGUMENTS
```

### O agente `spec`

`spec` é um subagente sênior, somente leitura, para análise de requisitos, definido em
[`agents/spec/spec.md`](agents/spec/spec.md). Ele transforma uma nova feature, mudança
de regra de negócio ou pedido ambíguo no estado atual do projeto em um documento de
requisitos com critérios de aceitação testáveis, perguntas em aberto e fatiamento
sugerido, sem implementar.

```markdown
---
name: spec
description: "Senior, read-only requirements analyst for a new feature, a business-rule change, or an ambiguous request in any repository—turns the request and the project's current state into a requirements document with testable acceptance criteria, open questions, and a suggested slicing, without implementing."
mode: subagent
permissions:
  - action: edit
    resource: "*"
    effect: deny
  - action: shell
    resource: "*"
    effect: deny
  # webfetch/websearch permitidos; subagent negado para manter análise read-only
---
```

Comportamento principal (veja o arquivo canônico para o fluxo completo):

- **Escopo:** nova feature, mudança de regra de negócio, pedido ambíguo.
- **Análise:** inspeciona estado atual, separa fatos de premissas, identifica atores,
  restrições e áreas afetadas.
- **Entrega:** requisitos, AC testáveis (Given/When/Then), perguntas em aberto, riscos,
  dependências e fatiamento sugerido.
- **Reuso:** compõe `documentation/references/technical-spec.md` e
  `testing/references/acceptance-criteria.md`; não duplica templates.

O comando `/spec` fica em [`commands/spec/spec.md`](commands/spec/spec.md):

```markdown
---
description: "Senior read-only requirements analyst — turn a feature, business-rule change, or ambiguous request into requirements, testable AC, open questions, and slicing without implementing"
agent: spec
---

Use the `spec` agent workflow for the following request. Inspect the current project state, clarify scope, and produce a requirements document with testable acceptance criteria, open questions, risks/dependencies, and suggested slicing. Do not implement changes.

$ARGUMENTS
```

## Instalação

Instala os artefatos no diretório OpenCode selecionado. O padrão é
**global**: `$XDG_CONFIG_HOME/opencode`, ou `~/.config/opencode` quando
`XDG_CONFIG_HOME` não está definido. Use `--project` para instalar no
`./.opencode` do projeto atual.

### Instalação global padrão

```sh
curl -fsSL https://ai.filipefariasc.dev/install | "$SHELL"
```

O instalador clona o repositório em um diretório temporário em `${TMPDIR:-/tmp}`,
copia os artefatos para o diretório global selecionado e remove o clone
temporário. No modo pipe, não cria symlinks. Use um shell POSIX (`sh`, `bash`,
`dash`, `ksh`, `zsh`); se `$SHELL` for `fish` ou não estiver definido, use `sh`.

Para revisar antes de executar:

```sh
curl -fsSL https://ai.filipefariasc.dev/install -o /tmp/bala-d-prata-install.sh
less /tmp/bala-d-prata-install.sh
sh < /tmp/bala-d-prata-install.sh
```

Para passar opções no modo pipe (por exemplo, escopo de projeto):

```sh
curl -fsSL https://ai.filipefariasc.dev/install | "$SHELL" -s -- --project
```

### Via clone

Ideal se você quer fazer alterações nos artefatos e/ou mantê-los atualizados.

```sh
git clone https://github.com/FilipeFariasC/bala-d-prata.git ~/bala-d-prata
~/bala-d-prata/install.sh
```

O clone local usa symlinks relativos por padrão e instala globalmente. Edições em
`~/bala-d-prata` aparecem imediatamente no diretório global do OpenCode.

Para atualizar:

```sh
cd ~/bala-d-prata
git pull
~/bala-d-prata/install.sh
```

O `git pull` atualiza os arquivos já linkados; execute o instalador novamente
para criar/remover entry points quando a estrutura mudar.

Para escopo de projeto:

```sh
cd /caminho/do/projeto
~/bala-d-prata/install.sh --project
```

Para configurar o próprio checkout desta coleção, use
[`./setup/opencode.sh`](#setup). O setup do próprio repositório continua local
ao projeto.

#### Argumentos

| Argumento | Efeito |
|---|---|
| `--global` | Instala no diretório global XDG do OpenCode (padrão) |
| `--project` | Instala em `./.opencode` no diretório atual |
| `--link` | Cria symlinks relativos para o checkout (padrão local) |
| `--copy` | Copia arquivos para o diretório OpenCode selecionado |
| `--no-instructions` | Não instala instruções nem config gerado |
| `--with-orca` | Instala as skills documentadas do Orca pelo CLI do Orca (desativado por padrão) |
| `--force` | Faz backup de conflitos na raiz selecionada e substitui |
| `--uninstall` | Remove apenas artefatos do manifest do escopo selecionado |
| `--clean` | Remove apenas symlinks quebrados pertencentes a esse manifest |
| `--help` | Mostra ajuda |

`--global` e `--project` são mutuamente exclusivos. No modo pipe, `--link` não
está disponível (não há checkout persistente).

#### Configuração global

Quando a raiz global selecionada não tem `opencode.jsonc`, o instalador gera um
com caminhos absolutos para os arquivos de instrução instalados.

Para um `opencode.json` ou `opencode.jsonc` global existente e não gerenciado:

- Se `jq` estiver disponível e puder analisar o arquivo com segurança, o
  instalador cria um backup e acrescenta apenas as entradas de instrução
  ausentes. As entradas existentes mantêm a ordem, outras configurações são
  preservadas e reinstalações são idempotentes. O jq normaliza a formatação JSON.
- Caso contrário, o arquivo é preservado byte a byte e um snippet de mesclagem
  é gerado em:

```text
<global-root>/bala-d-prata/opencode.instructions.jsonc
```

O fallback ocorre quando jq não está disponível, o arquivo usa comentários ou
vírgulas finais, a raiz não é objeto, `instructions` não é array, a config é
symlink ou ambos os arquivos globais existem.

O snippet não é descoberto automaticamente. Copie as entradas `instructions`
para sua configuração global existente. O relatório indica se as entradas foram
mescladas, já estavam presentes ou exigem mesclagem manual. O jq nunca é
instalado automaticamente.

A desinstalação preserva uma config mesclada automaticamente e suas entradas;
backups permanecem para restauração manual. Instalações global e de projeto
podem coexistir. O OpenCode dá precedência às definições de projeto sobre
definições globais com o mesmo ID.

#### Skills do Orca (opcional)

`--with-orca` fica desativado por padrão. Quando habilitado, o instalador
delega ao próprio instalador de skills do CLI do Orca as oito skills
documentadas:

```sh
orca skills install \
  --skill orca-cli --skill orchestration --skill orca-computer-use \
  --skill orca-linear --skill orca-emulator --skill orca-emulator-android \
  --skill orca-per-workspace-env --skill orca-plugin-authoring
```

- O escopo global padrão usa a instalação global de skills do Orca; `--project`
  adiciona `--local`.
- No Linux o instalador usa `orca-ide`, pois `/usr/bin/orca` pode ser o leitor
  de tela GNOME. Defina `ORCA_CLI_COMMAND` para escolher outro executável.
- Apenas os pacotes de skills são instalados. Instale a aplicação e o CLI do
  Orca separadamente em <https://orca.dev/download>.
- O Orca instala na pasta compartilhada `.agents/skills` e nas pastas de
  agentes que detectar. Este repositório não as linka em `.opencode/skills`
  nem as registra em `setup/opencode.sh`; o Orca gerencia descoberta e
  atualizações.
- `install.sh --uninstall` não remove skills gerenciadas pelo Orca. Remova-as
  pela página Skills do Orca.

```sh
# instalar esta coleção e as skills documentadas do Orca
./install.sh --with-orca

# escopo de projeto
cd /caminho/do/projeto
~/bala-d-prata/install.sh --project --with-orca

# instalação global via pipe
curl -fsSL https://ai.filipefariasc.dev/install | "$SHELL" -s -- --with-orca
```

#### Variáveis de ambiente

| Variável | Padrão | Descrição |
|---|---|---|
| `XDG_CONFIG_HOME` | não definido | Base absoluta para instalação global |
| `HOME` | obrigatório sem XDG | Base alternativa: `$HOME/.config/opencode` |
| `BALA_D_PRATA_JQ` | `jq` | Executável jq usado na mesclagem opcional da config global |
| `BALA_D_PRATA_REPO` | URL Git do GitHub (fallback: GitLab) | Origem do clone no modo pipe |
| `BALA_D_PRATA_REF` | `main` | Branch/tag/commit a instalar no modo pipe |
| `ORCA_CLI_COMMAND` | `orca-ide` no Linux; `orca` nos demais | Executável do CLI do Orca usado por `--with-orca` |

#### Exemplos

```sh
# instalação global (padrão)
./install.sh

# instalação global explícita
./install.sh --global

# instalação local ao projeto
./install.sh --project

# copiar explicitamente (sem symlinks)
./install.sh --copy

# instalar sem instruções/config gerado
./install.sh --no-instructions

# instalar também as skills documentadas do Orca
./install.sh --with-orca

# reinstalar e substituir conflitos com backup
./install.sh --force

# remover symlinks quebrados gerenciados
./install.sh --clean

# desinstalar artefatos gerenciados do escopo selecionado
./install.sh --uninstall
```

Para mover uma instalação local de projeto para o escopo global:

```sh
cd /caminho/do/projeto
~/bala-d-prata/install.sh --project --uninstall
~/bala-d-prata/install.sh --global
```

O instalador não usa `sudo` e nunca substitui integralmente uma configuração
global não gerenciada; o jq pode atualizar apenas suas entradas de instrução
após criar backup.

## Setup

Setup local deste repositório (symlinks no próprio checkout). Requer OpenCode V2.

```sh
./setup/opencode.sh
```

Para remover symlinks quebrados dos entry points conhecidos (sem reinstalar):

```sh
./setup/opencode.sh --clean
```

O script cria symlinks relativos dos pontos de entrada esperados pelo OpenCode
para os artefatos canônicos:

| Ponto de entrada                  | Origem                            |
|-----------------------------------|-----------------------------------|
| `.opencode/agents/ama.md`         | `agents/ama/ama.md`               |
| `.opencode/agents/arch.md`        | `agents/arch/arch.md`             |
| `.opencode/agents/dba.md`         | `agents/dba/dba.md`               |
| `.opencode/agents/dev.md`         | `agents/dev/dev.md`               |
| `.opencode/agents/privacy.md`     | `agents/privacy/privacy.md`       |
| `.opencode/agents/sec.md`         | `agents/sec/sec.md`               |
| `.opencode/agents/spec.md`        | `agents/spec/spec.md`             |
| `.opencode/agents/start-project.md` | `agents/start-project/start-project.md` |
| `.opencode/agents/sysadmin.md`    | `agents/sysadmin/sysadmin.md`     |
| `.opencode/skills/ama`            | `skills/ama`                      |
| `.opencode/skills/git`        | `skills/git`                  |
| `.opencode/skills/java`           | `skills/java`                     |
| `.opencode/skills/spring`         | `skills/spring`                   |
| `.opencode/skills/gradle`         | `skills/gradle`                   |
| `.opencode/skills/mise`           | `skills/mise`                     |
| `.opencode/skills/node-package-manager` | `skills/node-package-manager` |
| `.opencode/skills/varlock`       | `skills/varlock`                  |
| `.opencode/skills/openrpc`      | `skills/openrpc`                  |
| `.opencode/skills/project-scaffolding` | `skills/project-scaffolding` |
| `.opencode/skills/bimi`           | `skills/bimi`                     |
| `.opencode/skills/design-patterns` | `skills/design-patterns`          |
| `.opencode/skills/consortium`      | `skills/consortium`               |
| `.opencode/skills/rest`           | `skills/rest`                     |
| `.opencode/skills/graphql`        | `skills/graphql`                  |
| `.opencode/skills/realtime-streams` | `skills/realtime-streams`       |
| `.opencode/skills/soap-xml`       | `skills/soap-xml`                 |
| `.opencode/skills/http`           | `skills/http`                     |
| `.opencode/skills/devsecops`      | `skills/devsecops`                |
| `.opencode/skills/containers`     | `skills/containers`               |
| `.opencode/skills/kubernetes`     | `skills/kubernetes`               |
| `.opencode/skills/infrastructure-as-code` | `skills/infrastructure-as-code` |
| `.opencode/skills/cloud-security` | `skills/cloud-security`           |
| `.opencode/skills/ci-cd-security` | `skills/ci-cd-security`           |
| `.opencode/skills/zero-trust-access` | `skills/zero-trust-access`     |
| `.opencode/skills/web-frontend`   | `skills/web-frontend`             |
| `.opencode/skills/web-backend`    | `skills/web-backend`              |
| `.opencode/skills/web-components` | `skills/web-components`           |
| `.opencode/skills/brand-identity` | `skills/brand-identity`           |
| `.opencode/skills/pwa`            | `skills/pwa`                      |
| `.opencode/skills/testing`        | `skills/testing`                  |
| `.opencode/skills/documentation`  | `skills/documentation`            |
| `.opencode/skills/versioning`     | `skills/versioning`               |
| `.opencode/skills/dba`            | `skills/dba`                      |
| `.opencode/skills/incident`       | `skills/incident`                 |
| `.opencode/commands/ama.md`       | `commands/ama/ama.md`             |
| `.opencode/commands/arch.md`      | `commands/arch/arch.md`           |
| `.opencode/commands/dba.md`       | `commands/dba/dba.md`             |
| `.opencode/commands/dev.md`       | `commands/dev/dev.md`             |
| `.opencode/commands/privacy.md`   | `commands/privacy/privacy.md`     |
| `.opencode/commands/sec.md`       | `commands/sec/sec.md`             |
| `.opencode/commands/spec.md`      | `commands/spec/spec.md`           |
| `.opencode/commands/start-project.md` | `commands/start-project/start-project.md` |
| `.opencode/commands/sysadmin.md`  | `commands/sysadmin/sysadmin.md`   |
| `.opencode/commands/todo.md`      | `commands/todo/todo.md`           |
| `opencode.jsonc`                  | `config/opencode.jsonc`           |

O `opencode.jsonc` canônico declara `instructions` com as regras de design,
práticas de engenharia, disciplina de projeto e documentação. O fluxo Git fica na
skill `git`.


### Context budget

O script `scripts/context-usage.sh` reporta uso estimado de contexto (instruções
sempre carregadas, agentes/comandos/skills sob demanda, referências/scripts de
skills e maiores arquivos):

```sh
./scripts/context-usage.sh
./scripts/context-usage.sh --top 5
./scripts/context-usage.sh --max-baseline 7500
```

- Estimativa: `ceil(bytes / 4)`; tokenizadores reais variam.
- `--max-baseline N` retorna `2` se o baseline sempre carregado exceder `N`.
- Rode antes/depois de mudanças em instruções/skills para medir impacto.
### Comportamento

- **Sem argumentos.** O script configura os entry points do OpenCode.
- **`--clean`.** Remove apenas symlinks quebrados entre os entry points conhecidos; não pede confirmação.
- **Origem ausente** → erro, sai com código diferente de zero.
- **Ponto de entrada existente detectado** → pergunta uma única vez, para toda a
  operação: `Continue and replace all? [y/N]`. Qualquer coisa diferente de
  `y`/`Y` aborta sem fazer alterações.
- Em caso de sucesso, os pontos de entrada são symlinks relativos e permanecem
  atualizados automaticamente.

## Uso

- `/ama <pergunta>` executa o comando e responde com o subagente somente leitura.
- `@ama` carrega a skill explicitamente em qualquer sessão.
- `/spec <pedido>` executa o agente de análise de requisitos somente leitura:
  transforma feature, mudança de regra de negócio ou pedido ambíguo em documento
  de requisitos com AC testáveis, perguntas em aberto e fatiamento sugerido.
- `/start-project <pedido>` executa a iniciação interativa de projetos: consome o
  contexto fornecido, adapta-se a VCS/stack/arquitetura/local-cloud/infraestrutura/
  sizing/orçamento e usa Plan como padrão com um manifesto exato de scaffold. Novos
  projetos usam mise por padrão. Com confirmação explícita, cria apenas arquivos
  novos que não sejam de aplicação no diretório atual project-empty ou em um novo
  diretório filho, e gera `mise.lock` somente via `mise lock` aprovado. Pode
  inicializar Git localmente e configurar remotes GitLab/GitHub confirmados pela
  skill `git` após aprovação separada, sem commits ou pushes. Implementação
  permanece com `/dev`.
- `/dev <pedido>` executa o agente de desenvolvimento sênior: avalia risco,
  carrega skills aplicáveis, implementa, verifica e reporta evidências.
- `/todo <tarefa>` adiciona um arquivo de tarefa em
  `.opencode/todo/<status>/<priority>_<topic>.md`. Usa `next`/`P2` por padrão,
  deriva o tópico do título, respeita status/prioridade/tópico/contexto/
  bloqueio explícitos, atribui o próximo ID estável `T-###`, valida a árvore e
  reporta o caminho. Nunca faz commit; `.opencode/todo` é local, a menos que o
  usuário escolha uma raiz versionada. `TODO.md` legados são migrados com IDs
  preservados, não editados no lugar.
- `/arch <pedido>` executa o agente arquiteto de software somente leitura:
  compara opções viáveis contra a arquitetura e restrições do projeto e propõe
  ADR, fronteiras/contratos de módulos, riscos e fatiamento de implementação,
  sem implementar.
- `/dba review <diff/escopo>` executa revisão sênior, independente e somente leitura
  de banco: schema/migrations, constraints, índices/plans, transações/concorrência,
  funções/triggers e RLS/grants. `/dba develop <tarefa>` implementa mudanças locais
  de banco com segurança (expand/contract, verificação local, sem DB remoto). Se
  omitido, o modo é inferido; ambíguo cai em review.
- `/sysadmin <pedido>` executa o agente DevSecOps/FinOps para mudanças locais em
  CI/CD, containers, IaC, ambientes, observabilidade e release automation:
  verifica localmente (lint/build/dry-run/plan), nunca faz deploy/apply remoto.
  Terraform/OpenTofu só com autorização explícita; ferramentas ausentes são
  reportadas, não instaladas. Fluxo explícito: `/spec` → `/sysadmin` → `/dev` → deploy humano/pipeline.
- `/privacy <diff/PR/commit>` executa revisão sênior, independente e somente leitura
  de privacidade/proteção de dados: dados pessoais/categorias especiais, finalidade,
  base legal/consentimento, minimização, retenção/exclusão, direitos do titular,
  processadores/transferências e analytics/tracking. Não é aconselhamento jurídico.
- `/sec <diff/PR/commit>` executa revisão sênior, independente e somente leitura
  de segurança: auth/sessões, autorização/isolamento multi-tenant, segredos/tokens
  no cliente, input não confiável, PII em logs, dependências, permissões nativas e
  configurações de backup/transferência de dados.
- A skill `testing` orienta testes de aceitação/E2E derivados de critérios de
  aceitação: nível de teste, comportamento observável, isolamento de dados,
  anti-flakiness e execução local com tooling existente (Playwright, Cypress,
  JUnit5/Mockito, Microcks, RSpec, Pytest, contratos/API). Complementa
  `quality-assurance` e `local-first`.
- A skill `documentation` orienta documentação técnica sênior: README, spec
  técnica, ADR, changelog, postmortem, runbook, API spec (OpenAPI/Swagger),
  docs de IaC, guia de build/deploy, DoD/DoR e diagramas Mermaid/D2. Complementa
  `docs`, `quality-assurance` e `project-discipline`.
- A skill `versioning` orienta versionamento sênior de software e APIs:
  SemVer/CalVer, versionamento de API, evolução de schema, compatibilidade,
  depreciação, migração e estratégia de release. Complementa `git`,
  `documentation` e `testing`.
- A skill `dba` orienta DBA sênior: modo review (somente leitura) para auditoria de
  schema, migrations, queries/plans, indexação, locking/concurrency, segurança/tenancy
  e saúde operacional, com achados e planos zero-downtime; modo develop (explícito,
  local-only) para implementar mudanças seguras de schema/migration/index/constraint/
  RLS/trigger/function com verificação local e sem mutar DB remoto.
- A skill `incident` orienta análise sênior de incidentes SRE/infra (Linux, AWS,
  redes, Docker, Kubernetes): triagem, preservação de evidências, RCA, análise de
  logs/métricas/traces e postmortems. Reusa o template canônico de
  `documentation/references/postmortem.md`.
- A skill `git` fornece o fluxo Git/GitLab (remotos duplos, GitLab Flow,
  convenções de commit, commits serializados sem paralelismo e tratamento seguro
  de `index.lock`) e scripts POSIX em `skills/git/scripts/`.
- A skill `agent-vcs-isolation` fornece isolamento VCS para agentes mutantes
  paralelos: um workspace por subagente (Git worktree, jj workspace), base comum,
  lógica de setup/cleanup, padrões de nomenclatura e `.gitignore`, integração
  sequencial e higiene/anti-padrões. Complementa `agent-orchestration` e `git`.
- A skill `java` fornece engenharia Java pura (Java 8 a 25 LTS): idiomas por
  versão, padrões do JDK, concorrência e diagnósticos de JVM/Memória/GC/threads,
  usando apenas APIs padrão. Complementa `spring`, `testing` e `versioning`.
- A skill `spring` fornece orientação sênior para Spring Framework 5/6/7 e
  Spring Boot 2/3/4: beans, Web/REST/reativo, Data/JPA, Security/OAuth2, Cloud,
  Batch, messaging, testes e tuning de JVM/virtual threads. Complementa `java`,
  `web-backend`, `testing`, `dba` e `devsecops`.
- A skill `gradle` fornece engenharia de build Gradle 8.x/9.x: Kotlin DSL,
  Version Catalogs, convention plugins/build-logic, Java toolchains, governança
  de dependências, multi-projetos, custom tasks, Configuration Cache e
  performance em CI. Complementa `java`, `spring`, `testing` e `ci-cd-security`.
- A skill `mise` fornece design sênior de projetos com mise-en-place:
  `mise.toml` compartilhado para toolchains/ambientes/tasks, versões de
  ferramentas com lock, configuração de monorepo, grafos de CI local, política
  de trust/safe mode, secrets, sandboxing, CI parity, migração e troubleshooting.
- A skill `node-package-manager` fornece orientação sênior para pnpm/Yarn/npm:
  detecção do gerenciador, pnpm para projetos pequenos, Yarn para workspaces
  maiores, npm apenas quando já utilizado, instalações reproduzíveis, governança
  de dependências, fronteiras de monorepo, segurança, scripts de ciclo de vida,
  CI, migração e troubleshooting.
- A skill `varlock` gerencia variáveis de ambiente e segredos com Varlock:
  schemas `@env-spec`, validação tipada, `@sensitive`/plugins, criptografia
  local, injeção via `varlock run`, redação, detecção de vazamentos,
  `varlock scan`, CI/CD, tipos gerados e migração de dotenv. Complementa
  `devsecops`, `node-package-manager` e `ci-cd-security`.
- A skill `project-scaffolding` fornece bootstrap sênior multi-linguagem para
  Java/Spring, Go, Python, POSIX Shell, Ruby/Rails e Godot/GDScript: layouts
  limpos, manifestos exatos, scripts POSIX defensivos, templates por stack,
  política de lockfiles reproduzíveis, configs iniciais, validação estrutural e
  reestruturação segura.
- A skill `golang` orienta código Go idiomático e production-grade (serviços,
  bibliotecas e CLIs): Effective Go, Go Code Review Comments, concorrência
  estruturada, tratamento explícito de erros, stdlib moderna e dependências
  bem avaliadas.
- A skill `godot` orienta jogos e ferramentas Godot 4.x em GDScript estritamente
  tipado: convenções de estilo, arquitetura de cenas por composição, padrões de
  programação de jogos, algoritmos espaciais e otimização por frame budget.
- A família `devsecops` fornece orientação sênior de DevSecOps (SDLC seguro,
  modelagem de ameaças, risco, cadeia de suprimentos, segredos, identidade,
  privacidade por design, política rootless por padrão, resposta a incidentes e
  conformidade) e roteia para skills focadas: `containers` (Docker, Podman,
  Compose, Swarm), `kubernetes` (cluster/workload hardening, RBAC, rede,
  admission, GitOps), `infrastructure-as-code` (OpenTofu/Terraform, estado,
  módulos, política), `cloud-security` (AWS, Cloudflare, DigitalOcean, logging,
  MiniStack para emulação local de AWS), `ci-cd-security` (GitLab CI, runners,
  SAST, DAST, SCA, secret scanning, SBOM/assinatura) e `zero-trust-access`
  (Teleport). Inclui referência de privacidade por design em
  `skills/devsecops/references/privacy.md`.
- As skills `web-frontend` e `web-backend` fornecem orientação sênior de
  desenvolvimento web, divididas por fronteira. `web-frontend` cobre HTML
  semântico, acessibilidade/ARIA (WCAG 2.2), i18n/RTL, Core Web Vitals, SEO,
  performance, validação de formulários/API com Zod, XSS/CSRF no navegador,
  padrões reativos, Hotwire/Turbo/Stimulus, Playwright, lint/type-check e
  CI/CD (Angular, Vue, Svelte, Tailwind). `web-backend` cobre design de API
  HTTP, validação com Zod/strong params, auth/sessão/CSRF, headers/CORS,
  SSR/templates, i18n, acesso a dados, performance, async/realtime, testes,
  lint/type-check e CI/CD (Express, NestJS, Ruby on Rails). Para Rails full-stack,
  carregue ambas.
- A skill `web-components` fornece orientação sênior para Web Components
  framework-agnostic: contrato público, ciclo de vida, Shadow DOM e encapsulamento
  estrito, CSS custom properties/`::part`, acessibilidade com `ElementInternals`,
  i18n/RTL, slots, eventos customizados, formulários associados, DSD/SSR,
  performance e testes. Complementa `web-frontend` e `web-backend`; não duplica
  suas referências gerais.
- A skill `brand-identity` aplica identificação de marca, design tokens e
  consistência de UI/UX em sites, aplicações web, e-mails HTML, logos/SVGs,
  ativos sociais e microcopy. Cobre descoberta da fonte de verdade, sistema de
  tokens, padrões de UI acessíveis, SVG e ativos, branding de e-mail, voz e
  auditoria pré-entrega. Complementa `web-frontend`, `web-components`, `bimi`,
  `documentation` e as orientações de standards do repositório.
- A skill `pwa` fornece orientação sênior para Progressive Web Apps: Web App
  Manifest e installability, ciclo de vida de service worker, estratégias de cache
  e fallback offline, segurança de atualização, push notifications, background
  sync e restrições de iOS. Complementa `web-frontend` e `web-backend`; reutiliza
  suas referências em vez de duplicar.
- A skill `project-todo` armazena uma tarefa por arquivo Markdown em
  `.opencode/todo/<status>/<priority>_<topic>.md`: criar, adicionar, mover,
  concluir, migrar `TODO.md` legado e validar tarefas com IDs estáveis e datas.
  Complementa `project-discipline` e `docs`.
- A skill `shell` fornece orientação sênior para scripts POSIX `sh` (IEEE Std
  1003.1-2017) e análise read-only de sistemas Unix/Linux/BSD (CPU, memória
  virtual, I/O de bloco, filesystems, rede e internos de kernel/processos), sem
  Bashisms nem mutações sem confirmação explícita.
- A skill `multitenant` orienta arquitetura SaaS multi-tenant: isolamento de
  tenants, particionamento de dados, separação control plane/application plane,
  onboarding e roteamento de tenants, mitigação de noisy neighbor e modelos de
  deploy por tier (Silo, Pool, Hybrid). Complementa `dba`, `web-backend`,
  `cloud-security`, `kubernetes`, `privacy` e `sec`.
- A skill `reactive` orienta programação reativa e sistemas assíncronos orientados
  a eventos com RxJS e Spring WebFlux/Project Reactor: streams, backpressure,
  operadores de concorrência, schedulers, segurança de recursos, testes e
  refatoração. Complementa `spring`, `java`, `web-frontend`, `web-backend` e
  `testing`.
- A skill `rpc` orienta design/revisão/otimização de serviços RPC e gRPC:
  contratos Protocol Buffers, pipelines de streaming, propagação de deadlines,
  políticas de resiliência e padrões de observabilidade/segurança. Complementa
  `web-backend`, `reactive`, `testing` e `devsecops`.
- A skill `openrpc` arquiteta e valida contratos RPC production-grade em
  OpenRPC/JSON-RPC 2.0, gRPC, ConnectRPC, tRPC e Cap'n Proto (Cloudflare Workers
  RPC): schemas, modelos de erro, seleção/bridging de protocolos, compatibilidade
  retroativa, geração tipada de clients/servers e validação estrutural offline.
- A skill `bimi` orienta BIMI (Brand Indicators for Message Identification)
  production-grade: prontidão de DMARC, conversão/validação de logo SVG Tiny PS,
  registros DNS para domínio organizacional e subdomínios, evidência VMC/CMC
  para Gmail e Apple Mail, hospedagem cloud HTTPS pública e rollout em etapas
  com rollback. Inclui validador/conversor SVG offline e complementa `network`,
  `cloud-security`, `documentation` e `devsecops`.
- A skill `design-patterns` seleciona, estrutura e revisa padrões Gang of Four e
  não-GoF sem atrelá-los a framework ou linguagem. Cobre padrões de criação,
  estruturais, comportamentais, de domínio, persistência, integração,
  distribuídos, concorrência e performance, com critérios de seleção, rotas de
  refactoring e checklists de revisão. Inclui verificação estrutural offline e
  complementa `core-design-values`, `testing`, `documentation` e skills de
  arquitetura.
- A skill `consortium` seleciona, interpreta e aplica standards, padrões e boas
  práticas de IEEE, W3C, WHATWG, IETF, OASIS/OMG, Ecma, Unicode, IANA e ICANN em
  arquiteturas, APIs, protocolos, formatos de dados, identificadores e código.
  Cobre status/versão de normas, resolução de sobreposições, conformidade,
  compatibilidade, segurança, privacidade, acessibilidade, internacionalização
  e interoperabilidade. Inclui verificação estrutural offline e complementa
  `engineering-practices` e skills de tecnologia específicas.
- A skill `rest` projeta e audita APIs RESTful production-grade: modelagem de
  recursos, hierarquia de URIs, links HATEOAS, paginação/filtro/ordenação
  limitados, negociação de conteúdo, problem details RFC 9457, versionamento
  compatível e validação de contrato. Complementa orientações de padrões HTTP,
  `web-backend`, `versioning` e `testing`.
- A skill `graphql` projeta e audita schemas, resolvers e clientes GraphQL
  production-grade (Apollo/Relay): SDL primeiro, autorização por campo, limites
  de profundidade/custo, batching com DataLoader por requisição, conexões de
  cursor Relay, persisted queries, erros parciais e cache normalizado.
- A skill `realtime-streams` implementa e revisa WebSockets, SSE e streaming
  HTTP: autenticação de handshake/upgrade, tratamento de frames, heartbeats,
  backpressure limitada e consumidores lentos, retomada via `Last-Event-ID`,
  reconexção de clientes e escalabilidade com pub/sub. Mantém um contrato
  compartilhado com referências por protocolo.
- A skill `soap-xml` projeta e audita serviços SOAP/XML e WSDL para integrações
  enterprise legadas e padrões B2B atuais: XSD/WSDL primeiro, envelopes e faults
  SOAP 1.1/1.2, namespaces, WS-Security, parsing seguro contra XXE, MTOM,
  fachadas SOAP-to-REST e evolução compatível de schema.
- A skill `http` cobre clientes, servidores, middleware e gateways HTTP
  production-grade: semântica, headers, cache/cookies, problem+json RFC 9457,
  reuso de conexões, prevenção de waterfalls, timeouts, retries limitados,
  idempotency keys, circuit breakers, HSTS/CSP/CORS/SSRF e validação de contrato.
- A skill `network` orienta análise, design, implementação e revisão de redes
  cloud e on-premises: topologias VPC/VNet, roteamento (BGP/OSPF), segmentação,
  firewalls, DNS, load balancing, design de Nginx (reverse proxy/TLS/cache/rate
  limit/gRPC/WebSocket/SSE), conectividade híbrida e configs de rede em IaC.
  Complementa `cloud-security`, `kubernetes`, `infrastructure-as-code`,
  `zero-trust-access`, `incident`, `shell` e `multitenant`.
- A skill `aws` orienta arquitetura AWS, IaC (Terraform/CDK/CloudFormation),
  Well-Architected, IAM/VPC, serverless/containers, dados, migração, custo e
  troubleshooting. Complementa `cloud-security`, `infrastructure-as-code`,
  `network`, `kubernetes`, `dba`, `incident` e `devsecops`.
- A skill `cloudflare` orienta arquiteturas edge Cloudflare com `cf` como CLI
  padrão para projetos novos e recursos de API; Wrangler continua apenas para
  projetos existentes configurados com Wrangler. Cobre Workers, Pages,
  D1/R2/KV/Durable Objects/Queues, Zero Trust, Terraform/OpenTofu, cache/WAF,
  limites de isolate e estado distribuído. Complementa `cloud-security`,
  `infrastructure-as-code`, `network`, `web-frontend`, `web-backend`, `pwa` e
  `zero-trust-access`.
- A skill `gcp` orienta arquitetura GCP, OpenTofu, GKE, serverless e pipelines
  de dados com Google Cloud Architecture Framework, Zero Trust e FinOps.
  Complementa `cloud-security`, `infrastructure-as-code`, `network`,
  `kubernetes`, `dba`, `incident` e `devsecops`.
- A skill `digitalocean` orienta arquitetura DigitalOcean: OpenTofu, App
  Platform, DOKS, Managed Databases, Spaces e VPC/LB, com práticas de
  confiabilidade, segurança e custo. Complementa `cloud-security`,
  `infrastructure-as-code`, `network`, `kubernetes`, `dba` e `incident`.
- A skill `identity-auth-architect` orienta design/revisão de identidade e
  autenticação: OAuth 2.0/2.1, OIDC, SAML 2.0, SSO, validação de JWT,
  passkeys/WebAuthn, sessões/autorização e provedores (Cognito, Keycloak, Okta,
  Auth0, Entra ID). Complementa `web-backend`, `zero-trust-access`,
  `cloud-security`, `kubernetes`, `devsecops`, `privacy` e `sec`.
- As regras em `instructions/core-design-values/`, `instructions/engineering-practices/`,
  `instructions/project-discipline/` e `instructions/docs/` são carregadas via
  `instructions`.

## Licença

Licença Mozilla Public License 2.0 (MPL-2.0). Veja [LICENSE](LICENSE).
