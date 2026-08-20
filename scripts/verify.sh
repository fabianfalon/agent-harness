#!/usr/bin/env bash
# Structural verification for the personal agent harness.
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
require_file ".agents/docs-index.md"
require_file ".agents/skills/rpi-plan-create/SKILL.md"
require_file ".agents/skills/rpi-plan-create/resources/plan-guidelines.md"
require_file ".agents/skills/rpi-plan-implement/SKILL.md"
require_file ".agents/skills/tdd/SKILL.md"
require_file ".agents/skills/run-checks/SKILL.md"
require_file ".agents/skills/git-conventional-commit/SKILL.md"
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

PLAYBOOK_DOCS_DEFAULT="$(cd "$ROOT/.." && pwd)/agentic-engineering-playbook/docs"
PLAYBOOK_DOCS="${PLAYBOOK_DOCS:-$PLAYBOOK_DOCS_DEFAULT}"
EXPECTED_DOCS_LINK="$(python3 -c 'import os,sys; print(os.path.relpath(sys.argv[1], sys.argv[2]))' "$PLAYBOOK_DOCS" "$ROOT/.agents")"
require_symlink ".agents/docs" "$EXPECTED_DOCS_LINK"

echo ""
echo "== playbook docs reachable via .agents/docs =="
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
  "documentation-standard.md"
do
  require_file ".agents/docs/$doc"
done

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

echo ""
echo "== install idempotency =="
if ./scripts/install.sh --dry-run >/dev/null; then
  pass "install.sh --dry-run"
else
  fail "install.sh --dry-run"
fi

if ./scripts/install.sh >/dev/null; then
  pass "install.sh (idempotent)"
else
  fail "install.sh (idempotent)"
fi

echo ""
if [[ "$failures" -gt 0 ]]; then
  echo "verify failed: $failures check(s)" >&2
  exit 1
fi
echo "verify passed"
