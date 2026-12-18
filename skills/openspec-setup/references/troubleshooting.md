# Troubleshooting

## CLI not found

Symptom:

```text
command not found: openspec
```

Install or restore the official CLI:

```sh
npm install --global @fission-ai/openspec@2.4.1
openspec version
```

Do not copy OpenSpec from another machine.

## Wrong Node version

OpenSpec npm CLI requires Node 22.20.0 or newer. Verify:

```sh
node -v
```

Use a supported version or install OpenSpec with the official standalone
installer if Node is not available.

## OpenSpec directory missing

If `openspec/` is absent, initialize:

```sh
openspec init --scope project --tools opencode
```

If it is unexpectedly missing, check Git status and do not recreate specs from
memory.

## Official skills missing

For project scope, verify:

```text
.agents/skills/openspec/
.agents/skills/openspec-explore/
.agents/skills/openspec-propose/
```

If missing, run:

```sh
openspec update --dry-run --json
openspec update
```

Do not copy skills from another project.

## Duplicate OpenSpec artifacts in .opencode

Check for:

```text
.opencode/skills/openspec/
.opencode/skills/openspec-explore/
.opencode/skills/openspec-propose/
.opencode/agents/openspec.md
.opencode/commands/openspec.md
```

If present:

1. Stop and record the conflict.
2. Confirm which copy is authoritative.
3. Remove duplicates only with owner approval.
4. Reinstall Bala artifacts with the normal installer.
5. Run `openspec validate --all`.

Do not delete OpenSpec-managed files from `.agents/skills/`.

## Update conflicts

Symptom:

```text
OpenSpec asks to replace edited global skill files
```

Fix:

```sh
openspec update --dry-run --json
```

Review each diff. If the edits are intentional, keep local copies and record why.
If they are accidental:

```sh
openspec update --force
```

Use `--force` only after owner review; it discards affected edits.

## Validation failures

Run:

```sh
openspec validate --all --json
```

Fix structure first. Then run project tests. A passing `openspec validate` does
not prove behavior.

## Incomplete tasks before archive

OpenSpec warns on incomplete tasks. Options:

1. Finish the task.
2. Update the plan if implementation changed.
3. Split the change if scope grew.
4. Archive with explicit owner approval only if remaining work is accepted.

Do not silently mark tasks complete.

## Conflicting spec systems

If another specification system already exists:

1. Identify the authoritative source.
2. Record the overlap in the change or PR.
3. Ask the owner to choose.
4. Migrate or deprecate deliberately.

Do not duplicate requirements in both systems.

## Scope mistakes

If skills were installed globally but should be project-local:

```sh
openspec init --scope project --tools opencode
```

Commit the resulting `.agents/skills/`. For personal-only tools, global scope is
acceptable.

## Package conflicts

Bala's `@filipefariasc/silver-bullet` package does not include OpenSpec. If
`@fission-ai/openspec` appears as a Bala dependency, treat it as a bug. OpenSpec
must be installed and updated separately.
