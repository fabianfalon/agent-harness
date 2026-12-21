#!/usr/bin/env bash
# Shared Claude Code / Cursor shell guard.
# Guardrail only: blocks env dumps and naive .env reads. Easy to bypass.
#
# Intentionally does NOT block `export VAR=value` (normal shell setup).
# Blocks bare `export` / `printenv` / `env` dumps and reading `.env` files.
set -euo pipefail

input=$(cat)

command=""
if extracted=$(
  printf '%s' "$input" | python3 -c '
import json
import sys

try:
    payload = json.load(sys.stdin)
except Exception:
    sys.exit(0)

if not isinstance(payload, dict):
    sys.exit(0)

command = ""
tool_input = payload.get("tool_input")
if isinstance(tool_input, dict) and isinstance(tool_input.get("command"), str):
    command = tool_input["command"]
if not command:
    nested = payload.get("input")
    if isinstance(nested, dict) and isinstance(nested.get("command"), str):
        command = nested["command"]
if not command and isinstance(payload.get("command"), str):
    command = payload["command"]
sys.stdout.write(command)
' 2>/dev/null
); then
  command="$extracted"
fi
if [[ -z "$command" ]]; then
  # Unknown payload shape or unreadable input: fail open (guardrail, not a security boundary).
  exit 0
fi

# Normalize whitespace for matching.
normalized=$(echo "$command" | tr '\n' ' ' | sed 's/[[:space:]]\{1,\}/ /g')

if echo "$normalized" | grep -qiE '(^|[[:space:];|&])([^[:space:];|&]*/)?printenv([[:space:];|&]|$)'; then
  echo "Blocked: printenv is not allowed by harness safety policy (guardrail only)." >&2
  exit 2
fi

# Bare `env` or `env | ...` (dump), not `env VAR=value cmd` / `environ`.
if echo "$normalized" | grep -qiE '(^|[[:space:];|&])env[[:space:]]*$|(^|[[:space:];|&])env[[:space:]]*\|'; then
  echo "Blocked: env dump is not allowed by harness safety policy (guardrail only)." >&2
  exit 2
fi

# Bare `export` or `export | ...` (dump). Allow `export NAME=value`.
if echo "$normalized" | grep -qiE '(^|[[:space:];|&])export[[:space:]]*$|(^|[[:space:];|&])export[[:space:]]*\|'; then
  echo "Blocked: bare export (env dump) is not allowed by harness safety policy (guardrail only)." >&2
  exit 2
fi

if echo "$normalized" | grep -qiE '(^|[[:space:];|&])(cat|head|tail|less|more|grep)([[:space:]]+[^[:space:];|&]+)*[[:space:]]+([^[:space:];|&]*/)?\.env(\.[[:alnum:]_.-]+)?([[:space:];|&]|$)'; then
  echo "Blocked: reading .env files via the shell is not allowed by harness safety policy (guardrail only)." >&2
  exit 2
fi

if echo "$normalized" | grep -qiE 'os\.environ'; then
  echo "Blocked: dumping os.environ is not allowed by harness safety policy (guardrail only)." >&2
  exit 2
fi

exit 0
