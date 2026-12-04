# POSIX shell (IEEE Std 1003.1-2017)

## Target

- Shell command language and utilities as specified by POSIX.1-2017.
- Default shebang for portable scripts: `#!/bin/sh`.
- Use Bash only when required; then `#!/usr/bin/env bash` and document why.

## Portable constructs

- Conditionals: `[ ... ]` / `test`, `case`, `if/elif/else`.
- Loops: `for x in ...; do ...; done`, `while`, `until`.
- Arithmetic: `$(( ... ))` (POSIX arithmetic expansion). Avoid `(( ))` command.
- Functions: `name() { ...; }` (no `function` keyword).
- Parameter expansion: `${var:-default}`, `${var:=default}`, `${var:?msg}`, `${var:+alt}`, `${#var}`, `${var%pat}`, `${var%%pat}`, `${var#pat}`, `${var##pat}`.
- Command substitution: `$(cmd)` (prefer over backticks).
- Redirection: `>`, `>>`, `2>`, `2>&1`, `>/dev/null`, here-docs `<<EOF` / `<<'EOF'`.
- Input: `IFS= read -r line`.
- Options: `getopts` for short options.
- Location: `command -v cmd`, `cd -- "$dir"`.
- Exit: `exit 0` / `exit 1` (or documented code).

## Quoting rules

- Quote variable expansions: `"$var"`, `"${var}"`.
- Quote command substitutions: `"$(cmd)"`.
- Preserve args: `"$@"` (never unquoted `$*` for argument passing).
- Use `--` to end options: `rm -- "$file"`, `grep -- "$pat" "$file"`.
- Do not quote globs intentionally used for expansion; otherwise quote.
- Use single quotes for literal strings; double quotes when expansion needed.

## Bashism table (avoid in `#!/bin/sh`)

| Bashism / non-portable | POSIX alternative |
|---|---|
| `[[ ... ]]` | `[ ... ]` / `case` |
| `(( i++ ))` | `i=$((i + 1))` |
| `function f {}` | `f() { ...; }` |
| `source file` | `. file` |
| `local var` | use function-scoped naming / subshell; or document target shell |
| `declare/typeset` | plain assignment / `readonly` (portable subset) |
| `${var//a/b}` | `printf '%s\n' "$var" | sed 's/a/b/g'` (careful) |
| `${var,,}` `${var^^}` | `tr`/`awk` as needed |
| `echo -e/-n` | `printf '%b'` / `printf '%s'` |
| `read -p` | `printf 'Prompt: '; IFS= read -r var` |
| `<<<` here-string | here-doc or `printf ... | cmd` |
| `<(cmd)` | temp file/FIFO or restructure pipeline |
| `set -o pipefail` | check pipeline components explicitly or target shell feature |
| `&> file` | `>file 2>&1` |
| `|&` | `2>&1 |` |
| `select` | manual menu loop |
| arrays | positional params / newline-delimited files carefully |
| `$RANDOM` | `awk`, `od`/`/dev/urandom` fallback as appropriate |
| `==` in `[` | `=` in `[` |

## Common portability pitfalls

- `sed -i` differs (GNU vs BSD/macOS requires backup suffix). Prefer temp file + `mv`.
- `readlink -f` not portable (macOS). Use `cd/pwd` or python/perl fallback only if available.
- `date -d` GNU-only. BSD uses `-j -f`.
- `grep -P` GNU-only. Use `grep -E` or `awk`.
- `xargs -r` GNU extension. Guard empty input.
- `mktemp` behavior varies; provide fallback.
- `ps`, `top`, `stat`, `tar`, `find` flags vary by OS.
- `echo` behavior varies; use `printf`.
- `which` varies; use `command -v`.

## Error handling

- `set -eu`: exit on unset vars and command failures (with shell-specific caveats).
- Check critical commands explicitly: `cmd || { printf '...\n' >&2; exit 1; }`.
- Capture exit codes when needed: `if cmd; then ...; fi` or `cmd; rc=$?`.
- Use `trap cleanup EXIT INT TERM` for temp dirs/files.
- Do not mask failures with `|| true` unless intentional and commented.

## Validation

```sh
sh -n script.sh                  # syntax (target shell)
bash --posix -n script.sh        # parse check only, not full POSIX proof
zsh -n script.sh                 # parse check only
shellcheck --shell=sh script.sh  # if available
```

When available, test with `dash` or `busybox sh` for stricter POSIX behavior.
