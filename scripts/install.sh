#!/usr/bin/env bash
# Safe multi-provider symlink installer for the personal agent harness.
#
# Usage:
#   ./scripts/install.sh                         # wire this harness repo
#   ./scripts/install.sh --project /path/to/app  # scaffold a target project
#   ./scripts/install.sh --dry-run
#   ./scripts/install.sh --force                 # retarget wrong symlinks only
#
# Playbook docs (machine-local; harness mode + later project phases):
#   PLAYBOOK_DOCS=/path/to/playbook/docs ./scripts/install.sh
# Default: sibling repo ../agentic-engineering-playbook/docs
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

DRY_RUN=false
FORCE=false
MODE="harness"
PROJECT_PATH=""
PLAYBOOK_DOCS_DEFAULT="$(cd "$ROOT/.." && pwd)/agentic-engineering-playbook/docs"
PLAYBOOK_DOCS="${PLAYBOOK_DOCS:-$PLAYBOOK_DOCS_DEFAULT}"

usage() {
  cat <<EOF
Personal agent harness — symlink installer

USAGE
  ./scripts/install.sh [--dry-run] [--force] [--help]
  ./scripts/install.sh --project <path> [--dry-run] [--force]

OPTIONS
  --project <path>  Scaffold <path> (must be an existing directory) with
                    AGENTS.md, CLAUDE.md, skill/provider symlinks, plans
                    template, safety hooks, docs-index, and optional playbook
                    docs link. Existing AGENTS.md is skipped (not overwritten).
  --dry-run         Show what would be done without writing.
  --force           Replace an existing symlink that points to a different target.
                    Real files/directories are never removed.
  --help            Show this message.

ENV
  PLAYBOOK_DOCS   Absolute path to playbook docs directory.
                  Default: $PLAYBOOK_DOCS_DEFAULT
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run) DRY_RUN=true; shift ;;
    --force) FORCE=true; shift ;;
    --project)
      MODE="project"
      if [[ -z "${2:-}" ]]; then
        echo "error: --project requires a directory path" >&2
        usage >&2
        exit 1
      fi
      PROJECT_PATH="$2"
      shift 2
      ;;
    --help|-h) usage; exit 0 ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

# --- path helpers -----------------------------------------------------

abs_under() {
  local base="$1"
  local path="$2"
  if [[ "$path" = /* ]]; then
    printf '%s\n' "$path"
  else
    printf '%s\n' "$base/$path"
  fi
}

rel_display() {
  local path="$1"
  if [[ "$path" == "$ROOT"/* || "$path" == "$ROOT" ]]; then
    python3 -c 'import os,sys; print(os.path.relpath(sys.argv[1], sys.argv[2]))' "$path" "$ROOT"
  else
    printf '%s\n' "$path"
  fi
}

# Create or refresh a symlink at link_abs pointing at target_abs.
# Optional 3rd arg "absolute" forces an absolute symlink target (reliable across /tmp → home).
# Never deletes a real file/directory.
safe_symlink_abs() {
  local target="$1"
  local link="$2"
  local style="${3:-relative}"
  local expected
  local current
  local link_disp

  link_disp="$(rel_display "$link")"

  if [[ ! -e "$target" && ! -L "$target" ]]; then
    if [[ "$DRY_RUN" == true ]]; then
      if [[ "$style" == "absolute" ]]; then
        expected="$target"
      else
        expected="$(python3 -c 'import os,sys; print(os.path.relpath(sys.argv[1], sys.argv[2]))' "$target" "$(dirname "$link")")"
      fi
      echo "dry-run  link $link_disp -> $expected"
      return 0
    fi
    echo "error: target does not exist: $target" >&2
    exit 1
  fi

  if [[ "$DRY_RUN" != true ]]; then
    mkdir -p "$(dirname "$link")"
  else
    echo "dry-run  mkdir -p $(dirname "$link_disp")"
  fi

  if [[ "$style" == "absolute" ]]; then
    expected="$target"
  else
    expected="$(python3 -c 'import os,sys; print(os.path.relpath(sys.argv[1], sys.argv[2]))' "$target" "$(dirname "$link")")"
  fi

  if [[ -L "$link" ]]; then
    current="$(readlink "$link")"
    if [[ "$current" == "$expected" ]]; then
      echo "ok      $link_disp -> $expected"
      return 0
    fi
    if [[ "$FORCE" != true ]]; then
      echo "error: $link_disp is a symlink to '$current' (expected '$expected'). Re-run with --force to replace the symlink." >&2
      exit 1
    fi
    if [[ "$DRY_RUN" == true ]]; then
      echo "dry-run  replace symlink $link_disp -> $expected"
      return 0
    fi
    ln -sfn "$expected" "$link"
    echo "replaced $link_disp -> $expected"
    return 0
  fi

  if [[ -e "$link" ]]; then
    echo "error: $link_disp exists and is not a symlink. Refusing to delete real content. Move it aside and re-run." >&2
    exit 1
  fi

  if [[ "$DRY_RUN" == true ]]; then
    echo "dry-run  link $link_disp -> $expected"
    return 0
  fi

  ln -s "$expected" "$link"
  echo "linked  $link_disp -> $expected"
}

# Copy a file if destination is missing. Skip if anything exists there.
copy_file_if_missing() {
  local src="$1"
  local dest="$2"
  local dest_disp

  dest_disp="$(rel_display "$dest")"

  if [[ ! -f "$src" ]]; then
    echo "error: source file missing: $src" >&2
    exit 1
  fi

  if [[ -e "$dest" || -L "$dest" ]]; then
    echo "skip    $dest_disp (exists)"
    return 0
  fi

  if [[ "$DRY_RUN" == true ]]; then
    echo "dry-run  copy $dest_disp"
    return 0
  fi

  mkdir -p "$(dirname "$dest")"
  cp "$src" "$dest"
  echo "copied  $dest_disp"
}

# Copy a directory tree if destination is missing.
copy_dir_if_missing() {
  local src="$1"
  local dest="$2"
  local dest_disp

  dest_disp="$(rel_display "$dest")"

  if [[ ! -d "$src" ]]; then
    echo "error: source directory missing: $src" >&2
    exit 1
  fi

  if [[ -e "$dest" || -L "$dest" ]]; then
    echo "skip    $dest_disp (exists)"
    return 0
  fi

  if [[ "$DRY_RUN" == true ]]; then
    echo "dry-run  copy tree $dest_disp"
    return 0
  fi

  mkdir -p "$(dirname "$dest")"
  cp -R "$src" "$dest"
  echo "copied  $dest_disp/"
}

touch_if_missing() {
  local dest="$1"
  local dest_disp

  dest_disp="$(rel_display "$dest")"

  if [[ -e "$dest" || -L "$dest" ]]; then
    echo "ok      $dest_disp"
    return 0
  fi

  if [[ "$DRY_RUN" == true ]]; then
    echo "dry-run  touch $dest_disp"
    return 0
  fi

  mkdir -p "$(dirname "$dest")"
  : >"$dest"
  echo "created $dest_disp"
}

# --- modes ------------------------------------------------------------

install_harness() {
  safe_symlink_abs "$(abs_under "$ROOT" "AGENTS.md")" "$(abs_under "$ROOT" "CLAUDE.md")"
  safe_symlink_abs "$(abs_under "$ROOT" ".agents/skills")" "$(abs_under "$ROOT" ".opencode/skills")"
  safe_symlink_abs "$(abs_under "$ROOT" ".agents/skills")" "$(abs_under "$ROOT" ".claude/skills")"
  safe_symlink_abs "$(abs_under "$ROOT" ".agents/skills")" "$(abs_under "$ROOT" ".cursor/skills")"
  safe_symlink_abs "$PLAYBOOK_DOCS" "$(abs_under "$ROOT" ".agents/docs")"

  local asset
  for asset in \
    ".cursor/hooks.json" \
    ".cursor/hooks/block-env-dump.sh" \
    ".claude/settings.json" \
    ".opencode/plugins/block-env-dump.ts"
  do
    if [[ ! -e "$ROOT/$asset" ]]; then
      echo "error: missing safety asset: $asset" >&2
      exit 1
    fi
    echo "ok      asset $asset"
  done

  if [[ "$DRY_RUN" != true ]]; then
    chmod +x "$ROOT/.cursor/hooks/block-env-dump.sh"
  fi

  echo ""
  if [[ "$DRY_RUN" == true ]]; then
    echo "Dry run complete. No filesystem changes were made."
  else
    echo "Personal agent harness symlinks installed."
  fi
}

install_project() {
  local project
  project="$(cd "$PROJECT_PATH" && pwd)"

  if [[ ! -d "$project" ]]; then
    echo "error: --project path is not a directory: $PROJECT_PATH" >&2
    exit 1
  fi

  echo "Scaffolding project: $project"
  echo "Harness source     : $ROOT"
  echo ""

  # AGENTS.md: copy if missing; skip if present (never overwrite).
  if [[ -e "$project/AGENTS.md" || -L "$project/AGENTS.md" ]]; then
    echo "skip    AGENTS.md (exists in project)"
  else
    copy_file_if_missing "$ROOT/AGENTS.md" "$project/AGENTS.md"
  fi

  # CLAUDE.md → AGENTS.md inside the project
  if [[ -e "$project/AGENTS.md" || -L "$project/AGENTS.md" || "$DRY_RUN" == true ]]; then
    safe_symlink_abs "$project/AGENTS.md" "$project/CLAUDE.md"
  fi

  # Skills: project → harness (absolute link; reliable from any project path)
  safe_symlink_abs "$ROOT/.agents/skills" "$project/.agents/skills" absolute

  # Provider adapters inside the project
  safe_symlink_abs "$project/.agents/skills" "$project/.cursor/skills"
  safe_symlink_abs "$project/.agents/skills" "$project/.claude/skills"
  safe_symlink_abs "$project/.agents/skills" "$project/.opencode/skills"

  # Plans scaffold
  touch_if_missing "$project/.agents/plans/.gitkeep"
  copy_dir_if_missing "$ROOT/.agents/plans/_template" "$project/.agents/plans/_template"

  # Safety hooks / plugins (copied so the project works when opened alone)
  copy_file_if_missing "$ROOT/.cursor/hooks.json" "$project/.cursor/hooks.json"
  copy_file_if_missing "$ROOT/.cursor/hooks/block-env-dump.sh" "$project/.cursor/hooks/block-env-dump.sh"
  copy_file_if_missing "$ROOT/.claude/settings.json" "$project/.claude/settings.json"
  copy_file_if_missing "$ROOT/.opencode/plugins/block-env-dump.ts" "$project/.opencode/plugins/block-env-dump.ts"
  if [[ "$DRY_RUN" != true && -f "$project/.cursor/hooks/block-env-dump.sh" ]]; then
    chmod +x "$project/.cursor/hooks/block-env-dump.sh"
  fi

  # Playbook docs (best-effort)
  if [[ -d "$PLAYBOOK_DOCS" ]]; then
    safe_symlink_abs "$PLAYBOOK_DOCS" "$project/.agents/docs" absolute
  else
    echo "skip    .agents/docs (playbook docs not found at $PLAYBOOK_DOCS)"
    echo "        Set PLAYBOOK_DOCS=/path/to/docs and re-run --project to link them."
  fi

  copy_file_if_missing "$ROOT/.agents/docs-index.md" "$project/.agents/docs-index.md"

  echo ""
  echo "Suggested .gitignore entries for the target project (not applied automatically):"
  cat <<'EOF'
  .agents/docs
  .agents/plans/*
  !.agents/plans/.gitkeep
  !.agents/plans/_template/
  !.agents/plans/_template/**
EOF

  echo ""
  if [[ "$DRY_RUN" == true ]]; then
    echo "Dry run complete. No filesystem changes were made."
  else
    echo "Project scaffolded for personal agent harness (core + hooks/docs)."
    echo "Next: open the project in your agent and run rpi-plan-create."
  fi
}

# --- run --------------------------------------------------------------

case "$MODE" in
  harness)
    install_harness
    ;;
  project)
    if [[ -z "$PROJECT_PATH" ]]; then
      echo "error: --project requires a directory path" >&2
      exit 1
    fi
    if [[ ! -d "$PROJECT_PATH" ]]; then
      echo "error: --project path is not a directory: $PROJECT_PATH" >&2
      exit 1
    fi
    install_project
    ;;
  *)
    echo "error: unknown mode: $MODE" >&2
    exit 1
    ;;
esac
