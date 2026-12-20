> Idioma: **Português (BR)** · [English](README.en.md)

# Bala D. Prata

Uma coleção de **agentes**, **comandos**, **instruções** e **skills** para o
[OpenCode](https://opencode.ai), escrita nos formatos nativos da ferramenta.

## Funcionalidades

- **Nativo do OpenCode.** Agentes, comandos, skills, instruções e configuração
  usam diretamente os formatos do OpenCode V2.
- **Fonte de verdade única.** Os artefatos canônicos ficam neste repositório;
  os entry points são symlinks relativos no checkout ou cópias na instalação
  por pipe.
- **Escopo global ou de projeto.** Instale para o usuário
  (`~/.config/opencode`) ou em um projeto (`.opencode/`).
- **Reaplicação segura.** Entry points existentes só são substituídos após uma
  confirmação para a operação inteira, com backup em caso de conflito.
- **Skills compostas.** Agentes carregam apenas as skills necessárias para a
  tarefa, sem carregar o catálogo inteiro.
- **Local-first e offline.** Regras de desenvolvimento e testes rodam sem
  serviços externos; comportamento de cloud é validado em sandbox, nunca em
  produção.
- **Agnóstico de usuário.** Sem suposições sobre nomes de usuário, e-mails,
  hosts ou configuração pessoal de ambiente.

## Fluxo dos agentes

```mermaid
flowchart TD
    U[Pedido do usuário] --> ROUTER{Selecionar entrypoint}

    ROUTER --> AMA[ama / explore<br/>exploração read-only]
    ROUTER --> SPEC[spec<br/>requisitos]
    ROUTER --> ARCH[arch<br/>arquitetura]
    ROUTER --> DEV[dev<br/>implementação]
    ROUTER --> START[start-project<br/>iniciação de projeto]
    ROUTER --> REVIEW0[Revisão especialista<br/>privacy / sec / dba / sysadmin]

    START --> A1[ama / explore]
    START --> A2[spec]
    START --> A3[arch]
    START --> A4[sec / privacy]

    A1 --> PLAN[Plano pronto para decisão<br/>e manifesto de scaffold]
    A2 --> PLAN
    A3 --> PLAN
    A4 --> PLAN

    PLAN --> APPROVAL{Aprovação do usuário}
    APPROVAL --> SCAFFOLD[Scaffold aprovado]
    APPROVAL --> DEV
    APPROVAL --> SYS[sysadmin]
    APPROVAL --> DBA[dba]

    DEV --> TESTS[Testes e verificação]
    SCAFFOLD --> TESTS
    SYS --> TESTS
    DBA --> TESTS

    TESTS --> DOCS[Atualização da documentação]
    DOCS --> REVIEW[Gate de revisão final]
    REVIEW --> DEPLOY[Deploy via humano aprovado<br/>ou pipeline CI/CD]
    DEPLOY --> DONE[Verificação pós-deploy<br/>e handoff]
```

Ciclo: **Roteamento → Análise → Plano → Aprovação → Implementação/Scaffold →
Testes → Documentação → Revisão → Deploy → Verificação/Handoff**.

Agentes não fazem deploy em produção por padrão. O deploy ocorre por um humano
aprovado ou pipeline protegido, com rollback e verificações pós-deploy.

## Agentes

| Agente | Propósito | Comando |
|---|---|---|
| `ama` | Perguntas, exploração de código e debug somente leitura | `/ama` |
| `spec` | Requisitos, critérios de aceitação, perguntas em aberto, fatiamento | `/spec` |
| `arch` | Opções de arquitetura, decisão, contratos, riscos | `/arch` |
| `start-project` | Plano de projeto, manifesto exato de scaffold, arquivos não-aplicação aprovados | `/start-project` |
| `dev` | Avaliação de risco, implementação, verificação, documentação | `/dev` |
| `privacy` | Revisão independente de privacidade e proteção de dados, somente leitura | `/privacy` |
| `sec` | Revisão independente de segurança, somente leitura | `/sec` |
| `dba` | Revisão de banco ou mudanças locais de desenvolvimento | `/dba` |
| `sysadmin` | CI/CD, containers, IaC, ambientes, observabilidade, releases | `/sysadmin` |

O `start-project` orquestra especialistas somente leitura (`ama`, `explore`,
`spec`, `arch`, `sec`, `privacy`) dentro da própria execução. Ele nunca delega
para agentes com escrita; `dev`, `sysadmin` e `dba` são handoffs separados e
posteriores.

## Skills

### Engenharia e fundamentos de projeto

| Skill | Foco |
|---|---|
| `git` | GitLab Flow, remotos duplos, convenções de commit, pull/push seguro. |
| `agent-vcs-isolation` | Um workspace isolado por subagente mutante (worktree/workspace). |
| `mise` | Toolchains, tasks, instalações com lock, trust, sandboxing. |
| `node-package-manager` | Detecção de pnpm/Yarn/npm, lockfiles, workspaces, CI. |
| `varlock` | `.env.schema`, validação tipada de env, plugins de segredos, leak detection. |
| `project-scaffolding` | Layouts multi-linguagem, manifestos, configs iniciais (incl. Node.js/TypeScript). |
| `project-todo` | Uma tarefa por arquivo em `.opencode/todo`. |
| `design-patterns` | Seleção de padrões, rotas de refactoring, revisão de abstrações. |
| `consortium` | Seleção e conformidade de standards IEEE/W3C/WHATWG/IETF/Ecma/Unicode. |
| `documentation` | README, specs, ADRs, runbooks, postmortems, diagramas. |
| `openspec-setup` | Configuração do CLI OpenSpec, specs/changes, `.agents/skills/`, upgrade/validação. |
| `testing` | Testes de aceitação/E2E a partir de critérios, isolamento, anti-flakiness. |
| `versioning` | SemVer/CalVer, compatibilidade de API/schema, depreciação, releases. |
| `shell` | Scripts POSIX `sh` e análise read-only de sistemas Unix/BSD. |

### Web, UI e marca

| Skill | Foco |
|---|---|
| `web-frontend` | Política frontend: acessibilidade, CWV, SEO, formulários, integração Hotwire. |
| `web-backend` | Política backend: validação, auth/sessão/CSRF, SSR, fronteiras de dados. |
| `html` | Semântica WHATWG HTML, formulários, mídia, tabelas, embedding, validação. |
| `css` | Cascade, layers, Flexbox/Grid, responsivo, container queries, temas. |
| `javascript` | ECMAScript, módulos, async/promises, APIs DOM, runtime do navegador. |
| `angular` | Componentes Angular, signals, rotas, forms, SSR, testes. |
| `vue` | Vue/Nuxt, Composition API, Pinia, router, SSR/hidratação. |
| `svelte` | Svelte/SvelteKit, runes/stores, load, form actions, adapters. |
| `tailwind` | Config Tailwind v3/v4, tokens, variantes, purge, migração. |
| `i18n` | Mensagens ICU, plurais, formatação CLDR, RTL/bidi, rotas, fluxo. |
| `web-components` | Shadow DOM, slots, CSS parts, ARIA, custom elements, design systems. |
| `brand-identity` | Fonte de verdade da marca, pacote de spec `brand/`, style tiles, tokens, UI/UX, logos/SVGs, e-mail, microcopy. |
| `pwa` | Manifest, installability, service workers, offline, push, restrições de iOS. |
| `bimi` | Logos em e-mail com DMARC, SVG Tiny PS, registros DNS, VMC/CMC. |

### APIs e contratos

| Skill | Foco |
|---|---|
| `http` | Semântica, headers, cache, cookies, retries, SSRF/CORS, middleware. |
| `rest` | Modelagem de recursos, HATEOAS, paginação, problem details, versionamento. |
| `graphql` | SDL, resolvers, DataLoader, limites de query, conexões Relay. |
| `rpc` | Contratos gRPC/Protobuf, streaming, deadlines, resiliência. |
| `openrpc` | Contratos OpenRPC/JSON-RPC, ConnectRPC, tRPC, Cap'n Proto. |
| `soap-xml` | WSDL/XSD, envelopes/faults SOAP, WS-Security, parsing seguro contra XXE. |
| `realtime-streams` | WebSocket/SSE/streaming HTTP, heartbeats, backpressure, retomada. |

### Cloud, infraestrutura e operações

| Skill | Foco |
|---|---|
| `aws` | Arquitetura AWS, IaC, Well-Architected, IAM/VPC, custo, migração. |
| `gcp` | Arquitetura GCP, OpenTofu, GKE, serverless, pipelines de dados. |
| `digitalocean` | App Platform, DOKS, databases, Spaces, VPC/load balancers. |
| `cloudflare` | Workers/Pages cf-first, D1/R2/KV/DO/Queues, Zero Trust, WAF. |
| `cloud-security` | Identidade cloud, rede, criptografia, logging, WAF/CDN, segredos. |
| `infrastructure-as-code` | Módulos OpenTofu/Terraform, estado, workspaces, drift, política. |
| `containers` | Builds Docker/Podman, runtime, registries, Compose, Swarm. |
| `kubernetes` | Hardening de cluster/workload, RBAC, network policy, GitOps. |
| `network` | VPC/VNet, roteamento, segmentação, DNS, load balancing, links híbridos. |
| `ci-cd-security` | Hardening de pipeline, OIDC, SAST/DAST/SCA, SBOM, assinatura. |
| `zero-trust-access` | Acesso Teleport para SSH, Kubernetes, databases, apps. |
| `incident` | Triagem de outage, RCA, logs/métricas/traces, postmortems. |

### Segurança, privacidade e identidade

| Skill | Foco |
|---|---|
| `devsecops` | Processo de SDLC seguro, governança de risco, evidência de controles, roteamento entre skills de segurança. |
| `security` | Modelagem de ameaças, hardening, criptografia, segredos, defesa de runtime, triagem de vulnerabilidades. |
| `privacy` | Governança de dados pessoais: classificação, minimização, consentimento, retenção/erasão, DSRs, redação de PII. |
| `identity-auth-architect` | OAuth/OIDC/SAML, SSO, JWT, passkeys/WebAuthn, IdPs. |

### Linguagens, frameworks e arquitetura de aplicação

| Skill | Foco |
|---|---|
| `java` | Java puro 8–25, padrões do JDK, concorrência, diagnósticos de JVM. |
| `spring` | Spring Framework/Boot, Web, Data, Security, Cloud, Batch, messaging. |
| `gradle` | Kotlin DSL, Version Catalogs, build-logic, toolchains, Configuration Cache. |
| `golang` | Serviços, bibliotecas e CLIs Go idiomáticos, concorrência, erros. |
| `python` | Python 3 sênior: tipagem, arquitetura, concorrência, segurança, testes. |
| `godot` | Godot 4.x, GDScript tipado, composição, padrões de jogos, performance. |
| `nestjs` | Módulos/DI, controllers, validação DTO, guards, interceptors, testes. |
| `ruby` | Idiomas da linguagem, gems/Bundler, RSpec/Minitest, RuboCop, segurança. |
| `rails` | MVC, Active Record, migrations, jobs, mailers, Cable, Hotwire, upgrades. |
| `reactive` | Streams RxJS e WebFlux/Reactor, backpressure, schedulers. |
| `multitenant` | Isolamento de tenants, particionamento, control/application planes. |

### Dados e bancos

| Skill | Foco |
|---|---|
| `dba` | Schema/migrations, índices e plans, locking, RLS, saúde operacional. |

### Exploração somente leitura

| Skill | Foco |
|---|---|
| `ama` | Ask Me Anything: explicar código e depurar lendo, nunca editando. |

## Regras de desenvolvimento

Os arquivos em `instructions/` são as regras principais de desenvolvimento.
São carregados via `instructions` em `config/opencode.jsonc`:

| Instrução | Papel |
|---|---|
| `core-design-values` | Código limpo, fronteiras de arquitetura, SOLID, DRY, API fluency, padrões de projeto. |
| `engineering-practices` | Segurança, privacidade, standards, troubleshooting, escala, testes, fundamentos de CS. |
| `project-discipline` | Escopo, ownership, controle de mudança, reversibilidade, entrega, colaboração. |
| `docs` | Documentação obrigatória para toda mudança, com padrão por caso. |
| `local-first` | Aplicações e testes rodam localmente e offline, sem dependências externas. |
| `quality-assurance` | Testes, auto-revisão, revisão de design, gestão de riscos e observabilidade por mudança. |
| `agent-orchestration` | Fan-out por contrato, fatias verticais, ownership, handoff, integração. |

O fluxo Git/GitLab fica na skill `git` e carrega sob demanda.

## Instalação

Requer OpenCode V2. O instalador nunca usa `sudo`.

```sh
./install.sh            # global (padrão)
./install.sh --project  # local ao projeto (.opencode/)
./install.sh --copy     # copiar em vez de symlink
./install.sh --help     # todas as opções
```

Ou pelo npm:

```sh
npm install --global @filipefariasc/silver-bullet
silver-bullet install --project
```

O OpenSpec é opcional e instalado separadamente. A skill `openspec-setup` usa
o CLI oficial e não o empacota.

Para o checkout deste repositório:

```sh
./setup/opencode.sh
./setup/opencode.sh --clean   # remover symlinks quebrados gerenciados
```

## Uso

| Comando | O que faz |
|---|---|
| `/ama <pergunta>` | Resposta ou exploração somente leitura. |
| `/spec <pedido>` | Transforma pedido ambíguo em requisitos com critérios testáveis. |
| `/arch <pedido>` | Compara opções e propõe decisão, contratos, riscos, fatiamento. |
| `/start-project <pedido>` | Planeja o projeto e cria só arquivos não-aplicação aprovados (módulos baseline TS opcionais). |
| `/dev <pedido>` | Avalia risco, implementa, verifica, documenta, reporta evidências. |
| `/todo <tarefa>` | Adiciona ou move um arquivo de tarefa em `.opencode/todo`. |
| `/privacy <diff>` | Revisão independente de privacidade. |
| `/sec <diff>` | Revisão independente de segurança. |
| `/dba <review\|develop>` | Auditoria de banco ou mudanças locais de banco. |
| `/sysadmin <pedido>` | Prepara CI/CD, containers, IaC, observabilidade e releases sem deploy remoto. |

`@ama` (e outros nomes de skill) carrega uma skill explicitamente em qualquer
sessão.

## Licença

Licença Mozilla Public License 2.0 (MPL-2.0). Veja [LICENSE](LICENSE).
