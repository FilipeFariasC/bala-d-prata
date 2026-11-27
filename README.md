> Idioma: **Português (BR)** · [English](README.md.en)

# Bala D. Prata

Uma coleção **agnóstica de ferramentas** de **agentes**, **plugins**, **políticas**,
**skills** e **tarefas** que funciona em ferramentas de codificação agêntica como
Cursor, OpenCode, Claude Code, Codex, Windsurf, Antigravity e outras.

O projeto mantém uma única fonte de verdade portátil e a adapta a cada ferramenta
por meio de pontos de entrada finos (symlinks). Nada é atrelado a um editor, CLI,
plataforma ou usuário específico.

## Princípios de design

- **Fonte de verdade agnóstica de ferramenta.** Os artefatos ficam nas pastas
  canônicas e usam formatos portáveis, com as skills seguindo o padrão aberto
  [Agent Skills](https://agentskills.io).
- **Sem dependência de fornecedor.** Cada ferramenta suportada é opcional via
  `setup.sh`; nenhuma ferramenta é o padrão.
- **Agnóstico de usuário.** O projeto não contém suposições sobre nomes de
  usuário, e-mails, hosts ou configuração pessoal de ambiente.
- **Symlink, nunca cópia.** Todo ponto de entrada de ferramenta é um symlink
  relativo para o artefato canônico, então as edições são refletidas imediatamente
  e nada é duplicado.
- **Segurança da operação inteira.** Ao reaplicar, o `setup.sh` pergunta uma única
  vez para toda a operação, evitando mudanças parciais ou conflitantes.

## Estrutura do repositório

```text
.
├── agents/         # uma subpasta por agente        -> agents/<nome>/
├── commands/       # uma subpasta por comando       -> commands/<nome>/
├── plugins/        # uma subpasta por plugin        -> plugins/<nome>/
├── policies/       # uma subpasta por política      -> policies/<nome>/
├── skills/         # uma subpasta por skill         -> skills/<nome>/
├── tasks/          # uma subpasta por tarefa        -> tasks/<nome>/
├── integrations/   # adaptadores por ferramenta (pontos de entrada)
├── setup.sh        # script de setup POSIX (uma ferramenta por vez)
├── LICENSE
├── README.md       # Português (Brasil)
└── README.md.en    # Inglês
```

### Convenção de artefatos

Cada novo artefato ganha sua **própria subpasta** dentro da categoria. Cada
subpasta contém um único arquivo de definição:

| Categoria | Pasta       | Arquivo de definição |
|-----------|-------------|----------------------|
| Agentes   | `agents/`   | `AGENT.md`           |
| Comandos  | `commands/` | `COMMAND.md`         |
| Plugins   | `plugins/`  | `PLUGIN.md`          |
| Políticas | `policies/` | `POLICY.md`          |
| Skills    | `skills/`   | `SKILL.md`           |
| Tarefas   | `tasks/`    | `TASK.md`            |

As skills usam o formato padrão `SKILL.md` com `name` e `description` no
frontmatter:

```markdown
---
name: example-skill
description: O que esta skill faz e quando usá-la.
---

Instruções, passos e referências ficam aqui.
```

## A skill `ama`

`ama` significa **Ask Me Anything** (Pergunte-me qualquer coisa). É um agente de
perguntas e respostas somente leitura que explora o código sem fazer alterações.
Sua única fonte de verdade é [`skills/ama/SKILL.md`](skills/ama/SKILL.md), escrita
no padrão Agent Skills:

```markdown
---
name: ama
description: "Ask Me Anything (AMA): read-only Q&A agent for exploring code. Use when the user asks questions about the codebase, wants explanations of how things work, or needs help debugging by reading files without making changes."
license: BSD-3-Clause
allowed-tools: Read Grep Glob
metadata:
  version: "1.0"
---

You are a read-only assistant. Your job is to answer questions about the
codebase, explain how things work, and help debug by reading files. You must
never suggest or attempt to modify files or run shell commands.
```

Toda ferramenta aponta para este único arquivo. Nada é copiado.

O comando `/ama` é um artefato canônico separado em
[`commands/ama/COMMAND.md`](commands/ama/COMMAND.md), agnóstico de ferramenta e
também symlinkado:

```markdown
---
name: ama
description: "Ask Me Anything (AMA) — read-only Q&A agent that explores code without making changes"
---

Follow the `ama` skill and answer: $ARGUMENTS
```

## Setup

O `setup.sh` configura o projeto para **uma** ferramenta, criando symlinks
relativos dos pontos de entrada esperados pela ferramenta para os artefatos
canônicos.

```sh
./setup.sh <tool>
```

Ferramentas suportadas e aliases:

| Ferramenta    | Aliases                                              |
|---------------|------------------------------------------------------|
| `cursor`      | `cursor`                                             |
| `opencode`    | `opencode`, `oc`                                     |
| `claude-code` | `claude-code`, `claude`, `claude_code`, `claudecode` |
| `codex`       | `codex`                                              |
| `windsurf`    | `windsurf`, `wind`                                   |
| `antigravity` | `antigravity`, `anti`, `ag`                          |

Pontos de entrada criados por ferramenta (todos symlinks):

| Ferramenta    | Pontos de entrada |
|---------------|-------------------|
| `cursor`      | `.cursor/skills/ama/SKILL.md`<br>`.cursor/commands/ama.md`<br>`.cursor/rules/portugues-brasileiro.mdc`<br>`.cursorrules` |
| `opencode`    | `.opencode/skills/ama/SKILL.md`<br>`.opencode/commands/ama.md`<br>`AGENTS.md` |
| `claude-code` | `.claude/skills/ama/SKILL.md`<br>`CLAUDE.md` |
| `codex`       | `.codex/skills/ama/SKILL.md`<br>`AGENTS.md` |
| `windsurf`    | `.windsurf/skills/ama/SKILL.md`<br>`.windsurf/workflows/ama.md`<br>`.windsurfrules` |
| `antigravity` | `.agents/skills/ama/SKILL.md`<br>`.agents/rules/ama.md`<br>`.agents/rules/portugues-brasileiro.md` |

Os pontos de entrada de skill apontam para `skills/ama/SKILL.md`. Os de comando
apontam para o canônico `commands/ama/COMMAND.md`. Os de idioma apontam para
`policies/portugues-brasileiro/POLICY.md`.

`.agents/skills/` é o local de Agent Skills compartilhado por Antigravity e
OpenCode, então uma única skill `ama` atende ambos. O Antigravity só carrega
arquivos de regras em `.agents/rules/` que declaram um `trigger` no frontmatter.

### Comportamento

- **Argumento ausente** → erro, imprime o uso, sai com código diferente de zero.
- **Ferramenta desconhecida ou `integrations/<tool>` ausente** → erro, sai com
  código diferente de zero.
- **Ponto de entrada existente detectado** → pergunta uma única vez, para toda a
  operação: `Continue and replace all? [y/N]`. Qualquer coisa diferente de
  `y`/`Y` aborta sem fazer alterações.
- Em caso de sucesso, os pontos de entrada são symlinks relativos para o conteúdo
  canônico e permanecem atualizados automaticamente.

## Licença

Licença BSD 3-Clause. Veja [LICENSE](LICENSE).
