#!/bin/sh
# Offline behavioural tests for the project-todo scripts.
set -eu

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
tmp_root=$(mktemp -d "${TMPDIR:-/tmp}/project-todo-test.XXXXXX")
trap 'rm -rf -- "$tmp_root"' EXIT INT TERM

export TODO_DATE=2026-12-12

pass() { printf 'ok - %s\n' "$1"; }
fail() { printf 'not ok - %s\n' "$1" >&2; exit 1; }

make_valid_tree() {
  d=$1
  mkdir -p "$d/next"
  printf '# T-001 Task\n\nCreated: 2026-12-01\nUpdated: 2026-12-01\n' > "$d/next/P2_task.md"
}

must_fail() {
  name=$1
  d=$2
  if sh "$script_dir/validate-todo.sh" "$d" >/dev/null 2>&1; then
    fail "invalid tree accepted: $name"
  fi
}

# --- slugify ---
[ "$(sh "$script_dir/slugify.sh" 'Add /todo Command!')" = 'add-todo-command' ] || fail 'slugify'
[ "$(sh "$script_dir/slugify.sh" '!!!')" = 'task' ] || fail 'slugify empty fallback'
pass 'slugify'

# --- next-id and valid tree ---
ids="$tmp_root/ids"
[ "$(sh "$script_dir/next-id.sh" "$ids")" = 'T-001' ] || fail 'next-id empty'
mkdir -p "$ids/next"
printf '# T-001 First\n\nCreated: 2026-12-01\nUpdated: 2026-12-01\n' > "$ids/next/P2_first.md"
printf '# T-005 Fifth\n\nCreated: 2026-12-01\nUpdated: 2026-12-01\n' > "$ids/next/P2_fifth.md"
[ "$(sh "$script_dir/next-id.sh" "$ids")" = 'T-006' ] || fail 'next-id max'
sh "$script_dir/validate-todo.sh" "$ids" >/dev/null || fail 'validate valid tree'
pass 'next-id and valid tree'

# --- invalid trees ---
d="$tmp_root/inv-status"
make_valid_tree "$d"
mkdir -p "$d/wip"
mv -- "$d/next/P2_task.md" "$d/wip/P2_task.md"
must_fail 'unknown status directory' "$d"

d="$tmp_root/inv-priority"
make_valid_tree "$d"
mv -- "$d/next/P2_task.md" "$d/next/P4_task.md"
must_fail 'invalid priority' "$d"

d="$tmp_root/inv-topic"
make_valid_tree "$d"
mv -- "$d/next/P2_task.md" "$d/next/P2_Bad_Topic.md"
must_fail 'invalid topic slug' "$d"

d="$tmp_root/inv-created"
make_valid_tree "$d"
printf '# T-001 Task\n\nUpdated: 2026-12-01\n' > "$d/next/P2_task.md"
must_fail 'missing Created' "$d"

d="$tmp_root/inv-date"
make_valid_tree "$d"
printf '# T-001 Task\n\nCreated: 2026-13-01\nUpdated: 2026-12-01\n' > "$d/next/P2_task.md"
must_fail 'invalid date' "$d"

d="$tmp_root/inv-blocked"
mkdir -p "$d/blocked"
printf '# T-001 Task\n\nCreated: 2026-12-01\nUpdated: 2026-12-01\n' > "$d/blocked/P2_task.md"
must_fail 'blocked without reason' "$d"

d="$tmp_root/inv-done"
mkdir -p "$d/done"
printf '# T-001 Task\n\nCreated: 2026-12-01\nUpdated: 2026-12-01\n' > "$d/done/P2_task.md"
must_fail 'done without Completed' "$d"

d="$tmp_root/inv-duplicate"
make_valid_tree "$d"
mkdir -p "$d/backlog"
printf '# T-001 Duplicate\n\nCreated: 2026-12-01\nUpdated: 2026-12-01\n' > "$d/backlog/P3_duplicate.md"
must_fail 'duplicate ID' "$d"
pass 'invalid tree rejection'

# --- add-task ---
addroot="$tmp_root/add"
sh "$script_dir/add-task.sh" "$addroot" next P2 "Add smoke test" --context '#88' > "$tmp_root/add1.out" || fail 'add-task'
grep -q 'T-001' "$tmp_root/add1.out" || fail 'add-task ID'
[ -f "$addroot/next/P2_add-smoke-test.md" ] || fail 'add-task path'
grep -q '^Context: #88$' "$addroot/next/P2_add-smoke-test.md" || fail 'add-task context'

if sh "$script_dir/add-task.sh" "$addroot" blocked P1 "Blocked task" >/dev/null 2>&1; then
  fail 'blocked add without reason accepted'
fi
sh "$script_dir/add-task.sh" "$addroot" blocked P1 "Blocked task" --blocked-by 'DNS' >/dev/null || fail 'blocked add'
grep -q '^Blocked by: DNS$' "$addroot/blocked/P1_blocked-task.md" || fail 'blocked add metadata'

sh "$script_dir/add-task.sh" "$addroot" next P2 "Add smoke test" > "$tmp_root/add2.out" || fail 'add-task collision'
grep -q 'P2_add-smoke-test-2.md' "$tmp_root/add2.out" || fail 'add-task collision path'

sh "$script_dir/add-task.sh" "$addroot" done P2 "Done task" >/dev/null || fail 'done add'
grep -q '^Completed: 2026-12-12$' "$addroot/done/P2_done-task.md" || fail 'done add date'
pass 'add-task'

# --- move-task ---
sh "$script_dir/move-task.sh" "$addroot" T-001 in-progress P1 > "$tmp_root/move1.out" || fail 'move-task'
grep -q 'P1_add-smoke-test.md' "$tmp_root/move1.out" || fail 'move-task path'
[ -f "$addroot/in-progress/P1_add-smoke-test.md" ] || fail 'move-task file'
grep -q '^Updated: 2026-12-12$' "$addroot/in-progress/P1_add-smoke-test.md" || fail 'move-task Updated'

if sh "$script_dir/move-task.sh" "$addroot" T-001 blocked >/dev/null 2>&1; then
  fail 'move to blocked without reason accepted'
fi
sh "$script_dir/move-task.sh" "$addroot" T-001 blocked P1 --blocked-by 'DNS update' >/dev/null || fail 'move to blocked'
grep -q '^Blocked by: DNS update$' "$addroot/blocked/P1_add-smoke-test.md" || fail 'move to blocked metadata'

sh "$script_dir/move-task.sh" "$addroot" T-001 done P2 --outcome cancelled >/dev/null || fail 'move to done'
grep -q '^Outcome: cancelled$' "$addroot/done/P2_add-smoke-test.md" || fail 'move to done outcome'
grep -q '^Completed: 2026-12-12$' "$addroot/done/P2_add-smoke-test.md" || fail 'move to done date'
if grep -q '^Blocked by:' "$addroot/done/P2_add-smoke-test.md"; then fail 'stale Blocked by'; fi

sh "$script_dir/move-task.sh" "$addroot" T-001 next P2 >/dev/null || fail 'move out of done'
if grep -q '^Completed:' "$addroot/next/P2_add-smoke-test.md"; then fail 'stale Completed'; fi
pass 'move-task'

# --- migration ---
legacy="$tmp_root/TODO.md"
cat > "$legacy" <<'EOF'
# Project TODO

Last updated: 2026-12-01

## In progress
- [ ] **T-002** **P1** First task — context #1

## Next
- [ ] **T-003** **P2** Second task

## Blocked
- [ ] **T-004** **P1** Third task — waiting on DNS

## Backlog
- [ ] **T-005** **P3** Fourth task

## Done
- [x] **T-006** **P2** Fifth task — shipped (2026-11-20)
- [x] **T-007** **P3** Sixth task — cancelled: obsolete (2026-11-21)
EOF

mroot="$tmp_root/migrated"
sh "$script_dir/migrate-todo.sh" "$legacy" "$mroot" > "$tmp_root/migrate.out" || fail 'migrate'
[ -f "$mroot/in-progress/P1_first-task.md" ] || fail 'migrate in-progress path'
grep -q '^# T-002 First task$' "$mroot/in-progress/P1_first-task.md" || fail 'migrate ID/title'
[ -f "$mroot/blocked/P1_third-task.md" ] || fail 'migrate blocked path'
grep -q '^Blocked by: waiting on DNS$' "$mroot/blocked/P1_third-task.md" || fail 'migrate blocker'
[ -f "$mroot/done/P2_fifth-task.md" ] || fail 'migrate done path'
grep -q '^Completed: 2026-11-20$' "$mroot/done/P2_fifth-task.md" || fail 'migrate completed date'
grep -q '^Outcome: cancelled$' "$mroot/done/P3_sixth-task.md" || fail 'migrate cancelled outcome'
[ ! -f "$legacy" ] || fail 'legacy file not archived'
find "$tmp_root" -path '*todo-archive*' -type f | grep -q . || fail 'archive missing'
sh "$script_dir/validate-todo.sh" "$mroot" >/dev/null || fail 'migrated tree invalid'
pass 'migration'
