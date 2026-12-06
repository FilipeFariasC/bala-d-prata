#!/bin/sh
# Offline tests for install.sh and setup/opencode.sh.
# Usage: sh scripts/test-install.sh

set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
INSTALL_SH="$REPO_DIR/install.sh"
SETUP_SH="$REPO_DIR/setup/opencode.sh"

fail() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

pass() {
  printf 'ok - %s\n' "$*"
}

assert_file() { [ -f "$1" ] || fail "expected file: $1"; }
assert_dir() { [ -d "$1" ] || fail "expected dir: $1"; }
assert_link() { [ -L "$1" ] || fail "expected symlink: $1"; }
assert_not_link() { [ ! -L "$1" ] || fail "expected not symlink: $1"; }
assert_not_exists() { [ ! -e "$1" ] && [ ! -L "$1" ] || fail "expected absent: $1"; }
assert_exists() { [ -e "$1" ] || [ -L "$1" ] || fail "expected exists: $1"; }

# Verify an exact action/resource/effect triple in an agent's frontmatter.
assert_permission() {
  file=$1
  wanted_action=$2
  wanted_resource=$3
  wanted_effect=$4
  awk -v action="$wanted_action" -v resource="$wanted_resource" -v effect="$wanted_effect" '
    /^---$/ {
      delimiters++
      if (delimiters == 2) exit
      next
    }
    delimiters != 1 { next }
    $1 == "-" && $2 == "action:" {
      current_action = $3
      current_resource = ""
      current_effect = ""
      next
    }
    $1 == "resource:" {
      current_resource = $2
      gsub(/"/, "", current_resource)
      next
    }
    $1 == "effect:" {
      current_effect = $2
      gsub(/"/, "", current_effect)
      if (current_action == action && current_resource == resource && current_effect == effect) found = 1
      next
    }
    END { exit(found ? 0 : 1) }
  ' "$file"
}

tmp_root=$(mktemp -d "${TMPDIR:-/tmp}/bala-d-prata-test.XXXXXX")
cleanup() {
  rm -rf -- "$tmp_root"
}
trap cleanup EXIT INT TERM

# --- syntax checks ---
sh -n "$INSTALL_SH" || fail "sh -n install.sh"
bash --posix -n "$INSTALL_SH" || fail "bash --posix -n install.sh"
if command -v zsh >/dev/null 2>&1; then
  zsh -n "$INSTALL_SH" || fail "zsh -n install.sh"
fi
sh -n "$SETUP_SH" || fail "sh -n setup/opencode.sh"
pass "syntax checks"

# --- start-project contract ---
start_agent="$REPO_DIR/agents/start-project/start-project.md"
start_command="$REPO_DIR/commands/start-project/start-project.md"
assert_file "$start_agent"
assert_file "$start_command"
assert_permission "$start_agent" edit '*' ask || fail "start-project edit must ask"
assert_permission "$start_agent" shell '*' deny || fail "start-project shell must be denied"
assert_permission "$start_agent" subagent '*' deny || fail "start-project subagents must default to deny"
for allowed_agent in ama arch explore privacy sec spec; do
  assert_permission "$start_agent" subagent "$allowed_agent" allow || fail "missing read-only delegate: $allowed_agent"
done
for writer_free_agent in spec arch; do
  assert_permission "$REPO_DIR/agents/$writer_free_agent/$writer_free_agent.md" subagent '*' deny || fail "$writer_free_agent must not launch nested agents"
done
grep -q '^agent: start-project$' "$start_command" || fail "command must select start-project"
grep -q '^subagent: false$' "$start_command" || fail "command must stay in current session"
if grep -q '!`' "$start_command"; then
  fail "command must not contain shell interpolation blocks"
fi
pass "start-project contract"

# --- help ---
"$INSTALL_SH" --help >/dev/null 2>&1 || fail "install --help exit code"
"$SETUP_SH" --help >/dev/null 2>&1 || fail "setup --help exit code"
pass "help"

# --- local symlink install (default) ---
t="$tmp_root/symlink"
mkdir -p "$t"
(cd "$t" && BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" >/dev/null)
assert_link "$t/.opencode/agents/ama.md"
assert_link "$t/.opencode/skills/ama"
assert_link "$t/.opencode/skills/project-todo"
assert_link "$t/.opencode/skills/shell"
assert_file "$t/.opencode/skills/project-todo/SKILL.md"
assert_file "$t/.opencode/skills/shell/SKILL.md"
assert_link "$t/.opencode/skills/multitenant"
assert_file "$t/.opencode/skills/multitenant/SKILL.md"
assert_link "$t/.opencode/skills/reactive"
assert_file "$t/.opencode/skills/reactive/SKILL.md"
assert_link "$t/.opencode/skills/rpc"
assert_file "$t/.opencode/skills/rpc/SKILL.md"
assert_link "$t/.opencode/skills/network"
assert_file "$t/.opencode/skills/network/SKILL.md"
assert_link "$t/.opencode/skills/golang"
assert_file "$t/.opencode/skills/golang/SKILL.md"
assert_link "$t/.opencode/skills/godot"
assert_file "$t/.opencode/skills/godot/SKILL.md"
assert_link "$t/.opencode/skills/identity-auth-architect"
assert_file "$t/.opencode/skills/identity-auth-architect/SKILL.md"
assert_link "$t/.opencode/skills/aws"
assert_file "$t/.opencode/skills/aws/SKILL.md"
assert_link "$t/.opencode/skills/cloudflare"
assert_file "$t/.opencode/skills/cloudflare/SKILL.md"
assert_link "$t/.opencode/skills/gcp"
assert_file "$t/.opencode/skills/gcp/SKILL.md"
assert_link "$t/.opencode/skills/digitalocean"
assert_file "$t/.opencode/skills/digitalocean/SKILL.md"
assert_link "$t/.opencode/skills/agent-vcs-isolation"
assert_file "$t/.opencode/skills/agent-vcs-isolation/SKILL.md"
assert_link "$t/.opencode/skills/java"
assert_file "$t/.opencode/skills/java/SKILL.md"
assert_link "$t/.opencode/skills/spring"
assert_file "$t/.opencode/skills/spring/SKILL.md"
assert_link "$t/.opencode/skills/gradle"
assert_file "$t/.opencode/skills/gradle/SKILL.md"
assert_link "$t/.opencode/agents/start-project.md"
assert_file "$t/.opencode/agents/start-project.md"
assert_link "$t/.opencode/commands/start-project.md"
assert_file "$t/.opencode/commands/start-project.md"
assert_link "$t/.opencode/bala-d-prata/instructions"
assert_file "$t/.opencode/opencode.jsonc"
assert_not_link "$t/.opencode/opencode.jsonc"
grep -q '.opencode/bala-d-prata/instructions/' "$t/.opencode/opencode.jsonc" || fail "config not rewritten"
grep -q '"instructions/core-design-values/AGENTS.md"' "$t/.opencode/opencode.jsonc" && fail "config still has old path"
assert_file "$t/.opencode/.bala-d-prata.manifest"
pass "local symlink install"

# --- idempotent rerun ---
(cd "$t" && BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" >/dev/null)
assert_link "$t/.opencode/agents/ama.md"
pass "idempotent rerun"

# --- copy mode ---
t="$tmp_root/copy"
mkdir -p "$t"
(cd "$t" && BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" --copy >/dev/null)
assert_file "$t/.opencode/agents/ama.md"
assert_not_link "$t/.opencode/agents/ama.md"
assert_file "$t/.opencode/agents/start-project.md"
assert_not_link "$t/.opencode/agents/start-project.md"
assert_file "$t/.opencode/commands/start-project.md"
assert_not_link "$t/.opencode/commands/start-project.md"
assert_dir "$t/.opencode/skills/ama"
assert_not_link "$t/.opencode/skills/ama"
assert_file "$t/.opencode/skills/ama/SKILL.md"
assert_dir "$t/.opencode/bala-d-prata/instructions"
assert_not_link "$t/.opencode/bala-d-prata/instructions"
pass "copy mode"

# --- no instructions ---
t="$tmp_root/noinst"
mkdir -p "$t"
(cd "$t" && BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" --no-instructions >/dev/null)
assert_link "$t/.opencode/agents/ama.md"
assert_not_exists "$t/.opencode/bala-d-prata/instructions"
assert_not_exists "$t/.opencode/opencode.jsonc"
pass "no-instructions"

# --- conflict + force ---
t="$tmp_root/force"
mkdir -p "$t/.opencode/agents"
printf 'custom\n' > "$t/.opencode/agents/ama.md"
if (cd "$t" && BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" >/dev/null 2>&1); then
  fail "expected conflict without --force"
fi
assert_file "$t/.opencode/agents/ama.md"
assert_not_link "$t/.opencode/agents/ama.md"
(cd "$t" && BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" --force >/dev/null)
assert_link "$t/.opencode/agents/ama.md"
backup=$(find "$t/.opencode/.bala-d-prata-backups" -type f -name 'ama.md' | head -1)
[ -n "$backup" ] || fail "expected backup for ama.md"
grep -q 'custom' "$backup" || fail "backup did not preserve content"
pass "conflict and force backup"

# --- uninstall preserves user file ---
t="$tmp_root/uninstall"
mkdir -p "$t"
(cd "$t" && BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" --copy >/dev/null)
printf 'user\n' > "$t/.opencode/agents/my-custom.md"
(cd "$t" && sh "$INSTALL_SH" --uninstall >/dev/null)
assert_file "$t/.opencode/agents/my-custom.md"
assert_not_exists "$t/.opencode/agents/ama.md"
assert_not_exists "$t/.opencode/agents/start-project.md"
assert_not_exists "$t/.opencode/commands/start-project.md"
assert_not_exists "$t/.opencode/skills/ama"
assert_not_exists "$t/.opencode/opencode.jsonc"
assert_not_exists "$t/.opencode/.bala-d-prata.manifest"
pass "uninstall preserves user file"

# --- clean removes only managed dangling symlinks ---
t="$tmp_root/clean"
mkdir -p "$t"
(cd "$t" && BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" >/dev/null)
rm -f "$t/.opencode/agents/ama.md"
ln -s ../../../../nonexistent "$t/.opencode/agents/ama.md"
ln -s ../../../../nonexistent "$t/.opencode/agents/user-custom.md"
ln -s /dev/null "$t/.opencode/agents/user-valid.md"
(cd "$t" && sh "$INSTALL_SH" --clean >/dev/null)
assert_not_exists "$t/.opencode/agents/ama.md"
assert_link "$t/.opencode/agents/user-custom.md"
assert_link "$t/.opencode/agents/user-valid.md"
pass "clean managed dangling symlinks only"

# --- clean no manifest ---
t="$tmp_root/clean-nomanifest"
mkdir -p "$t/.opencode"
(cd "$t" && sh "$INSTALL_SH" --clean >/dev/null)
pass "clean no manifest"

# --- clean piped without clone ---
t="$tmp_root/clean-piped"
mkdir -p "$t/.opencode"
cat > "$t/.opencode/.bala-d-prata.manifest" <<'M'
# bala-d-prata-manifest-v1
link agents/ama.md
M
mkdir -p "$t/.opencode/agents"
ln -s /nope "$t/.opencode/agents/ama.md"
(cat "$INSTALL_SH" | (cd "$t" && sh -s -- --clean >/dev/null))
assert_not_exists "$t/.opencode/agents/ama.md"
pass "clean piped without clone"

# --- piped copy install (simulates curl | sh) ---
t="$tmp_root/piped"
mkdir -p "$t"
before=$(find "${TMPDIR:-/tmp}" -maxdepth 1 -type d -name 'bala-d-prata.*' 2>/dev/null | wc -l | tr -d ' ')
(cat "$INSTALL_SH" | (cd "$t" && BALA_D_PRATA_REPO="$REPO_DIR" sh >/dev/null))
assert_file "$t/.opencode/agents/ama.md"
assert_not_link "$t/.opencode/agents/ama.md"
assert_dir "$t/.opencode/skills/ama"
assert_not_link "$t/.opencode/skills/ama"
assert_file "$t/.opencode/opencode.jsonc"
after=$(find "${TMPDIR:-/tmp}" -maxdepth 1 -type d -name 'bala-d-prata.*' 2>/dev/null | wc -l | tr -d ' ')
[ "$after" -le "$before" ] || fail "leftover temp dirs after piped install (before=$before after=$after)"
pass "piped copy install"

# --- piped with absolute bash path (simulates "$SHELL") ---
if [ -x /bin/bash ]; then
  t="$tmp_root/piped-bash"
  mkdir -p "$t"
  (cat "$INSTALL_SH" | (cd "$t" && BALA_D_PRATA_REPO="$REPO_DIR" /bin/bash >/dev/null))
  assert_file "$t/.opencode/agents/ama.md"
  assert_not_link "$t/.opencode/agents/ama.md"
  pass "piped absolute /bin/bash"
fi

# --- piped with zsh (simulates "$SHELL"=zsh) ---
if command -v zsh >/dev/null 2>&1; then
  t="$tmp_root/piped-zsh"
  mkdir -p "$t"
  (cat "$INSTALL_SH" | (cd "$t" && BALA_D_PRATA_REPO="$REPO_DIR" zsh >/dev/null))
  assert_file "$t/.opencode/agents/ama.md"
  assert_not_link "$t/.opencode/agents/ama.md"
  pass "piped zsh"
fi

# --- sh < install.sh (downloaded file, stdin execution) ---
t="$tmp_root/stdin-file"
mkdir -p "$t"
(cd "$t" && BALA_D_PRATA_REPO="$REPO_DIR" sh < "$INSTALL_SH" >/dev/null)
assert_file "$t/.opencode/agents/ama.md"
assert_not_link "$t/.opencode/agents/ama.md"
pass "sh < install.sh"

# --- piped --link rejected ---
t="$tmp_root/piped-link"
mkdir -p "$t"
if (cat "$INSTALL_SH" | (cd "$t" && BALA_D_PRATA_REPO="$REPO_DIR" sh -s -- --link >/dev/null 2>&1)); then
  fail "expected piped --link to fail"
fi
pass "piped --link rejected"

# --- setup --clean ---
t="$tmp_root/setup-clean"
mkdir -p "$t/repo/setup" "$t/repo/.opencode/agents" "$t/repo/.opencode/commands"
cp "$SETUP_SH" "$t/repo/setup/opencode.sh"
chmod +x "$t/repo/setup/opencode.sh"
ln -s ../../agents/ama/ama.md "$t/repo/.opencode/agents/ama.md"
mkdir -p "$t/repo/agents/arch"
printf 'x\n' > "$t/repo/agents/arch/arch.md"
ln -s ../../agents/arch/arch.md "$t/repo/.opencode/agents/arch.md"
ln -s nowhere "$t/repo/.opencode/agents/custom.md"
ln -s nowhere "$t/repo/.opencode/agents/start-project.md"
ln -s nowhere "$t/repo/.opencode/commands/start-project.md"
(cd "$t/repo" && sh setup/opencode.sh --clean >/dev/null)
assert_not_exists "$t/repo/.opencode/agents/ama.md"
assert_not_exists "$t/repo/.opencode/agents/start-project.md"
assert_not_exists "$t/repo/.opencode/commands/start-project.md"
assert_link "$t/repo/.opencode/agents/arch.md"
assert_link "$t/repo/.opencode/agents/custom.md"
pass "setup --clean"

# --- setup unknown arg fails ---
t="$tmp_root/setup-bad"
mkdir -p "$t/repo/setup"
cp "$SETUP_SH" "$t/repo/setup/opencode.sh"
chmod +x "$t/repo/setup/opencode.sh"
if (cd "$t/repo" && sh setup/opencode.sh --bad >/dev/null 2>&1); then
  fail "expected setup unknown arg to fail"
fi
pass "setup unknown arg fails"

printf '\nAll tests passed.\n'
