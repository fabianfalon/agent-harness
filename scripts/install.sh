#!/usr/bin/env bash
# Safe multi-provider symlink installer for the personal agent harness.
#
# Usage:
#   ./scripts/install.sh           # create/refresh expected symlinks
#   ./scripts/install.sh --dry-run # print actions without changing the filesystem
#   ./scripts/install.sh --force   # replace an existing symlink that points elsewhere
#                                  # (never deletes a real file/directory)
#
# Playbook docs (machine-local):
#   PLAYBOOK_DOCS=/path/to/playbook/docs ./scripts/install.sh
# Default: sibling repo ../agentic-engineering-playbook/docs
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

DRY_RUN=false
FORCE=false
PLAYBOOK_DOCS_DEFAULT="$(cd "$ROOT/.." && pwd)/agentic-engineering-playbook/docs"
PLAYBOOK_DOCS="${PLAYBOOK_DOCS:-$PLAYBOOK_DOCS_DEFAULT}"

usage() {
  cat <<EOF
Personal agent harness — symlink installer

USAGE
  ./scripts/install.sh [--dry-run] [--force] [--help]

OPTIONS
  --dry-run   Show what would be linked without writing.
  --force     Replace an existing symlink that points to a different target.
              Real files/directories are never removed; the installer aborts.
  --help      Show this message.

ENV
  PLAYBOOK_DOCS   Absolute path to playbook docs directory.
                  Default: $PLAYBOOK_DOCS_DEFAULT
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run) DRY_RUN=true; shift ;;
    --force) FORCE=true; shift ;;
    --help|-h) usage; exit 0 ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

# Resolve path relative to ROOT to an absolute path (no requirement that it exists).
abs_path() {
  local path="$1"
  if [[ "$path" = /* ]]; then
    printf '%s\n' "$path"
  else
    printf '%s\n' "$ROOT/$path"
  fi
}

# Create or refresh a symlink. Uses a relative target when possible (portable in git).
safe_symlink() {
  local target_rel_or_abs="$1"
  local link_rel="$2"
  local target
  local link
  local expected
  local current

  target="$(abs_path "$target_rel_or_abs")"
  link="$(abs_path "$link_rel")"

  if [[ ! -e "$target" && ! -L "$target" ]]; then
    echo "error: target does not exist: $target" >&2
    exit 1
  fi

  mkdir -p "$(dirname "$link")"

  expected="$(python3 -c 'import os,sys; print(os.path.relpath(sys.argv[1], sys.argv[2]))' "$target" "$(dirname "$link")")"

  if [[ -L "$link" ]]; then
    current="$(readlink "$link")"
    if [[ "$current" == "$expected" ]]; then
      echo "ok      $link_rel -> $expected"
      return 0
    fi
    if [[ "$FORCE" != true ]]; then
      echo "error: $link_rel is a symlink to '$current' (expected '$expected'). Re-run with --force to replace the symlink." >&2
      exit 1
    fi
    if [[ "$DRY_RUN" == true ]]; then
      echo "dry-run  replace symlink $link_rel -> $expected"
      return 0
    fi
    ln -sfn "$expected" "$link"
    echo "replaced $link_rel -> $expected"
    return 0
  fi

  if [[ -e "$link" ]]; then
    echo "error: $link_rel exists and is not a symlink. Refusing to delete real content. Move it aside and re-run." >&2
    exit 1
  fi

  if [[ "$DRY_RUN" == true ]]; then
    echo "dry-run  link $link_rel -> $expected"
    return 0
  fi

  ln -s "$expected" "$link"
  echo "linked  $link_rel -> $expected"
}

safe_symlink "AGENTS.md" "CLAUDE.md"
safe_symlink ".agents/skills" ".opencode/skills"
safe_symlink ".agents/skills" ".claude/skills"
safe_symlink ".agents/skills" ".cursor/skills"
safe_symlink "$PLAYBOOK_DOCS" ".agents/docs"

# Safety hook assets are committed in-repo (not symlinked). Ensure they exist and are executable.
require_hook_asset() {
  local path="$1"
  if [[ ! -e "$ROOT/$path" ]]; then
    echo "error: missing safety asset: $path" >&2
    exit 1
  fi
  echo "ok      asset $path"
}

require_hook_asset ".cursor/hooks.json"
require_hook_asset ".cursor/hooks/block-env-dump.sh"
require_hook_asset ".claude/settings.json"
require_hook_asset ".opencode/plugins/block-env-dump.ts"

if [[ "$DRY_RUN" != true ]]; then
  chmod +x "$ROOT/.cursor/hooks/block-env-dump.sh"
fi

echo ""
if [[ "$DRY_RUN" == true ]]; then
  echo "Dry run complete. No filesystem changes were made."
else
  echo "Personal agent harness symlinks installed."
fi
