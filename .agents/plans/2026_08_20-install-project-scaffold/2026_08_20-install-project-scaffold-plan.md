---
name: "2026_08_20-install-project-scaffold"
description: "Add install.sh --project to scaffold the personal agent harness into a target repository via safe symlinks."
created_at: "2026-08-20T17:57:44Z"

created_by:
  tool: "Cursor"
  model:
    name: "Cursor Composer"
    version: "unknown"
    reasoning_effort: "medium"

implemented_by:
  tool: "Cursor"
  model:
    name: "Cursor Composer"
    version: "unknown"
    reasoning_effort: "medium"

last_implementation_at: "2026-08-20T18:04:00Z"
has_completed_all_phases: true
---

# Install `--project` scaffold

## Goal

Extend the harness installer so `./scripts/install.sh --project <path>` scaffolds a target repo for RPI/skills/hooks by symlinking into this harness (and optionally the playbook docs), without deleting or overwriting existing real project files. If the target already has `AGENTS.md`, skip that file and continue.

## Context

- Current installer only wires **this** repo: [scripts/install.sh](../../../scripts/install.sh) (`safe_symlink`, playbook docs, hook asset checks).
- Verification: [scripts/verify.sh](../../../scripts/verify.sh), [Makefile](../../../Makefile).
- Prior art: playbook `install.sh --project` (copy + never overwrite) at `agentic-engineering-playbook/install.sh`.
- Consumer flow already described informally in chat; this plan makes it a first-class CLI.
- Working plans are gitignored by default ([.gitignore](../../../.gitignore)); whitelist this plan folder when committing.

## Constraints

- Never delete real files/directories in the target.
- Default skill strategy: **symlink** to the harness `.agents/skills` (no `--copy` in this plan).
- If target already has `AGENTS.md`: **skip** (do not overwrite); still create missing pieces.
- Same for other existing real files: skip or refuse symlink replace unless `--force` on **wrong symlinks only** (same semantics as current installer).
- `--dry-run` must print actions without writing.
- No automatic git commit/push in the target or harness.
- Keep changes focused; do not invent a global `~/.claude` installer in this plan.

## Acceptance criteria

- [x] `./scripts/install.sh --project /path/to/proj` scaffolds a usable agent layout in that path.
- [x] Skills in the target resolve to this harness via symlink.
- [x] Existing `AGENTS.md` in the target is left untouched (skipped with a clear message).
- [x] `--dry-run` makes no filesystem changes.
- [x] A tmpdir smoke in `verify` (or a dedicated script invoked by verify) proves the happy path.
- [x] README documents the flow for a greenfield project.

## Public contracts

| Contract | Change |
|----------|--------|
| `scripts/install.sh` | Add `--project <path>`; reuse safe link helpers; optional `PLAYBOOK_DOCS` for target docs link |
| `Makefile` | Add `install-project` (e.g. `make install-project PROJECT=/path`) |
| `scripts/verify.sh` | Smoke-test `--project` against a temp directory |
| `README.md` | Document `--project` greenfield usage |
| `.gitignore` | Whitelist this plan directory so it can be committed |
| Target layout | Documented files/symlinks created under `<project>/` |

### Target layout (after successful `--project`)

```text
<project>/
  AGENTS.md              # copied from harness if missing; skipped if present
  CLAUDE.md              # symlink → AGENTS.md (if missing / wrong symlink + --force)
  .agents/
    skills → <harness>/.agents/skills
    docs → <playbook>/docs   # only if playbook docs exist; else skip with message
    docs-index.md            # copy if missing
    plans/.gitkeep
    plans/_template/…        # copy template tree if missing
  .cursor/skills → .agents/skills
  .claude/skills → .agents/skills
  .opencode/skills → .agents/skills
  .cursor/hooks.json + hooks/block-env-dump.sh   # copy if missing
  .claude/settings.json                          # copy if missing
  .opencode/plugins/block-env-dump.ts            # copy if missing
```

Hook scripts are **copied** (not symlinked) so the target keeps working if opened alone; skills stay symlinked to the harness for live updates.

## Phases

### Phase 1 — CLI + core scaffold (AGENTS, skills, adapters, plans)

**Description:** Add `--project <path>` end-to-end for the minimum usable RPI/skills layout, with dry-run and skip-existing-AGENTS behavior.

- [x] Whitelist `.agents/plans/2026_08_20-install-project-scaffold/` in `.gitignore` (same pattern as the foundation plan).
- [x] Extend `scripts/install.sh` argument parsing: `--project <path>` (require path; error if missing/not a directory — or create directory only if user passed an existing parent? Prefer: require existing directory, like playbook).
- [x] Factor shared helpers so harness-local install and project install both use `safe_symlink` / copy-if-missing without `rm -rf`.
- [x] Project mode actions:
  - Copy `AGENTS.md` if absent; if present, print skip and continue.
  - Symlink `CLAUDE.md` → `AGENTS.md` in the target.
  - Symlink `<project>/.agents/skills` → harness `.agents/skills`.
  - Symlink provider adapters `.cursor/skills`, `.claude/skills`, `.opencode/skills` → `.agents/skills` (relative inside project).
  - Ensure `<project>/.agents/plans/.gitkeep` and copy `_template/` if missing.
  - Support `--dry-run` and `--force` (symlink retarget only).
- [x] Keep default (no `--project`) behavior unchanged for this harness repo.
- [x] Verify with `make verify` plus a manual or scripted dry-run against a temp dir for project mode. Fix issues if any.
- [x] STOP. Present changes for review and suggest commit messages. Do NOT proceed to phase 2 until the user explicitly asks.

### Phase 2 — Hooks, playbook docs link, docs-index

**Description:** Complete the scaffold with safety assets and optional docs symlink so a greenfield project matches the harness safety/docs story.

- [x] In `--project` mode, copy-if-missing: `.cursor/hooks.json`, `.cursor/hooks/block-env-dump.sh` (chmod +x), `.claude/settings.json`, `.opencode/plugins/block-env-dump.ts`.
- [x] If `PLAYBOOK_DOCS` (or default sibling playbook path) exists, symlink `<project>/.agents/docs` → that docs dir; otherwise skip with a clear message (project still usable).
- [x] Copy-if-missing `.agents/docs-index.md` from harness.
- [x] Optionally print a short suggested `.gitignore` snippet for the target (`.agents/docs`, plans policy) without overwriting an existing `.gitignore` unless a dedicated merge-safe append is trivial — prefer print-only if merge is risky.
- [x] Verify project-mode dry-run + real temp scaffold includes hooks; `make verify` still green. Fix issues if any.
- [x] STOP. Present changes for review and suggest commit messages. Do NOT proceed to phase 3 until the user explicitly asks.

### Phase 3 — Verify smoke, Makefile, README

**Description:** Make the feature discoverable and automatically checked.

- [x] Add `Makefile` target `install-project` requiring `PROJECT=/abs/or/rel/path`.
- [x] Extend `scripts/verify.sh` (or `scripts/verify-project-install.sh` called from verify): create temp dir, run `--project`, assert key symlinks/files, run `--project` again (idempotent), assert existing `AGENTS.md` is skipped/unchanged, cleanup.
- [x] Update `README.md` with greenfield steps: create folder → `--project` → open in Cursor → `rpi-plan-create`.
- [x] Update usage/`--help` text in `install.sh`.
- [x] Verify `make verify` passes. Fix issues if any.
- [x] STOP. Present changes for review and suggest commit messages.

## Risks

- Relative symlinks from an arbitrary project path to the harness can be long but should work via `realpath`/`relpath`.
- Targets without the playbook still work; docs symlink is best-effort.
- Copied hooks may drift from harness updates (acceptable; document re-run `--project` / manual refresh later).
- Opening the target on another machine breaks skill symlinks unless the harness path exists (accepted for personal symlink strategy).

## Open questions (answered)

1. Granularity: intermediate **3 phases**. Approved.
2. Skills strategy: **symlink** to harness. Approved.
3. Existing `AGENTS.md`: **skip**. Approved.

## Next step

All planned phases for `--project` are complete. Optional: commit and push; try scaffolding a real greenfield folder with `make install-project PROJECT=...`.
