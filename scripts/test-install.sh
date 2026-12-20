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
      current_resource = $0
      sub(/^[[:space:]]*resource:[[:space:]]*/, "", current_resource)
      gsub(/^"|"$/, "", current_resource)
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
assert_permission "$start_agent" shell '*' deny || fail "start-project shell must deny by default"
assert_permission "$start_agent" shell 'git status*' allow || fail "git status must be readable"
assert_permission "$start_agent" shell 'git rev-parse*' allow || fail "git rev-parse must be readable"
assert_permission "$start_agent" shell 'git branch --show-current*' allow || fail "git branch must be readable"
assert_permission "$start_agent" shell 'git remote -v*' allow || fail "git remote list must be readable"
assert_permission "$start_agent" shell 'git remote get-url*' allow || fail "git remote URL must be readable"
assert_permission "$start_agent" shell 'git init*' ask || fail "git init must ask"
assert_permission "$start_agent" shell 'sh *git-init-project.sh*' ask || fail "git-init-project.sh must ask"
assert_permission "$start_agent" shell 'sh *git-setup-remotes.sh*' ask || fail "git-setup-remotes.sh must ask"
assert_permission "$start_agent" shell 'mise lock*' ask || fail "mise lock must ask"
assert_permission "$start_agent" subagent '*' deny || fail "start-project subagents must default to deny"
for allowed_agent in ama arch explore privacy sec spec; do
  assert_permission "$start_agent" subagent "$allowed_agent" allow || fail "missing read-only delegate: $allowed_agent"
done
for writer_free_agent in spec arch; do
  assert_permission "$REPO_DIR/agents/$writer_free_agent/$writer_free_agent.md" subagent '*' deny || fail "$writer_free_agent must not launch nested agents"
done
grep -q '^agent: start-project$' "$start_command" || fail "command must use start-project"
grep -q '^subagent: false$' "$start_command" || fail "command must stay in current session"
grep -q 'current project-empty directory' "$start_command" || fail "command must support project-empty current directory"
grep -q 'project-scaffolding' "$start_command" || fail "command must load project-scaffolding"
grep -q 'project-scaffolding' "$start_agent" || fail "agent must load project-scaffolding"
if grep -q '!`' "$start_command"; then
  fail "command must not contain shell interpolation blocks"
fi
grep -q 'project-empty' "$start_agent" || fail "agent must define project-empty target"
grep -q 'default project tooling manager' "$start_agent" || fail "agent must make mise the default"
grep -q '## Mise tooling management' "$start_agent" || fail "agent must define mise workflow"
grep -q 'mise lock' "$start_agent" || fail "agent must gate mise lock"
grep -q 'Do not run:' "$start_agent" || fail "agent must forbid mise install/task/trust"
grep -q 'git-init-project.sh' "$start_agent" || fail "agent must use git-init-project.sh"
grep -q 'git-setup-remotes.sh' "$start_agent" || fail "agent must use git-setup-remotes.sh"
grep -q 'Never overwrite, replace, or add remotes' "$start_agent" || fail "agent must preserve existing remotes"
if grep -q 'VCS initialization, commits, pushes, remotes, and history changes' "$start_agent"; then
  fail "agent still forbids all VCS actions"
fi
pass "start-project contract"

# --- todo command contract ---
todo_command="$REPO_DIR/commands/todo/todo.md"
assert_file "$todo_command"
grep -q '^agent: dev$' "$todo_command" || fail "todo command must use dev"
grep -q '^subagent: false$' "$todo_command" || fail "todo command must stay in current session"
grep -qF '$ARGUMENTS' "$todo_command" || fail "todo command must accept task arguments"
grep -q 'project-todo' "$todo_command" || fail "todo command must load project-todo"
grep -qF '.opencode/todo/' "$todo_command" || fail "todo command must use the task-file tree"
grep -q 'add-task.sh' "$todo_command" || fail "todo command must use add-task.sh"
grep -q 'move-task.sh' "$todo_command" || fail "todo command must use move-task.sh"
grep -q 'validate-todo.sh' "$todo_command" || fail "todo command must validate the tree"
if grep -q '!`' "$todo_command"; then
  fail "todo command must not contain shell interpolation blocks"
fi
pass "todo command contract"

# --- help ---
"$INSTALL_SH" --help >/dev/null 2>&1 || fail "install --help exit code"
"$SETUP_SH" --help >/dev/null 2>&1 || fail "setup --help exit code"
pass "help"

# --- project symlink install (explicit project scope) ---
t="$tmp_root/symlink"
mkdir -p "$t"
(cd "$t" && BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" --project >/dev/null)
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
assert_link "$t/.opencode/skills/mise"
assert_file "$t/.opencode/skills/mise/SKILL.md"
assert_link "$t/.opencode/skills/node-package-manager"
assert_file "$t/.opencode/skills/node-package-manager/SKILL.md"
assert_link "$t/.opencode/skills/varlock"
assert_file "$t/.opencode/skills/varlock/SKILL.md"
assert_link "$t/.opencode/skills/openspec-setup"
assert_file "$t/.opencode/skills/openspec-setup/SKILL.md"
assert_link "$t/.opencode/skills/html"
assert_file "$t/.opencode/skills/html/SKILL.md"
assert_link "$t/.opencode/skills/angular"
assert_file "$t/.opencode/skills/angular/SKILL.md"
assert_link "$t/.opencode/skills/rails"
assert_file "$t/.opencode/skills/rails/SKILL.md"
assert_link "$t/.opencode/skills/openrpc"
assert_file "$t/.opencode/skills/openrpc/SKILL.md"
assert_link "$t/.opencode/skills/project-scaffolding"
assert_file "$t/.opencode/skills/project-scaffolding/SKILL.md"
assert_link "$t/.opencode/skills/bimi"
assert_file "$t/.opencode/skills/bimi/SKILL.md"
assert_link "$t/.opencode/skills/brand-identity"
assert_file "$t/.opencode/skills/brand-identity/SKILL.md"
assert_file "$t/.opencode/skills/brand-identity/brand/manifest.json"
assert_file "$t/.opencode/skills/brand-identity/brand/style-tiles/index.json"
assert_link "$t/.opencode/skills/rest"
assert_file "$t/.opencode/skills/rest/SKILL.md"
assert_link "$t/.opencode/skills/graphql"
assert_file "$t/.opencode/skills/graphql/SKILL.md"
assert_link "$t/.opencode/skills/realtime-streams"
assert_file "$t/.opencode/skills/realtime-streams/SKILL.md"
assert_link "$t/.opencode/skills/soap-xml"
assert_file "$t/.opencode/skills/soap-xml/SKILL.md"
assert_link "$t/.opencode/skills/http"
assert_file "$t/.opencode/skills/http/SKILL.md"
assert_link "$t/.opencode/skills/python"
assert_file "$t/.opencode/skills/python/SKILL.md"
assert_link "$t/.opencode/skills/security"
assert_file "$t/.opencode/skills/security/SKILL.md"
assert_link "$t/.opencode/skills/privacy"
assert_file "$t/.opencode/skills/privacy/SKILL.md"
assert_link "$t/.opencode/agents/start-project.md"
assert_file "$t/.opencode/agents/start-project.md"
assert_link "$t/.opencode/commands/start-project.md"
assert_file "$t/.opencode/commands/start-project.md"
assert_link "$t/.opencode/commands/todo.md"
assert_file "$t/.opencode/commands/todo.md"
assert_link "$t/.opencode/bala-d-prata/instructions"
assert_file "$t/.opencode/opencode.jsonc"
assert_not_link "$t/.opencode/opencode.jsonc"
grep -q '.opencode/bala-d-prata/instructions/' "$t/.opencode/opencode.jsonc" || fail "config not rewritten"
grep -q '"instructions/core-design-values/AGENTS.md"' "$t/.opencode/opencode.jsonc" && fail "config still has old path"
assert_file "$t/.opencode/.bala-d-prata.manifest"
grep -Fq '## Multi-agent workspace content changes' "$t/.opencode/agents/dev.md" ||
  fail "installed dev agent missing workspace content rule"
grep -Fq '## Multi-agent workspace content changes' "$t/.opencode/agents/privacy.md" ||
  fail "installed privacy agent missing workspace content rule"
pass "project symlink install"

# --- idempotent rerun ---
(cd "$t" && BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" --project >/dev/null)
assert_link "$t/.opencode/agents/ama.md"
pass "idempotent rerun"

# --- copy mode ---
t="$tmp_root/copy"
mkdir -p "$t"
(cd "$t" && BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" --project --copy >/dev/null)
assert_file "$t/.opencode/agents/ama.md"
assert_not_link "$t/.opencode/agents/ama.md"
assert_file "$t/.opencode/agents/start-project.md"
assert_not_link "$t/.opencode/agents/start-project.md"
assert_file "$t/.opencode/commands/start-project.md"
assert_not_link "$t/.opencode/commands/start-project.md"
assert_file "$t/.opencode/commands/todo.md"
assert_not_link "$t/.opencode/commands/todo.md"
assert_file "$t/.opencode/skills/mise/SKILL.md"
assert_dir "$t/.opencode/skills/varlock"
assert_not_link "$t/.opencode/skills/varlock"
assert_file "$t/.opencode/skills/varlock/SKILL.md"
assert_dir "$t/.opencode/skills/openspec-setup"
assert_not_link "$t/.opencode/skills/openspec-setup"
assert_file "$t/.opencode/skills/openspec-setup/SKILL.md"
assert_dir "$t/.opencode/skills/css"
assert_not_link "$t/.opencode/skills/css"
assert_file "$t/.opencode/skills/css/SKILL.md"
assert_dir "$t/.opencode/skills/bimi"
assert_not_link "$t/.opencode/skills/bimi"
assert_file "$t/.opencode/skills/bimi/SKILL.md"
assert_dir "$t/.opencode/skills/brand-identity"
assert_not_link "$t/.opencode/skills/brand-identity"
assert_file "$t/.opencode/skills/brand-identity/SKILL.md"
assert_file "$t/.opencode/skills/brand-identity/brand/manifest.json"
assert_file "$t/.opencode/skills/brand-identity/brand/style-tiles/index.json"
assert_dir "$t/.opencode/skills/rest"
assert_not_link "$t/.opencode/skills/rest"
assert_file "$t/.opencode/skills/rest/SKILL.md"
assert_dir "$t/.opencode/skills/graphql"
assert_not_link "$t/.opencode/skills/graphql"
assert_file "$t/.opencode/skills/graphql/SKILL.md"
assert_dir "$t/.opencode/skills/realtime-streams"
assert_not_link "$t/.opencode/skills/realtime-streams"
assert_file "$t/.opencode/skills/realtime-streams/SKILL.md"
assert_dir "$t/.opencode/skills/soap-xml"
assert_not_link "$t/.opencode/skills/soap-xml"
assert_file "$t/.opencode/skills/soap-xml/SKILL.md"
assert_dir "$t/.opencode/skills/http"
assert_not_link "$t/.opencode/skills/http"
assert_file "$t/.opencode/skills/http/SKILL.md"
assert_dir "$t/.opencode/skills/ama"
assert_not_link "$t/.opencode/skills/ama"
assert_file "$t/.opencode/skills/ama/SKILL.md"
assert_dir "$t/.opencode/bala-d-prata/instructions"
assert_not_link "$t/.opencode/bala-d-prata/instructions"
pass "copy mode"

# --- no instructions ---
t="$tmp_root/noinst"
mkdir -p "$t"
(cd "$t" && BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" --project --no-instructions >/dev/null)
assert_link "$t/.opencode/agents/ama.md"
assert_not_exists "$t/.opencode/bala-d-prata/instructions"
assert_not_exists "$t/.opencode/opencode.jsonc"
pass "no-instructions"

# --- conflict + force ---
t="$tmp_root/force"
mkdir -p "$t/.opencode/agents"
printf 'custom\n' > "$t/.opencode/agents/ama.md"
if (cd "$t" && BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" --project >/dev/null 2>&1); then
  fail "expected conflict without --force"
fi
assert_file "$t/.opencode/agents/ama.md"
assert_not_link "$t/.opencode/agents/ama.md"
(cd "$t" && BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" --project --force >/dev/null)
assert_link "$t/.opencode/agents/ama.md"
backup=$(find "$t/.opencode/.bala-d-prata-backups" -type f -name 'ama.md' | head -1)
[ -n "$backup" ] || fail "expected backup for ama.md"
grep -q 'custom' "$backup" || fail "backup did not preserve content"
pass "conflict and force backup"

# --- uninstall preserves user file ---
t="$tmp_root/uninstall"
mkdir -p "$t"
(cd "$t" && BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" --project --copy >/dev/null)
printf 'user\n' > "$t/.opencode/agents/my-custom.md"
(cd "$t" && sh "$INSTALL_SH" --project --uninstall >/dev/null)
assert_file "$t/.opencode/agents/my-custom.md"
assert_not_exists "$t/.opencode/agents/ama.md"
assert_not_exists "$t/.opencode/agents/start-project.md"
assert_not_exists "$t/.opencode/commands/start-project.md"
assert_not_exists "$t/.opencode/commands/todo.md"
assert_not_exists "$t/.opencode/skills/ama"
assert_not_exists "$t/.opencode/opencode.jsonc"
assert_not_exists "$t/.opencode/.bala-d-prata.manifest"
pass "uninstall preserves user file"

# --- clean removes only managed dangling symlinks ---
t="$tmp_root/clean"
mkdir -p "$t"
(cd "$t" && BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" --project >/dev/null)
rm -f "$t/.opencode/agents/ama.md"
ln -s ../../../../nonexistent "$t/.opencode/agents/ama.md"
ln -s ../../../../nonexistent "$t/.opencode/agents/user-custom.md"
ln -s /dev/null "$t/.opencode/agents/user-valid.md"
(cd "$t" && sh "$INSTALL_SH" --project --clean >/dev/null)
assert_not_exists "$t/.opencode/agents/ama.md"
assert_link "$t/.opencode/agents/user-custom.md"
assert_link "$t/.opencode/agents/user-valid.md"
pass "clean managed dangling symlinks only"

# --- clean no manifest ---
t="$tmp_root/clean-nomanifest"
mkdir -p "$t/.opencode"
(cd "$t" && sh "$INSTALL_SH" --project --clean >/dev/null)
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
(cat "$INSTALL_SH" | (cd "$t" && sh -s -- --project --clean >/dev/null))
assert_not_exists "$t/.opencode/agents/ama.md"
pass "clean piped without clone"

# --- piped default global copy install (simulates curl | sh) ---
t="$tmp_root/piped"
mkdir -p "$t/home" "$t/xdg"
before=$(find "${TMPDIR:-/tmp}" -maxdepth 1 -type d -name 'bala-d-prata.*' 2>/dev/null | wc -l | tr -d ' ')
(cat "$INSTALL_SH" | (cd "$t" && HOME="$t/home" XDG_CONFIG_HOME="$t/xdg" BALA_D_PRATA_REPO="$REPO_DIR" sh >/dev/null))
global_dir="$t/xdg/opencode"
assert_file "$global_dir/agents/ama.md"
assert_not_link "$global_dir/agents/ama.md"
assert_dir "$global_dir/skills/ama"
assert_not_link "$global_dir/skills/ama"
assert_file "$global_dir/opencode.jsonc"
grep -q "$global_dir/bala-d-prata/instructions/core-design-values/AGENTS.md" "$global_dir/opencode.jsonc" || fail "global config needs absolute instruction paths"
assert_not_exists "$t/.opencode"
after=$(find "${TMPDIR:-/tmp}" -maxdepth 1 -type d -name 'bala-d-prata.*' 2>/dev/null | wc -l | tr -d ' ')
[ "$after" -le "$before" ] || fail "leftover temp dirs after piped install (before=$before after=$after)"
pass "piped default global copy install"

# --- piped with absolute bash path (simulates "$SHELL") ---
if [ -x /bin/bash ]; then
  t="$tmp_root/piped-bash"
  mkdir -p "$t"
  (cat "$INSTALL_SH" | (cd "$t" && BALA_D_PRATA_REPO="$REPO_DIR" /bin/bash -s -- --project >/dev/null))
  assert_file "$t/.opencode/agents/ama.md"
  assert_not_link "$t/.opencode/agents/ama.md"
  pass "piped absolute /bin/bash"
fi

# --- piped with zsh (simulates "$SHELL"=zsh) ---
if command -v zsh >/dev/null 2>&1; then
  t="$tmp_root/piped-zsh"
  mkdir -p "$t"
  (cat "$INSTALL_SH" | (cd "$t" && BALA_D_PRATA_REPO="$REPO_DIR" zsh -s -- --project >/dev/null))
  assert_file "$t/.opencode/agents/ama.md"
  assert_not_link "$t/.opencode/agents/ama.md"
  pass "piped zsh"
fi

# --- sh < install.sh (downloaded file, stdin execution) ---
t="$tmp_root/stdin-file"
mkdir -p "$t"
(cd "$t" && BALA_D_PRATA_REPO="$REPO_DIR" sh -s -- --project < "$INSTALL_SH" >/dev/null)
assert_file "$t/.opencode/agents/ama.md"
assert_not_link "$t/.opencode/agents/ama.md"
pass "sh < install.sh"

# --- piped --link rejected ---
t="$tmp_root/piped-link"
mkdir -p "$t"
if (cat "$INSTALL_SH" | (cd "$t" && BALA_D_PRATA_REPO="$REPO_DIR" sh -s -- --project --link >/dev/null 2>&1)); then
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
ln -s nowhere "$t/repo/.opencode/commands/todo.md"
(cd "$t/repo" && sh setup/opencode.sh --clean >/dev/null)
assert_not_exists "$t/repo/.opencode/agents/ama.md"
assert_not_exists "$t/repo/.opencode/agents/start-project.md"
assert_not_exists "$t/repo/.opencode/commands/start-project.md"
assert_not_exists "$t/repo/.opencode/commands/todo.md"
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

# --- default global install uses XDG_CONFIG_HOME ---
t="$tmp_root/global-xdg"
mkdir -p "$t/home" "$t/xdg" "$t/project"
(cd "$t/project" && HOME="$t/home" XDG_CONFIG_HOME="$t/xdg" BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" >/dev/null)
g="$t/xdg/opencode"
assert_link "$g/agents/ama.md"
assert_file "$g/agents/ama.md"
assert_link "$g/commands/start-project.md"
assert_file "$g/commands/start-project.md"
assert_link "$g/commands/todo.md"
assert_file "$g/commands/todo.md"
assert_file "$g/bala-d-prata/instructions/core-design-values/AGENTS.md"
assert_file "$g/opencode.jsonc"
grep -q "$g/bala-d-prata/instructions/core-design-values/AGENTS.md" "$g/opencode.jsonc" || fail "global config needs absolute instruction paths"
if grep -q '"instructions/' "$g/opencode.jsonc"; then
  fail "global config still uses relative instruction paths"
fi
assert_not_exists "$t/project/.opencode"
pass "default global XDG install"

# --- explicit global falls back to HOME/.config ---
t="$tmp_root/global-home"
mkdir -p "$t/home" "$t/project"
(cd "$t/project" && HOME="$t/home" XDG_CONFIG_HOME='' BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" --global >/dev/null)
g="$t/home/.config/opencode"
assert_link "$g/agents/ama.md"
assert_file "$g/opencode.jsonc"
assert_not_exists "$t/project/.opencode"
pass "global HOME fallback install"

# --- explicit project scope does not write globally ---
t="$tmp_root/scope-project"
mkdir -p "$t/home" "$t/xdg" "$t/project"
(cd "$t/project" && HOME="$t/home" XDG_CONFIG_HOME="$t/xdg" BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" --project >/dev/null)
assert_link "$t/project/.opencode/agents/ama.md"
assert_not_exists "$t/xdg/opencode"
pass "explicit project scope install"

# --- invalid scope/path arguments fail before writes ---
t="$tmp_root/scope-invalid"
mkdir -p "$t/home" "$t/xdg" "$t/project"
if (cd "$t/project" && HOME="$t/home" XDG_CONFIG_HOME="$t/xdg" sh "$INSTALL_SH" --global --project >/dev/null 2>&1); then
  fail "expected conflicting scope flags to fail"
fi
if (cd "$t/project" && HOME="$t/home" XDG_CONFIG_HOME=relative sh "$INSTALL_SH" >/dev/null 2>&1); then
  fail "expected relative XDG_CONFIG_HOME to fail"
fi
assert_not_exists "$t/project/.opencode"
assert_not_exists "$t/xdg/opencode"
pass "invalid scope arguments"

# --- existing global config is preserved with a merge snippet ---
t="$tmp_root/global-existing-config"
mkdir -p "$t/home" "$t/xdg/opencode" "$t/project"
printf '{\n  // user settings\n  "$schema": "https://opencode.ai/config.json",\n  "model": "user/model",\n}\n' > "$t/xdg/opencode/opencode.jsonc"
cp "$t/xdg/opencode/opencode.jsonc" "$t/expected.jsonc"
g="$t/xdg/opencode"
(cd "$t/project" && HOME="$t/home" XDG_CONFIG_HOME="$t/xdg" BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" >"$t/first.out")
cmp "$t/expected.jsonc" "$g/opencode.jsonc" || fail "global config was modified"
assert_not_link "$g/opencode.jsonc"
assert_file "$g/bala-d-prata/opencode.instructions.jsonc"
grep -q "$g/bala-d-prata/instructions/core-design-values/AGENTS.md" "$g/bala-d-prata/opencode.instructions.jsonc" || fail "merge snippet missing instruction paths"
grep -q 'existing global config preserved' "$t/first.out" || fail "merge guidance missing from report"
(cd "$t/project" && HOME="$t/home" XDG_CONFIG_HOME="$t/xdg" BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" --force >/dev/null)
cmp "$t/expected.jsonc" "$g/opencode.jsonc" || fail "--force replaced global config"
pass "existing global config preserved"

# --- legacy global config is preserved and removed snippet is managed ---
t="$tmp_root/global-legacy-config"
mkdir -p "$t/home" "$t/xdg/opencode" "$t/project"
printf '{\n  // legacy settings\n  "model": "legacy"\n}\n' > "$t/xdg/opencode/opencode.json"
g="$t/xdg/opencode"
(cd "$t/project" && HOME="$t/home" XDG_CONFIG_HOME="$t/xdg" BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" >/dev/null)
cmp "$t/xdg/opencode/opencode.json" "$g/opencode.json" || fail "legacy global config was modified"
assert_not_exists "$g/opencode.jsonc"
assert_file "$g/bala-d-prata/opencode.instructions.jsonc"
grep -q "Merge these instructions entries into $g/opencode.json" "$g/bala-d-prata/opencode.instructions.jsonc" || fail "merge snippet targets the wrong config"
(cd "$t/project" && HOME="$t/home" XDG_CONFIG_HOME="$t/xdg" sh "$INSTALL_SH" --global --uninstall >/dev/null)
assert_file "$g/opencode.json"
assert_not_exists "$g/bala-d-prata/opencode.instructions.jsonc"
assert_not_exists "$g/agents/ama.md"
pass "legacy global config and uninstall"

# --- global and project scopes manage independent artifacts ---
t="$tmp_root/scope-isolation"
mkdir -p "$t/home" "$t/xdg" "$t/project"
(cd "$t/project" && HOME="$t/home" XDG_CONFIG_HOME="$t/xdg" BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" >/dev/null)
(cd "$t/project" && HOME="$t/home" XDG_CONFIG_HOME="$t/xdg" BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" --project >/dev/null)
g="$t/xdg/opencode"
p="$t/project/.opencode"
assert_link "$g/agents/ama.md"
assert_link "$p/agents/ama.md"
rm -f "$g/agents/ama.md"
ln -s nowhere "$g/agents/ama.md"
(cd "$t/project" && HOME="$t/home" XDG_CONFIG_HOME="$t/xdg" sh "$INSTALL_SH" --global --clean >/dev/null)
assert_not_exists "$g/agents/ama.md"
assert_link "$p/agents/ama.md"
(cd "$t/project" && HOME="$t/home" XDG_CONFIG_HOME="$t/xdg" sh "$INSTALL_SH" --global --uninstall >/dev/null)
assert_not_exists "$g/agents/ama.md"
assert_link "$p/agents/ama.md"
(cd "$t/project" && HOME="$t/home" XDG_CONFIG_HOME="$t/xdg" sh "$INSTALL_SH" --project --uninstall >/dev/null)
assert_not_exists "$p/agents/ama.md"
pass "scope isolation"

# --- jq merges an existing global JSON config ---
if command -v jq >/dev/null 2>&1; then
  t="$tmp_root/jq-merge"
  mkdir -p "$t/home" "$t/xdg/opencode" "$t/project"
  printf '{\n  "$schema": "https://opencode.ai/config.json",\n  "model": "user/model",\n  "instructions": ["/keep.md"]\n}\n' > "$t/xdg/opencode/opencode.jsonc"
  g="$t/xdg/opencode"
  (cd "$t/project" && HOME="$t/home" XDG_CONFIG_HOME="$t/xdg" BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" >"$t/first.out")
  jq -e --arg canonical "$g/bala-d-prata/instructions/core-design-values/AGENTS.md" '
    .model == "user/model"
    and .instructions[0] == "/keep.md"
    and (.instructions | index($canonical)) != null
  ' "$g/opencode.jsonc" >/dev/null || fail "jq merge lost settings or instruction order"
  assert_not_exists "$g/bala-d-prata/opencode.instructions.jsonc"
  backup_count=$(find "$g/.bala-d-prata-backups" -type f 2>/dev/null | wc -l | tr -d ' ')
  [ "$backup_count" -ge 1 ] || fail "jq merge did not create a backup"
  (cd "$t/project" && HOME="$t/home" XDG_CONFIG_HOME="$t/xdg" BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" >"$t/second.out")
  grep -q 'instruction entries already present' "$t/second.out" || fail "jq merge is not idempotent"
  second_count=$(find "$g/.bala-d-prata-backups" -type f 2>/dev/null | wc -l | tr -d ' ')
  [ "$second_count" -eq "$backup_count" ] || fail "idempotent merge created another backup"
  (cd "$t/project" && HOME="$t/home" XDG_CONFIG_HOME="$t/xdg" sh "$INSTALL_SH" --global --uninstall >/dev/null)
  assert_file "$g/opencode.jsonc"
  grep -q '/keep.md' "$g/opencode.jsonc" || fail "uninstall removed merged user instruction"
  pass "jq auto merge"

  t="$tmp_root/jq-merge-missing-instructions"
  mkdir -p "$t/home" "$t/xdg/opencode" "$t/project"
  printf '{"model":"user/model"}\n' > "$t/xdg/opencode/opencode.jsonc"
  g="$t/xdg/opencode"
  (cd "$t/project" && HOME="$t/home" XDG_CONFIG_HOME="$t/xdg" BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" >/dev/null)
  jq -e '.model == "user/model" and ( (.instructions // []) | length) == 7' "$g/opencode.jsonc" >/dev/null || fail "jq merge did not add missing instructions"
  pass "jq adds missing instructions array"

  # --- unsafe jq targets fall back to a snippet ---
  t="$tmp_root/jq-fallback-shape"
  mkdir -p "$t/home" "$t/xdg/opencode" "$t/project"
  printf '[]\n' > "$t/xdg/opencode/opencode.jsonc"
  cp "$t/xdg/opencode/opencode.jsonc" "$t/expected.jsonc"
  g="$t/xdg/opencode"
  (cd "$t/project" && HOME="$t/home" XDG_CONFIG_HOME="$t/xdg" BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" >/dev/null)
  cmp "$t/expected.jsonc" "$g/opencode.jsonc" || fail "non-object config was modified"
  assert_file "$g/bala-d-prata/opencode.instructions.jsonc"
  pass "jq fallback for invalid config shape"

  t="$tmp_root/jq-fallback-array"
  mkdir -p "$t/home" "$t/xdg/opencode" "$t/project"
  printf '{"instructions":"not-an-array"}\n' > "$t/xdg/opencode/opencode.jsonc"
  cp "$t/xdg/opencode/opencode.jsonc" "$t/expected.jsonc"
  g="$t/xdg/opencode"
  (cd "$t/project" && HOME="$t/home" XDG_CONFIG_HOME="$t/xdg" BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" >/dev/null)
  cmp "$t/expected.jsonc" "$g/opencode.jsonc" || fail "non-array instructions were modified"
  assert_file "$g/bala-d-prata/opencode.instructions.jsonc"
  pass "jq fallback for non-array instructions"

  t="$tmp_root/jq-fallback-symlink"
  mkdir -p "$t/home" "$t/xdg/opencode" "$t/project"
  printf '{"model":"linked"}\n' > "$t/user.jsonc"
  cp "$t/user.jsonc" "$t/expected.jsonc"
  ln -s "$t/user.jsonc" "$t/xdg/opencode/opencode.jsonc"
  g="$t/xdg/opencode"
  (cd "$t/project" && HOME="$t/home" XDG_CONFIG_HOME="$t/xdg" BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" >/dev/null)
  assert_link "$g/opencode.jsonc"
  cmp "$t/expected.jsonc" "$t/user.jsonc" || fail "symlinked config target was modified"
  assert_file "$g/bala-d-prata/opencode.instructions.jsonc"
  pass "jq fallback for symlinked config"

  t="$tmp_root/jq-fallback-ambiguous"
  mkdir -p "$t/home" "$t/xdg/opencode" "$t/project"
  printf '{"model":"jsonc"}\n' > "$t/xdg/opencode/opencode.jsonc"
  printf '{"model":"json"}\n' > "$t/xdg/opencode/opencode.json"
  cp "$t/xdg/opencode/opencode.jsonc" "$t/expected.jsonc"
  cp "$t/xdg/opencode/opencode.json" "$t/expected.json"
  g="$t/xdg/opencode"
  (cd "$t/project" && HOME="$t/home" XDG_CONFIG_HOME="$t/xdg" BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" >/dev/null)
  cmp "$t/expected.jsonc" "$g/opencode.jsonc" || fail "ambiguous jsonc config was modified"
  cmp "$t/expected.json" "$g/opencode.json" || fail "ambiguous json config was modified"
  assert_file "$g/bala-d-prata/opencode.instructions.jsonc"
  pass "jq fallback for ambiguous configs"

  # --- jq unavailable keeps the snippet path ---
  t="$tmp_root/jq-unavailable"
  mkdir -p "$t/home" "$t/xdg/opencode" "$t/project"
  printf '{"model":"user/model"}\n' > "$t/xdg/opencode/opencode.jsonc"
  cp "$t/xdg/opencode/opencode.jsonc" "$t/expected.jsonc"
  g="$t/xdg/opencode"
  (cd "$t/project" && HOME="$t/home" XDG_CONFIG_HOME="$t/xdg" BALA_D_PRATA_JQ=/nonexistent/jq BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" >/dev/null)
  cmp "$t/expected.jsonc" "$g/opencode.jsonc" || fail "config changed when jq was unavailable"
  assert_file "$g/bala-d-prata/opencode.instructions.jsonc"
  pass "jq unavailable fallback"

  # --- a successful merge removes an obsolete snippet ---
  t="$tmp_root/jq-snippet-upgrade"
  mkdir -p "$t/home" "$t/xdg/opencode" "$t/project"
  printf '{"model":"user/model"}\n' > "$t/xdg/opencode/opencode.jsonc"
  g="$t/xdg/opencode"
  (cd "$t/project" && HOME="$t/home" XDG_CONFIG_HOME="$t/xdg" BALA_D_PRATA_JQ=/nonexistent/jq BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" >/dev/null)
  assert_file "$g/bala-d-prata/opencode.instructions.jsonc"
  (cd "$t/project" && HOME="$t/home" XDG_CONFIG_HOME="$t/xdg" BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" >/dev/null)
  jq -e --arg canonical "$g/bala-d-prata/instructions/core-design-values/AGENTS.md" '
    (.instructions | index($canonical)) != null
  ' "$g/opencode.jsonc" >/dev/null || fail "snippet upgrade did not merge entries"
  assert_not_exists "$g/bala-d-prata/opencode.instructions.jsonc"
  pass "snippet replaced by jq merge"
else
  pass "jq merge tests skipped (jq not installed)"
fi

# --- Orca skills are opt-in ---
fake_orca_bin="$tmp_root/fake-orca-bin"
mkdir -p "$fake_orca_bin"
for fake_name in orca orca-ide orca-dev; do
  cat > "$fake_orca_bin/$fake_name" <<'FAKE_ORCA'
#!/bin/sh
printf '%s\n' "${0##*/} $*" >> "${ORCA_TEST_LOG:?ORCA_TEST_LOG is required}"
exit 0
FAKE_ORCA
  chmod +x "$fake_orca_bin/$fake_name"
done

# Disabled by default: even an available CLI must not be called.
t="$tmp_root/orca-off"
mkdir -p "$t"
: > "$t/orca.log"
(cd "$t" && PATH="$fake_orca_bin:$PATH" ORCA_TEST_LOG="$t/orca.log" ORCA_CLI_COMMAND='' ORCA_DEV_REPO_ROOT='' BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" --project >/dev/null)
[ ! -s "$t/orca.log" ] || fail "Orca CLI ran without --with-orca"
assert_link "$t/.opencode/agents/ama.md"
assert_not_exists "$t/.opencode/skills/orca-cli"
pass "orca disabled by default"

# Project opt-in: explicit CLI, eight skills, and --local scope.
t="$tmp_root/orca-project"
mkdir -p "$t"
: > "$t/orca.log"
(cd "$t" && ORCA_CLI_COMMAND="$fake_orca_bin/orca" ORCA_TEST_LOG="$t/orca.log" BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" --project --with-orca >"$t/install.out")
orca_calls=$(wc -l < "$t/orca.log" | tr -d '[:space:]')
[ "$orca_calls" -eq 1 ] || fail "expected one Orca invocation, got $orca_calls"
orca_args=$(cat "$t/orca.log")
case "$orca_args" in
  "orca skills install "*) ;;
  *) fail "unexpected Orca invocation: $orca_args" ;;
esac
case "$orca_args" in
  *" --local") ;;
  *) fail "project Orca install must pass --local: $orca_args" ;;
esac
for orca_skill in orca-cli orchestration orca-computer-use orca-linear orca-emulator orca-emulator-android orca-per-workspace-env orca-plugin-authoring; do
  case "$orca_args" in
    *" --skill $orca_skill"*) ;;
    *) fail "missing Orca skill argument: $orca_skill" ;;
  esac
done
assert_not_exists "$t/.opencode/skills/orca-cli"
assert_not_exists "$t/.opencode/skills/orchestration"
grep -q '8 skills installed with' "$t/install.out" || fail "Orca install summary missing"
pass "orca project opt-in"

# Global opt-in: no --local.
t="$tmp_root/orca-global"
mkdir -p "$t/home" "$t/xdg" "$t/project"
: > "$t/orca.log"
(cd "$t/project" && HOME="$t/home" XDG_CONFIG_HOME="$t/xdg" PATH="$fake_orca_bin:$PATH" ORCA_TEST_LOG="$t/orca.log" ORCA_CLI_COMMAND='' ORCA_DEV_REPO_ROOT='' BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" --with-orca >/dev/null)
orca_args=$(cat "$t/orca.log")
case "$orca_args" in
  *" --local") fail "global Orca install must not pass --local: $orca_args" ;;
esac
assert_file "$t/xdg/opencode/agents/ama.md"
assert_not_exists "$t/xdg/opencode/skills/orca-cli"
pass "orca global opt-in"

# Linux resolves orca-ide, never bare orca (which may be the GNOME screen reader).
if [ "$(uname -s 2>/dev/null)" = 'Linux' ]; then
  t="$tmp_root/orca-linux"
  mkdir -p "$t"
  : > "$t/orca.log"
  (cd "$t" && ORCA_CLI_COMMAND='' ORCA_DEV_REPO_ROOT='' PATH="$fake_orca_bin:$PATH" ORCA_TEST_LOG="$t/orca.log" BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" --project --with-orca >/dev/null)
  grep -q '^orca-ide skills install ' "$t/orca.log" || fail "Linux Orca install must use orca-ide"
  if grep -q '^orca skills install ' "$t/orca.log"; then
    fail "Linux Orca install must not use bare orca"
  fi
  pass "orca Linux executable resolution"
fi

# A dev checkout resolves orca-dev when no explicit command is set.
t="$tmp_root/orca-dev"
mkdir -p "$t"
: > "$t/orca.log"
(cd "$t" && ORCA_CLI_COMMAND='' ORCA_DEV_REPO_ROOT="$t/dev" PATH="$fake_orca_bin:$PATH" ORCA_TEST_LOG="$t/orca.log" BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" --project --with-orca >/dev/null)
grep -q '^orca-dev skills install ' "$t/orca.log" || fail "ORCA_DEV_REPO_ROOT must use orca-dev"
pass "orca dev executable resolution"

# Missing CLI fails before writing any OpenCode artifacts.
t="$tmp_root/orca-missing"
mkdir -p "$t"
if (cd "$t" && ORCA_CLI_COMMAND=/nonexistent/orca BALA_D_PRATA_REPO="$REPO_DIR" sh "$INSTALL_SH" --project --with-orca >/dev/null 2>&1); then
  fail "expected missing Orca CLI to fail"
fi
assert_not_exists "$t/.opencode"
pass "orca missing CLI fails before writes"

# --with-orca is installation-only.
t="$tmp_root/orca-uninstall"
mkdir -p "$t"
if (cd "$t" && sh "$INSTALL_SH" --project --uninstall --with-orca >/dev/null 2>&1); then
  fail "expected --with-orca with --uninstall to fail"
fi
pass "orca flag rejected outside install"

# --- project scaffolding scripts ---
sh "$REPO_DIR/skills/project-scaffolding/scripts/test-scaffold-scripts.sh" >/dev/null || fail "project scaffolding script tests"
pass "project scaffolding scripts"

# --- python skill ---
sh "$REPO_DIR/skills/python/scripts/check-python-skill.sh" >/dev/null || fail "python skill check"
pass "python skill check"
sh "$REPO_DIR/skills/python/scripts/test-python-scripts.sh" >/dev/null || fail "python skill script tests"
pass "python skill scripts"
grep -Fq '.opencode/skills/python|skills/python' "$SETUP_SH" || fail "python skill not registered in setup"
grep -Fq '`python`' "$REPO_DIR/agents/dev/dev.md" || fail "dev agent does not route python"
grep -Fq '.opencode/skills/security|skills/security' "$SETUP_SH" || fail "security skill not registered in setup"
grep -Fq '.opencode/skills/privacy|skills/privacy' "$SETUP_SH" || fail "privacy skill not registered in setup"
sh "$REPO_DIR/scripts/check-skill-boundaries.sh" >/dev/null || fail "skill boundary check"
pass "skill boundaries"

# --- stdlib-first dependency policy ---
stdlib_policy="$REPO_DIR/instructions/project-discipline/AGENTS.md"
for token in \
  'stdlib first' \
  'higher-priority rule' \
  'insecure or removed in the target' \
  'genuinely needed' \
  'existing code already standardizes on' \
  'one-line reason' \
  'Never break existing rules, tests, or'
do
  grep -Fq -- "$token" "$stdlib_policy" || fail "stdlib-first policy missing: $token"
done
pass "stdlib-first dependency policy"

# --- openrpc scripts ---
sh "$REPO_DIR/skills/openrpc/scripts/test-openrpc-scripts.sh" >/dev/null || fail "openrpc script tests"
pass "openrpc scripts"

# --- bimi scripts ---
sh "$REPO_DIR/skills/bimi/scripts/test-bimi-scripts.sh" >/dev/null || fail "bimi script tests"
pass "bimi scripts"

# --- all skills and the web skill split ---
sh "$REPO_DIR/scripts/check-skills.sh" >/dev/null || fail "skills structure check"
pass "skills structure"
sh "$REPO_DIR/skills/openspec-setup/scripts/test-openspec-setup.sh" >/dev/null || fail "openspec setup tests"
pass "openspec setup tests"
sh "$REPO_DIR/scripts/test-package.sh" >/dev/null || fail "package tests"
pass "package tests"

# --- varlock scripts ---
sh "$REPO_DIR/skills/varlock/scripts/check-varlock-skill.sh" >/dev/null || fail "varlock skill check"
pass "varlock skill check"

# --- cloudflare scripts ---
sh "$REPO_DIR/skills/cloudflare/scripts/check-cloudflare-skill.sh" >/dev/null || fail "cloudflare skill check"
pass "cloudflare skill check"

# --- brand identity scripts ---
sh "$REPO_DIR/skills/brand-identity/scripts/check-brand-identity.sh" >/dev/null || fail "brand identity skill check"
pass "brand identity skill check"
sh "$REPO_DIR/skills/brand-identity/scripts/test-brand-scripts.sh" >/dev/null || fail "brand identity script tests"
pass "brand identity script tests"

# --- project-todo scripts ---
sh "$REPO_DIR/skills/project-todo/scripts/test-project-todo-scripts.sh" >/dev/null || fail "project-todo script tests"
pass "project-todo scripts"

# --- rest scripts ---
sh "$REPO_DIR/skills/rest/scripts/check-rest-skill.sh" >/dev/null || fail "rest skill check"
pass "rest skill check"

# --- graphql scripts ---
sh "$REPO_DIR/skills/graphql/scripts/check-graphql-skill.sh" >/dev/null || fail "graphql skill check"
pass "graphql skill check"

# --- realtime-streams scripts ---
sh "$REPO_DIR/skills/realtime-streams/scripts/check-realtime-streams-skill.sh" >/dev/null || fail "realtime-streams skill check"
pass "realtime-streams skill check"

# --- soap-xml scripts ---
sh "$REPO_DIR/skills/soap-xml/scripts/check-soap-xml-skill.sh" >/dev/null || fail "soap-xml skill check"
pass "soap-xml skill check"

# --- http scripts ---
sh "$REPO_DIR/skills/http/scripts/check-http-skill.sh" >/dev/null || fail "http skill check"
pass "http skill check"

printf '\nAll tests passed.\n'
