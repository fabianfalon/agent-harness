---
name: "2026_08_20-personal-harness-foundation"
description: "Merge Codely-style RPI harness mechanics with the personal Django/FastAPI/Vue playbook into a provider-neutral personal agent harness."
created_at: "2026-08-20T16:54:52Z"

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

last_implementation_at: "2026-08-20T17:45:00Z"
has_completed_all_phases: true
---

# Personal harness foundation

## Goal

Build a personal, provider-neutral agent harness that keeps Codely's best process (shared `.agents/skills`, safe symlinks, RPI plan → one phase → stop, multi-tool safety hooks) and feeds it with the engineering knowledge from `agentic-engineering-playbook` (Django, FastAPI DDD, pytest/TDD, API design, migrations, run-checks). Each phase leaves the repo usable and reviewable.

## Context

### Sources of truth to merge

- **Process template**: [CodelyTV/agent-harness](https://github.com/CodelyTV/agent-harness) (skills under `.agents/skills`, Makefile symlink targets, `CLAUDE.md → AGENTS.md`, RPI skills with guidelines, `block-export` hooks per provider).
- **Domain playbook**: sibling repo `agentic-engineering-playbook` (`CLAUDE.md`, `docs/**`, `.claude/commands/**`, `.claude/agents/**`, safer `install.sh`).

### Current harness (to evolve)

- [AGENTS.md](../../../AGENTS.md)
- [README.md](../../../README.md)
- [scripts/install.sh](../../../scripts/install.sh) (destructive `rm -rf` today)
- [.agents/skills/](../../skills/) (thin RPI/TDD/Django/FastAPI skills)
- [.opencode/agents/](../../../.opencode/agents/) (planner, debugger, reviewer)
- [.opencode/plugins/personal-safety.ts](../../../.opencode/plugins/personal-safety.ts) (weak; OpenCode-only)

### Design decisions (locked for this plan)

- **Canonical content** lives in this repo under `.agents/` + `AGENTS.md`.
- Playbook docs are **symlinked** from the sibling `agentic-engineering-playbook/docs` into `.agents/docs` via `scripts/install.sh` / `PLAYBOOK_DOCS` (live sync; machine-local; worse portability, accepted). `.agents/docs` is gitignored.
- Skills stay **provider-shared**; Claude commands / Cursor rules are thin adapters or symlinks where needed.
- Do **not** port Codely branding, Turbotuga lines, GitHub-issue RPI variants, STE100, or ts7-lsp in this plan.
- Vue docs from the playbook are included as reference-only in phase 3; no Vue-first workflow skills in this plan.
- Skill names stay `rpi-plan-create` / `rpi-plan-implement` (no Codely naming or branding).
- Phase granularity: intermediate (4 phases), approved.

## Constraints

- No automatic commits, pushes, merges, or deployments.
- Install/symlink scripts must never destroy existing non-symlink directories.
- Plans and docs written for agents: English (playbook language rule).
- Prefer existing playbook wording over rewriting conventions.
- Keep changes minimal per phase; stop for human review after each phase.
- Verification for this repo is mostly structural (shellcheck/bash -n, symlink checks, markdown presence). There is no pytest suite yet; add a tiny `scripts/verify.sh` in phase 1.

## Acceptance criteria (whole plan)

- [x] `./scripts/install.sh` (or `make install-symlinks`) safely links skills for OpenCode, Claude, and Cursor without deleting real content.
- [x] `CLAUDE.md` resolves to `AGENTS.md` via symlink.
- [x] RPI skills are operational: create plan under `.agents/plans/`, implement exactly one phase, stop, no auto-commit.
- [x] `.agents/docs` symlinks to the playbook `docs/` (including Vue reference); `AGENTS.md` routes agents to those docs.
- [x] At least these workflow skills exist and point at the docs: `tdd`, `run-checks`, plus hardened `rpi-plan-create` / `rpi-plan-implement` / `convention-capture`.
- [x] Safety hooks block naive `export`/env dumps on OpenCode and Cursor; Claude gets an equivalent deny rule where supported.
- [x] README accurately describes what is supported (no overclaim).

## Public contracts (expected)

| Contract | Change |
|----------|--------|
| `scripts/install.sh` | Safe symlink installer; optional `--dry-run`; no `rm -rf` of non-symlink targets |
| `Makefile` | Targets: `install-symlinks`, `verify` (and optionally per-provider targets) |
| `scripts/verify.sh` | Structural verification entrypoint |
| `AGENTS.md` | Slim principles + routing to skills/docs |
| `CLAUDE.md` | Symlink → `AGENTS.md` |
| `.agents/skills/*/SKILL.md` | Invocable workflow skills with clear stop conditions |
| `.agents/docs` | Symlink to playbook `docs/` (live, machine-local) |
| `.agents/plans/**` | Plan storage + optional template |
| `.cursor/hooks.json` + hook script | `beforeShellExecution` block for `export` |
| `.opencode/plugins/*.ts` | Env/export guard auto-loaded by OpenCode |
| `.opencode/agents/implementer.md` | One-phase implementer subagent |
| `README.md` | Honest multi-provider status |

## Phases

### Phase 1 — Safe install, symlinks, and honesty

**Description:** Make the harness installable without data loss and tell the truth in README. Deliver something you can run immediately.

- [x] Replace `scripts/install.sh` with Codely-style safe linking (`ln -sfn` only when destination is missing or already the expected symlink; refuse/overwrite-prompt if a real directory/file exists).
- [x] Add `CLAUDE.md` → `AGENTS.md` symlink generation.
- [x] Link `.agents/skills` into `.opencode/skills`, `.claude/skills`, `.cursor/skills` safely.
- [x] Add `Makefile` with `install-symlinks` and `verify`.
- [x] Add `scripts/verify.sh`: check required paths exist, symlinks resolve, install is idempotent dry-check.
- [x] Update `README.md`: OpenCode/Claude/Cursor support status, install steps, RPI overview, pointer to playbook heritage; remove overclaims.
- [x] Create `.agents/plans/.gitkeep` and `.agents/docs/.gitkeep` scaffolding.
- [x] Verify with `make verify` / `bash -n` on scripts. Fix issues if any.
- [x] STOP. Present changes for review; suggest commit messages. Do NOT proceed to phase 2 until asked.

### Phase 2 — RPI skills at Codely depth (personal, not forked branding)

**Description:** Make Research → Plan → one-phase implement actually constrain the agent.

**Note on research:** There is **no** separate `rpi-research` skill. Research/exploration is a mandatory first step inside `rpi-plan-create` (same pattern as Codely's plan-create). A standalone research skill would only be justified later if we need "explore without planning" as a first-class user-invocable flow.

- [x] Expand `rpi-plan-create`: user-invocable frontmatter, steps (explore/research → propose phases → wait for approval → write plan), plan path convention `.agents/plans/{name}/{name}-plan.md`.
- [x] Add `rpi-plan-create/resources/plan-guidelines.md` adapted from Codely (vertical slices, checkboxes, verify+STOP footers) without Codely mascot/branding requirements.
- [x] Expand `rpi-plan-implement`: implement only first incomplete phase; update checkboxes; never auto-commit; suggest 3 commit messages; STOP.
- [x] Add a minimal plan template under `.agents/plans/_template/` or document the required sections in guidelines.
- [x] Add `.opencode/agents/implementer.md` that forces the `rpi-plan-implement` skill.
- [x] Align `planner.md` with the expanded `rpi-plan-create` skill.
- [x] Thin `AGENTS.md` default workflow section to point at these skills explicitly.
- [x] Verify structural checks still pass; spot-check that skills reference real paths. Fix issues if any.
- [x] STOP. Present changes for review; suggest commit messages. Do NOT proceed to phase 3 until asked.

### Phase 3 — Symlink playbook knowledge and route to it

**Description:** Bring Django/FastAPI/pytest/API/DB/security/Vue conventions into the harness via symlink and stop duplicating them as shallow skills.

- [x] Replace `.agents/docs` scaffold with a symlink to sibling `agentic-engineering-playbook/docs` (extend `install.sh` with `PLAYBOOK_DOCS`; document the machine-local path; gitignore the link).
- [x] Include Vue docs as reference-only via that symlink (no Vue workflow skills yet).
- [x] Rewrite `AGENTS.md` Technology sections to **route** (“before Django work, read `.agents/docs/backend/django-app-structure.md`”) instead of restating rules.
- [x] Slim overlapping generic advice from `python-quality`, `django`, `fastapi` skills: short routers + pitfalls, linking to `.agents/docs/`.
- [x] Point `convention-capture` at `.agents/docs/` + documentation-standard template.
- [x] Add a short harness-side index (e.g. `.agents/docs-index.md` or README section) listing key convention paths (do not write inside the symlinked playbook tree).
- [x] Note in README that `.agents/docs` is a live symlink to the playbook (portability tradeoff).
- [x] Verify paths and links resolve (`make verify` + link sanity). Fix issues if any.
- [x] STOP. Present changes for review; suggest commit messages. Do NOT proceed to phase 4 until asked.

### Phase 4 — Workflow skills from playbook + multi-provider safety

**Description:** Port the highest-value playbook commands into shared skills and add real safety hooks beyond a single weak OpenCode plugin.

- [x] Add skill `tdd` enriched from playbook `/tdd` (red→green→refactor, ask first behavior, Django vs FastAPI paths, link docs).
- [x] Add skill `run-checks` from playbook `/run-checks` (ruff, contracts, pytest; degrade gracefully if a project lacks `make contracts`).
- [x] Add skill `git-conventional-commit` adapted from playbook `/commit` + Codely conventional commit idea (suggest message; commit only when user asks).
- [x] Replace/align `.opencode/plugins/personal-safety.ts` with a clearer `block-env-dump.ts` (word-boundary `export`, `printenv`, bare `env`, plus common `.env` cat patterns) and keep scope honest in comments.
- [x] Add Cursor `.cursor/hooks.json` + `.cursor/hooks/block-env-dump.sh` (narrow dump patterns; allow `export VAR=value`).
- [x] Add Claude `.claude/settings.json` PreToolUse running the same guard script (avoid overly broad `Bash(*export*)` globs).
- [x] Wire install script to ensure hook files are present (not only skills).
- [x] Update README with safety model limitations (hooks are guardrails, not a security boundary).
- [x] Verify `make verify`, hook script executable + bash -n, plugin syntax sanity. Fix issues if any.
- [x] STOP. Present changes for review; suggest commit messages. If this is the last phase, optionally export the conversation next to the plan.

## Out of scope (later)

- Separate `rpi-research` skill (research lives inside `rpi-plan-create`)
- GitHub-issue-backed RPI (`plan-create-github`, etc.)
- Full port of every playbook command (`new-django-project`, Vue scaffolding, etc.)
- Copilot/Junie/Codex symlink targets (easy add later via Makefile)
- Automated tests for TypeScript plugins

## Risks

- **Portability**: `.agents/docs` symlink points at an absolute machine-local playbook path; cloning the harness elsewhere requires re-pointing.
- **False security confidence**: shell hooks are bypassable; document honestly.
- **Provider path differences**: Cursor/Claude skill discovery may ignore some symlink locations; verify manually in each tool after phase 1.
- **Over-large phase 4**: if review prefers, split safety hooks into a phase 5 during implementation (only with explicit approval).

## Open questions (answered)

1. **Phase granularity**: intermediate (4 phases). Approved.
2. **Vue**: include as reference-only in phase 3. Approved.
3. **Playbook import mode**: symlink to playbook `docs/`. Approved.
4. **Skill naming**: keep `rpi-plan-*`; no Codely naming/branding. Approved.

## Next step

All planned phases are complete. Optional: export this conversation next to the plan as `2026_08_20-personal-harness-foundation-conversation.md`, then `git init` + first commit when ready.
