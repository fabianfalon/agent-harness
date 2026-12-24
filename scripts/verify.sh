#!/usr/bin/env bash
# Structural verification for the agent harness.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

failures=0

pass() { echo "ok    $*"; }
fail() { echo "FAIL  $*" >&2; failures=$((failures + 1)); }

require_file() {
  local path="$1"
  if [[ -f "$path" || -L "$path" ]]; then
    pass "file $path"
  else
    fail "missing file $path"
  fi
}

require_dir() {
  local path="$1"
  if [[ -d "$path" ]]; then
    pass "dir  $path"
  else
    fail "missing dir $path"
  fi
}

require_symlink() {
  local link="$1"
  local expected_rel="$2"
  if [[ ! -L "$link" ]]; then
    fail "expected symlink: $link"
    return
  fi
  local actual
  actual="$(readlink "$link")"
  if [[ "$actual" != "$expected_rel" ]]; then
    fail "symlink $link -> '$actual' (expected '$expected_rel')"
    return
  fi
  if [[ ! -e "$link" ]]; then
    fail "symlink $link is broken"
    return
  fi
  pass "symlink $link -> $expected_rel"
}

echo "== bash syntax =="
for script in scripts/install.sh scripts/verify.sh; do
  if bash -n "$script"; then
    pass "bash -n $script"
  else
    fail "bash -n $script"
  fi
done

echo ""
echo "== required paths =="
require_file "AGENTS.md"
require_file "README.md"
require_file "Makefile"
require_file "scripts/install.sh"
require_file "scripts/verify.sh"
require_dir ".agents/skills"
require_dir ".agents/plans"
require_dir "docs"
require_file "docs/README.md"
require_file ".agents/skills/create-plan/SKILL.md"
require_file ".agents/skills/create-plan/resources/plan-guidelines.md"
require_file ".agents/skills/implement-plan-phase/SKILL.md"
require_file ".agents/skills/commit/SKILL.md"
require_file ".agents/skills/create-pull-request/SKILL.md"
require_file ".agents/skills/create-pull-request/references/pull-request-template.md"
require_file ".agents/skills/create-doc/SKILL.md"
require_file ".agents/skills/grill-me/SKILL.md"
require_file ".agents/skills/tdd/SKILL.md"
require_file ".agents/skills/add-tests/SKILL.md"
require_file ".agents/skills/run-checks/SKILL.md"
require_file ".agents/skills/review-pr/SKILL.md"
require_file ".agents/skills/log-session/SKILL.md"
require_file ".agents/skills/debugging/SKILL.md"
require_file ".agents/skills/security-audit/SKILL.md"
require_file ".agents/skills/make-migration/SKILL.md"
require_file ".agents/skills/new-endpoint/SKILL.md"
require_file ".agents/skills/new-django-app/SKILL.md"
require_file ".agents/skills/new-django-project/SKILL.md"
require_file ".agents/skills/new-django-project/references/infra.md"
require_file ".agents/skills/new-django-project/references/backend.md"
require_file ".agents/skills/new-django-project/references/frontend.md"
require_file ".agents/plans/_template/plan.md"
require_file ".opencode/agents/planner.md"
require_file ".opencode/agents/implementer.md"
require_file ".opencode/agents/reviewer.md"
require_file ".opencode/agents/debugger.md"
require_file ".opencode/plugins/block-env-dump.ts"
require_file ".cursor/hooks.json"
require_file ".cursor/hooks/block-env-dump.sh"
require_file ".claude/settings.json"

echo ""
echo "== expected symlinks =="
require_symlink "CLAUDE.md" "AGENTS.md"
require_symlink ".opencode/skills" "../.agents/skills"
require_symlink ".claude/skills" "../.agents/skills"
require_symlink ".cursor/skills" "../.agents/skills"

if [[ -e ".agents/docs" || -L ".agents/docs" ]]; then
  fail ".agents/docs should not exist; docs live in docs/"
else
  pass "no playbook docs symlink"
fi

if [[ -e ".agents/docs-index.md" || -L ".agents/docs-index.md" ]]; then
  fail ".agents/docs-index.md should not exist; docs live in docs/README.md"
else
  pass "compatibility docs-index is absent"
fi

home_prefix="/$(printf 'Users')/"
if git grep -n -F "$home_prefix" -- . >/dev/null; then
  fail "tracked files contain a machine-local absolute home path"
  git grep -n -F "$home_prefix" -- . >&2 || true
else
  pass "tracked files have no machine-local absolute home paths"
fi

echo ""
echo "== vendored docs =="
for doc in \
  "backend/django-app-structure.md" \
  "backend/fastapi-ddd-structure.md" \
  "backend/api-design.md" \
  "testing/tdd-process.md" \
  "testing/pytest-conventions.md" \
  "database/naming-conventions.md" \
  "database/migration-conventions.md" \
  "security/owasp-top10.md" \
  "frontend/vue-best-practices.md" \
  "frontend/vue-router-guards.md" \
  "documentation-standard.md" \
  "workflow/conventional-commits.md" \
  "workflow/spec-driven-development.md"
do
  require_file "docs/$doc"
done

if grep -q 'docs/backend/django-app-structure.md' AGENTS.md; then
  pass "AGENTS.md routes to docs/"
else
  fail "AGENTS.md does not route to docs/"
fi

if grep -q '\.agents/docs/' AGENTS.md; then
  fail "AGENTS.md still routes to .agents/docs/"
else
  pass "AGENTS.md does not route to .agents/docs/"
fi

echo ""
echo "== unified skills =="
for retired in \
  rpi-plan-create \
  rpi-plan-implement \
  git-conventional-commit \
  convention-capture \
  django \
  fastapi \
  python-quality \
  code-review
do
  if [[ -e ".agents/skills/$retired" ]]; then
    fail "retired skill still present: $retired"
  else
    pass "retired skill removed: $retired"
  fi
done

if grep -q 'Given/When/Then' .agents/skills/create-plan/resources/plan-guidelines.md; then
  pass "create-plan guidelines include Spec Given/When/Then"
else
  fail "create-plan guidelines missing Spec Given/When/Then"
fi

if grep -R -n -E '\.agents/docs/|factory\.conf|docs/conventions/' .agents/skills >/dev/null; then
  fail "a skill still points at .agents/docs, factory.conf, or docs/conventions"
else
  pass "skills read docs/ with no playbook or factory paths"
fi

django_skill=".agents/skills/new-django-project/SKILL.md"
django_skill_lines="$(wc -l < "$django_skill" | tr -d ' ')"
if [[ "$django_skill_lines" -lt 100 ]]; then
  pass "new-django-project SKILL.md is under 100 lines"
else
  fail "new-django-project SKILL.md is $django_skill_lines lines; keep it under 100"
fi

if grep -q 'references/' "$django_skill"; then
  pass "new-django-project SKILL.md points at references/"
else
  fail "new-django-project SKILL.md does not point at references/"
fi

django_py_files="$(find .agents/skills/new-django-project -type f -name '*.py' | wc -l | tr -d ' ')"
if [[ "$django_py_files" -eq 0 ]]; then
  pass "new-django-project skill contains no .py files"
else
  fail "new-django-project skill contains $django_py_files .py file(s)"
fi

if grep -q 'create-plan' AGENTS.md && grep -q 'implement-plan-phase' AGENTS.md; then
  pass "AGENTS.md names the SDD skills"
else
  fail "AGENTS.md does not name create-plan and implement-plan-phase"
fi

echo ""
echo "== README, plan template, OpenCode =="
if grep -q 'create-plan' README.md && grep -q 'implement-plan-phase' README.md \
  && grep -q 'Claude Code' README.md && grep -q 'Cursor' README.md && grep -q 'Codex' README.md; then
  pass "README names the workflow and the three agents"
else
  fail "README does not name create-plan, implement-plan-phase, Claude Code, Cursor, and Codex"
fi

if grep -E -q 'PLAYBOOK_DOCS|rpi-plan-create|rpi-plan-implement|git-conventional-commit' README.md; then
  fail "README still describes the old playbook symlink or retired skill names"
else
  pass "README does not describe the old playbook symlink or retired skill names"
fi

if grep -q 'Given' .agents/plans/_template/plan.md && grep -q '## Spec' .agents/plans/_template/plan.md; then
  pass "plan template includes Spec and Given/When/Then"
else
  fail "plan template missing Spec or Given/When/Then"
fi

if grep -q 'created_by:' .agents/plans/_template/plan.md; then
  fail "plan template still records tool or model metadata"
else
  pass "plan template has no tool or model metadata"
fi

if grep -q 'create-plan' .opencode/agents/planner.md && grep -q 'implement-plan-phase' .opencode/agents/implementer.md; then
  pass "OpenCode planner and implementer name the SDD skills"
else
  fail "OpenCode planner or implementer does not name the SDD skills"
fi

echo ""
echo "== safety hooks =="
chmod +x ".cursor/hooks/block-env-dump.sh" 2>/dev/null || true
if [[ -x ".cursor/hooks/block-env-dump.sh" ]]; then
  pass "executable .cursor/hooks/block-env-dump.sh"
else
  fail "not executable .cursor/hooks/block-env-dump.sh"
fi
if bash -n ".cursor/hooks/block-env-dump.sh"; then
  pass "bash -n .cursor/hooks/block-env-dump.sh"
else
  fail "bash -n .cursor/hooks/block-env-dump.sh"
fi
if [[ -f ".opencode/plugins/block-env-dump.ts" ]]; then
  pass "block-env-dump.ts present"
else
  fail "block-env-dump.ts missing"
fi
# Smoke: hook blocks dump-style input, allows normal commands
if echo '{"input":{"command":"export"}}' | bash .cursor/hooks/block-env-dump.sh >/dev/null 2>&1; then
  fail "block-env-dump.sh should reject bare export"
else
  pass "block-env-dump.sh rejects bare export"
fi
if echo '{"input":{"command":"export FOO=bar"}}' | bash .cursor/hooks/block-env-dump.sh >/dev/null 2>&1; then
  pass "block-env-dump.sh allows export FOO=bar"
else
  fail "block-env-dump.sh should allow export FOO=bar"
fi
if echo '{"input":{"command":"ls"}}' | bash .cursor/hooks/block-env-dump.sh >/dev/null 2>&1; then
  pass "block-env-dump.sh allows ls"
else
  fail "block-env-dump.sh should allow ls"
fi
hook_status=0
echo '{"tool_name":"Bash","tool_input":{"command":"printenv"}}' | bash .cursor/hooks/block-env-dump.sh >/dev/null 2>&1 || hook_status=$?
if [[ "$hook_status" -eq 2 ]]; then
  pass "block-env-dump.sh rejects Claude printenv"
else
  fail "block-env-dump.sh should exit 2 for Claude printenv (got $hook_status)"
fi
hook_status=0
echo '{"tool_name":"Bash","tool_input":{"command":"cat .env"}}' | bash .cursor/hooks/block-env-dump.sh >/dev/null 2>&1 || hook_status=$?
if [[ "$hook_status" -eq 2 ]]; then
  pass "block-env-dump.sh rejects Claude cat .env"
else
  fail "block-env-dump.sh should exit 2 for Claude cat .env (got $hook_status)"
fi
hook_status=0
echo '{"command":"printenv"}' | bash .cursor/hooks/block-env-dump.sh >/dev/null 2>&1 || hook_status=$?
if [[ "$hook_status" -eq 2 ]]; then
  pass "block-env-dump.sh rejects Cursor printenv"
else
  fail "block-env-dump.sh should exit 2 for Cursor printenv (got $hook_status)"
fi
if echo '{"command":"ls"}' | bash .cursor/hooks/block-env-dump.sh >/dev/null 2>&1; then
  pass "block-env-dump.sh allows Cursor ls"
else
  fail "block-env-dump.sh should allow Cursor ls"
fi
if echo '{"command":"export FOO=bar"}' | bash .cursor/hooks/block-env-dump.sh >/dev/null 2>&1; then
  pass "block-env-dump.sh allows Cursor export FOO=bar"
else
  fail "block-env-dump.sh should allow Cursor export FOO=bar"
fi
if echo '{"tool_name":"Bash","tool_input":{"command":"ls"}}' | bash .cursor/hooks/block-env-dump.sh >/dev/null 2>&1; then
  pass "block-env-dump.sh allows Claude ls"
else
  fail "block-env-dump.sh should allow Claude ls"
fi
if grep -q 'CLAUDE_PROJECT_DIR/.cursor/hooks/block-env-dump.sh' .claude/settings.json; then
  pass "Claude hook uses CLAUDE_PROJECT_DIR"
else
  fail "Claude hook should call the guard script through CLAUDE_PROJECT_DIR"
fi
hook_status=0
echo '{"command":"cat backend/.env"}' | bash .cursor/hooks/block-env-dump.sh >/dev/null 2>&1 || hook_status=$?
if [[ "$hook_status" -eq 2 ]]; then
  pass "block-env-dump.sh rejects cat backend/.env"
else
  fail "block-env-dump.sh should exit 2 for cat backend/.env (got $hook_status)"
fi
hook_status=0
echo '{"command":"grep . .env"}' | bash .cursor/hooks/block-env-dump.sh >/dev/null 2>&1 || hook_status=$?
if [[ "$hook_status" -eq 2 ]]; then
  pass "block-env-dump.sh rejects grep . .env"
else
  fail "block-env-dump.sh should exit 2 for grep . .env (got $hook_status)"
fi
hook_status=0
echo '{"command":"/usr/bin/printenv"}' | bash .cursor/hooks/block-env-dump.sh >/dev/null 2>&1 || hook_status=$?
if [[ "$hook_status" -eq 2 ]]; then
  pass "block-env-dump.sh rejects /usr/bin/printenv"
else
  fail "block-env-dump.sh should exit 2 for /usr/bin/printenv (got $hook_status)"
fi
hook_status=0
echo '{"command":"python3 -c \"print(os.environ)\""}' | bash .cursor/hooks/block-env-dump.sh >/dev/null 2>&1 || hook_status=$?
if [[ "$hook_status" -eq 2 ]]; then
  pass "block-env-dump.sh rejects python os.environ dump"
else
  fail "block-env-dump.sh should exit 2 for python os.environ dump (got $hook_status)"
fi
if grep -Fq 'Read(./.env)' .claude/settings.json \
  && grep -Fq 'Read(./.env.*)' .claude/settings.json \
  && grep -Fq 'Read(**/.env)' .claude/settings.json \
  && grep -Fq 'Read(**/.env.*)' .claude/settings.json; then
  pass "Claude settings deny Read of .env files"
else
  fail "Claude settings should deny Read of .env files"
fi

echo ""
echo "== install idempotency =="
INSTALL_HOME="$(mktemp -d "${TMPDIR:-/tmp}/harness-home.XXXXXX")"
cleanup_install_home() {
  rm -rf "$INSTALL_HOME"
}
trap cleanup_install_home EXIT

if HOME="$INSTALL_HOME" ./scripts/install.sh --dry-run >/dev/null; then
  pass "install.sh --dry-run"
else
  fail "install.sh --dry-run"
fi

if HOME="$INSTALL_HOME" ./scripts/install.sh >/dev/null; then
  pass "install.sh (idempotent)"
else
  fail "install.sh (idempotent)"
fi

if HOME="$INSTALL_HOME" ./scripts/install.sh >/dev/null; then
  pass "install.sh (second run)"
else
  fail "install.sh (second run)"
fi

for skill_root in ".agents/skills" ".claude/skills" ".cursor/skills"; do
  skill_link="$INSTALL_HOME/$skill_root/create-plan"
  if [[ -L "$skill_link" && -e "$skill_link/SKILL.md" ]]; then
    pass "user skill link $skill_root/create-plan"
  else
    fail "missing user skill link $skill_root/create-plan"
  fi
done

echo ""
echo "== --project smoke =="
PROJECT_TMP="$(mktemp -d "${TMPDIR:-/tmp}/harness-project.XXXXXX")"
cleanup_project_tmp() {
  rm -rf "$PROJECT_TMP"
}

if ./scripts/install.sh --project "$PROJECT_TMP" --dry-run >/dev/null; then
  if [[ ! -e "$PROJECT_TMP/AGENTS.md" ]]; then
    pass "install.sh --project --dry-run (no writes)"
  else
    fail "install.sh --project --dry-run wrote files"
  fi
else
  fail "install.sh --project --dry-run"
fi

if ./scripts/install.sh --project "$PROJECT_TMP" >/dev/null; then
  pass "install.sh --project (first run)"
else
  fail "install.sh --project (first run)"
fi

for path in \
  "AGENTS.md" \
  "CLAUDE.md" \
  ".agents/plans/.gitkeep" \
  ".agents/plans/_template/plan.md" \
  ".cursor/hooks.json" \
  ".cursor/hooks/block-env-dump.sh" \
  ".claude/settings.json" \
  ".opencode/plugins/block-env-dump.ts" \
  "docs/README.md" \
  "docs/backend/api-design.md"
do
  if [[ -e "$PROJECT_TMP/$path" || -L "$PROJECT_TMP/$path" ]]; then
    pass "project has $path"
  else
    fail "project missing $path"
  fi
done

if [[ -e "$PROJECT_TMP/.agents/docs-index.md" || -L "$PROJECT_TMP/.agents/docs-index.md" ]]; then
  fail "default --project should not copy .agents/docs-index.md"
else
  pass "default --project does not copy .agents/docs-index.md"
fi

unconditional_stack_commands=0
while IFS= read -r line; do
  if [[ "$line" == *"make contracts"* || "$line" == *"make check-migrations"* ]]; then
    if [[ "$line" != *"only when that target exists"* ]]; then
      fail "scaffolded AGENTS.md requires a stack Make target unconditionally: $line"
      unconditional_stack_commands=$((unconditional_stack_commands + 1))
    fi
  fi
done <"$PROJECT_TMP/AGENTS.md"
if [[ "$unconditional_stack_commands" -eq 0 ]]; then
  pass "scaffolded AGENTS.md has no unconditional make contracts or make check-migrations"
fi

for path in \
  ".agents/skills" \
  ".cursor/skills" \
  ".claude/skills" \
  ".opencode/skills"
do
  if [[ -e "$PROJECT_TMP/$path" || -L "$PROJECT_TMP/$path" ]]; then
    fail "default --project should not create $path"
  else
    pass "default --project leaves $path to the global install"
  fi
done

absolute_links=0
while IFS= read -r link; do
  target="$(readlink "$link")"
  if [[ "$target" = /* ]]; then
    fail "absolute symlink in default --project tree: $link -> $target"
    absolute_links=$((absolute_links + 1))
  fi
done < <(find "$PROJECT_TMP" -type l)
if [[ "$absolute_links" -eq 0 ]]; then
  pass "default --project tree has no absolute symlinks"
fi

if [[ -x "$PROJECT_TMP/.cursor/hooks/block-env-dump.sh" ]]; then
  pass "project hook executable"
else
  fail "project hook not executable"
fi

printf 'KEEPME\n' >"$PROJECT_TMP/AGENTS.md"
project_reinstall_out="$(./scripts/install.sh --project "$PROJECT_TMP" 2>&1)" || true
if grep -q 'skip.*AGENTS.md' <<<"$project_reinstall_out"; then
  if [[ "$(cat "$PROJECT_TMP/AGENTS.md")" == "KEEPME" ]]; then
    pass "existing AGENTS.md skipped/unchanged"
  else
    fail "AGENTS.md was overwritten"
  fi
else
  fail "expected skip message for existing AGENTS.md"
fi

if ./scripts/install.sh --project "$PROJECT_TMP" >/dev/null; then
  pass "install.sh --project (idempotent)"
else
  fail "install.sh --project (idempotent)"
fi

cleanup_project_tmp

echo ""
echo "== --project --vendor-skills smoke =="
VENDOR_TMP="$(mktemp -d "${TMPDIR:-/tmp}/harness-vendor.XXXXXX")"
cleanup_vendor_tmp() {
  rm -rf "$VENDOR_TMP"
}

if ./scripts/install.sh --project "$VENDOR_TMP" --vendor-skills >/dev/null; then
  pass "install.sh --project --vendor-skills"
else
  fail "install.sh --project --vendor-skills"
fi

if [[ -f "$VENDOR_TMP/.agents/skills/create-plan/SKILL.md" && ! -L "$VENDOR_TMP/.agents/skills" ]]; then
  pass "--vendor-skills copies create-plan"
  printf 'KEEPME\n' >"$VENDOR_TMP/.agents/skills/create-plan/SKILL.md"
  if ./scripts/install.sh --project "$VENDOR_TMP" --vendor-skills >/dev/null; then
    if [[ "$(cat "$VENDOR_TMP/.agents/skills/create-plan/SKILL.md")" == "KEEPME" ]]; then
      pass "--vendor-skills does not overwrite an existing file"
    else
      fail "--vendor-skills overwrote an existing skill file"
    fi
  else
    fail "install.sh --project --vendor-skills (second run)"
  fi
else
  fail "--vendor-skills should copy create-plan into the project"
fi

for ref_file in infra.md backend.md frontend.md; do
  if [[ -f "$VENDOR_TMP/.agents/skills/new-django-project/references/$ref_file" ]]; then
    pass "--vendor-skills copies new-django-project references/$ref_file"
  else
    fail "--vendor-skills should copy new-django-project references/$ref_file"
  fi
done

cleanup_vendor_tmp
trap - EXIT
cleanup_install_home

echo ""
if [[ "$failures" -gt 0 ]]; then
  echo "verify failed: $failures check(s)" >&2
  exit 1
fi
echo "verify passed"
