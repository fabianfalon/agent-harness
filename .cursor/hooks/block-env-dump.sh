#!/usr/bin/env bash
# Cursor beforeShellExecution hook.
# Guardrail only: blocks env dumps and naive .env reads. Easy to bypass.
#
# Intentionally does NOT block `export VAR=value` (normal shell setup).
# Blocks bare `export` / `printenv` / `env` dumps and reading `.env` files.
set -euo pipefail

input=$(cat)

command=$(echo "$input" | jq -r '.input.command // .command // empty')
if [[ -z "$command" ]]; then
  # Unknown payload shape: fail open (guardrail, not a security boundary).
  exit 0
fi

# Normalize whitespace for matching.
normalized=$(echo "$command" | tr '\n' ' ' | sed 's/[[:space:]]\{1,\}/ /g')

if echo "$normalized" | grep -qiE '(^|[[:space:];|&])printenv([[:space:];|&]|$)'; then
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

if echo "$normalized" | grep -qiE '(^|[[:space:];|&])(cat|head|tail|less|more)[[:space:]]+(\./)?\.env(\.[[:alnum:]_-]+)?([[:space:];|&]|$)'; then
  echo "Blocked: reading .env files via the shell is not allowed by harness safety policy (guardrail only)." >&2
  exit 2
fi

exit 0
