> Idioma: **Português (BR)** · [English](README.md.en)

# Bala D. Prata

Uma coleção de **agentes**, **comandos**, **instruções** e **skills** para o
[OpenCode](https://opencode.ai), escrita apenas com os formatos nativos da
ferramenta.

O projeto mantém uma única fonte de verdade no repositório e a expõe ao OpenCode
por meio de pontos de entrada finos (symlinks). Nada é copiado: editar o artefato
canônico atualiza o entry point imediatamente.

## Princípios de design

- **OpenCode-first.** Os artefatos usam os formatos nativos do OpenCode V2 para
  agentes, comandos, skills, instruções e configuração.
- **Fonte de verdade única.** Os arquivos canônicos ficam nas pastas do
  repositório; os entry points são apenas symlinks.
- **Agnóstico de usuário.** O projeto não contém suposições sobre nomes de
  usuário, e-mails, hosts ou configuração pessoal de ambiente.
- **Symlink, nunca cópia.** As edições nos artefatos canônicos são refletidas
  imediatamente e nada é duplicado.
- **Segurança da operação inteira.** Ao reaplicar, o `setup/opencode.sh` pergunta
  uma única vez para toda a operação, evitando mudanças parciais.

## Estrutura do repositório

```text
.
├── agents/         # uma subpasta por agente   -> agents/<nome>/AGENT.md
├── commands/       # uma subpasta por comando  -> commands/<nome>/COMMAND.md
├── config/         # configuração do OpenCode  -> config/opencode.jsonc
├── policies/       # instruções persistentes   -> policies/<nome>/POLICY.md
├── skills/         # uma subpasta por skill    -> skills/<nome>/SKILL.md
├── setup/          # setup/opencode.sh
├── LICENSE
├── README.md       # Português (Brasil)
└── README.md.en    # Inglês
```

### Convenção de artefatos

Cada artefato ganha sua própria subpasta dentro da categoria. Cada subpasta
contém um único arquivo de definição, no formato nativo correspondente do
OpenCode:

| Categoria  | Pasta       | Arquivo de definição | Formato OpenCode                                              |
|------------|-------------|----------------------|---------------------------------------------------------------|
| Agentes    | `agents/`   | `AGENT.md`           | frontmatter de agente (`description`, `mode`, `permissions`)  |
| Comandos   | `commands/` | `COMMAND.md`         | frontmatter de comando + `$ARGUMENTS`                         |
| Instruções | `policies/` | `POLICY.md`          | Markdown puro; carregado como `AGENTS.md` ou via `instructions` |
| Skills     | `skills/`   | `SKILL.md`           | frontmatter de skill (`name`, `description`)                  |

### Regras de desenvolvimento

- [`policies/core-design-values/POLICY.md`](policies/core-design-values/POLICY.md)
  — valores de design para código novo ou alterado.
- [`policies/project-discipline/POLICY.md`](policies/project-discipline/POLICY.md)
  — disciplina padrão de mudanças, aplicada quando o repositório não exige
  padrões mais rígidos.
- [`policies/vcs-git/POLICY.md`](policies/vcs-git/POLICY.md)
  — convenções de Git, GitLab Flow e remotos duplos.

As três são carregadas pelo OpenCode via `instructions` declarado em
`config/opencode.jsonc`.

### O agente `ama`

`ama` significa **Ask Me Anything** (Pergunte-me qualquer coisa). É um subagente
somente leitura, definido em [`agents/ama/AGENT.md`](agents/ama/AGENT.md):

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

O comando `/ama` fica em [`commands/ama/COMMAND.md`](commands/ama/COMMAND.md) e
seleciona o agente `ama`:

```markdown
---
description: "Ask Me Anything (AMA) — read-only Q&A agent that explores code without making changes"
agent: ama
---

Follow the `ama` skill and answer: $ARGUMENTS
```

## Setup

Requer OpenCode V2.

```sh
./setup/opencode.sh
```

O script cria symlinks relativos dos pontos de entrada esperados pelo OpenCode
para os artefatos canônicos:

| Ponto de entrada                  | Origem                                |
|-----------------------------------|---------------------------------------|
| `.opencode/agents/ama.md`         | `agents/ama/AGENT.md`                 |
| `.opencode/skills/ama/SKILL.md`   | `skills/ama/SKILL.md`                 |
| `.opencode/commands/ama.md`       | `commands/ama/COMMAND.md`             |
| `AGENTS.md`                       | `policies/portugues-brasileiro/POLICY.md` |
| `opencode.jsonc`                  | `config/opencode.jsonc`               |

O `opencode.jsonc` canônico declara `instructions` para as políticas de design,
disciplina de projeto e VCS; o `AGENTS.md` aponta para a política de idioma.

### Comportamento

- **Sem argumentos.** O script sempre configura o OpenCode.
- **Origem ausente** → erro, sai com código diferente de zero.
- **Ponto de entrada existente detectado** → pergunta uma única vez, para toda a
  operação: `Continue and replace all? [y/N]`. Qualquer coisa diferente de
  `y`/`Y` aborta sem fazer alterações.
- Em caso de sucesso, os pontos de entrada são symlinks relativos e permanecem
  atualizados automaticamente.

## Uso

- `/ama <pergunta>` executa o comando e responde com o subagente somente leitura.
- `@ama` carrega a skill explicitamente em qualquer sessão.
- A política em `policies/portugues-brasileiro/POLICY.md` é carregada como
  `AGENTS.md` e mantém as respostas em português brasileiro.
- As regras em `policies/core-design-values/`, `policies/project-discipline/` e
  `policies/vcs-git/` são carregadas via `instructions`.

## Licença

Licença Mozilla Public License 2.0 (MPL-2.0). Veja [LICENSE](LICENSE).
