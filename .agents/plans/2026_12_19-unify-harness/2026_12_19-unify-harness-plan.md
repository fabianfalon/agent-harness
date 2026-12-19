---
name: "2026_12_19-unify-harness"
description: "Make agent-harness a self-contained, git-installable source of skills, docs, and SDD workflow for Claude Code, Cursor, and Codex."
created_at: "2026-12-19T12:54:00Z"
status: completed
last_implementation_at: "2026-12-19T13:10:00Z"
---

# Unify the agent harness

## Spec

### Goal

`agent-harness` is the single source of truth for skills, convention docs, and the Spec-Driven workflow. A fresh clone installs with git and shell only. Claude Code, Cursor, and Codex share the same `AGENTS.md` and `.agents/skills/`.

### Acceptance criteria

- Given a fresh clone on another machine, When you run `./scripts/install.sh`, Then skills and docs resolve with no sibling playbook checkout.
- Given Claude Code, Cursor, or Codex, When the harness is installed, Then the agent can read `AGENTS.md` and discover the skills in `.agents/skills/`.
- Given a non-trivial feature, When you run `/create-plan`, Then the plan includes Spec (Given/When/Then), vertical-slice phases, and is written only after approval.
- Given an approved plan, When you run `/implement-plan-phase`, Then only one phase is implemented, checks run, and nothing is committed until the user asks.
- Given a commit, When `/commit` runs, Then the message follows Conventional Commits, with no AI attribution and no automatic push.
- Given the README, When someone reads it, Then it describes skills, docs, install, supported agents, and workflow only.

### Out of scope

- Factory CLI, `factory go`, APM, OpenSpec
- Rewriting the factory repo
- Archiving the playbook or the old harness remotes
- Copilot, Junie, or other agents beyond Claude Code, Cursor, Codex, and the existing OpenCode adapters

### Decisions

- Source of truth: this repository.
- Shared layout for every agent: `AGENTS.md` + `.agents/skills/` + `docs/`.
- `CLAUDE.md` stays a symlink to `AGENTS.md`.
- Skill names: `create-plan`, `implement-plan-phase`, `commit`, `create-doc`, `create-pull-request`.
- Docs live in `docs/` and are committed. Drop the `.agents/docs` playbook symlink.
- Plans: no tool or model in frontmatter.
- Skill frontmatter uses the shared Agent Skills fields (`name`, `description`). Drop OpenCode-only `compatibility` as a requirement.
- Install links skills into `~/.agents/skills` (Codex, Cursor), `~/.claude/skills` (Claude Code), and `~/.cursor/skills` (Cursor). Codex does not need `.codex/skills`.
- Agent-specific extras stay optional: Claude subagents, Cursor/Claude/OpenCode safety hooks.
- README stays generic.

### Notes

- Current harness skills still point at `.agents/docs`, which is a gitignored symlink to a sibling playbook.
- Current install wires Claude, Cursor, and OpenCode. Codex already reads `.agents/skills` and `~/.agents/skills`.
- Playbook SDD work lives uncommitted in the playbook checkout; copy from those files, do not depend on that remote.

## Context

- [AGENTS.md](../../../AGENTS.md)
- [README.md](../../../README.md)
- [scripts/install.sh](../../../scripts/install.sh)
- [scripts/verify.sh](../../../scripts/verify.sh)
- [.agents/skills/](../../skills/)
- [.agents/docs-index.md](../../docs-index.md)
- Playbook docs and skills: `/Users/fabianfalon/Projects/agentic-engineering-playbook`
- Factory skills used as reference for portable wording: `/Users/fabianfalon/Projects/factory/skills`

## Public contracts

| Contract | Change |
|----------|--------|
| `docs/**` | Vendor playbook conventions into this repo |
| `AGENTS.md` | Docs map to `docs/`; SDD flow; agent-neutral |
| `.agents/skills/*` | Unified pack; remove django/fastapi/python-quality routers |
| `scripts/install.sh` | No `PLAYBOOK_DOCS`; link `~/.agents/skills`; `--project` copies `docs/` |
| `scripts/verify.sh` | Check vendored docs, new skill names, agent adapters |
| `README.md` | Install, layout, workflow, Claude/Cursor/Codex |
| `.agents/plans/_template/plan.md` | Spec + phases; no model metadata |
| `.claude/skills`, `.cursor/skills`, `.opencode/skills` | Keep as symlinks to `.agents/skills` |
| `CLAUDE.md` | Keep symlink to `AGENTS.md` |

## Phases

### Phase 1: Self-contained docs and install

Vendor the convention docs, point `AGENTS.md` at `docs/`, and make install work from a lone clone. After this phase another machine can clone the harness and get docs without the playbook.

**Public contracts**

- `docs/**` copied from the playbook, including `docs/workflow/spec-driven-development.md`
- `AGENTS.md` docs map uses `docs/`
- `scripts/install.sh` no longer requires `PLAYBOOK_DOCS`
- `--project` copies `docs/` into the target
- `scripts/verify.sh` checks vendored docs
- `.gitignore` no longer ignores `.agents/docs` as a required playbook link
- Install also links `~/.agents/skills` for Codex and Cursor

**To-do**

- [x] Copy playbook `docs/` into this repo
- [x] Rewrite `AGENTS.md` to route to `docs/` and keep the file agent-neutral
- [x] Replace `.agents/docs-index.md` with a map of `docs/`
- [x] Update `scripts/install.sh`: drop playbook symlink, copy docs on `--project`, link `~/.agents/skills`
- [x] Update `scripts/verify.sh` for vendored docs and the new install contract
- [x] Stop gitignoring `.agents/docs` as a playbook link; remove the leftover symlink if present
- [x] Run `make verify` and fix every failure
- [x] STOP. Present the changes for review and suggest commit messages. Do not start the next phase until the user asks.

### Phase 2: Unified skills

Replace the thin August skills with the SDD and stack skills. Skills read `docs/` and work in Claude Code, Cursor, and Codex.

**Public contracts**

- Skills added: `create-plan`, `implement-plan-phase`, `commit`, `create-pull-request`, `create-doc`, `grill-me`, `tdd`, `add-tests`, `run-checks`, `review-pr`, `debugging`, `security-audit`, `make-migration`, `new-endpoint`, `new-django-app`, `new-django-project`
- Skills removed: `rpi-plan-create`, `rpi-plan-implement`, `git-conventional-commit`, `convention-capture`, `django`, `fastapi`, `python-quality`, `code-review` (review stays available as a Claude agent)
- `create-plan` writes Spec + vertical slices under `.agents/plans/`
- `implement-plan-phase` implements one phase and never auto-commits
- `commit` never pushes unless asked
- Skill paths read `docs/`, with no `factory.conf` and no `.agents/docs`

**To-do**

- [x] Add the unified skills, adapted from the playbook and factory, with portable frontmatter
- [x] Put Spec (Given/When/Then, out of scope, decisions) into `create-plan` guidelines
- [x] Remove the retired skills
- [x] Point remaining skills at `docs/`
- [x] Keep `.claude/skills`, `.cursor/skills`, and `.opencode/skills` linked to `.agents/skills`
- [x] Run `make verify` and fix every failure
- [x] STOP. Present the changes for review and suggest commit messages. Do not start the next phase until the user asks.

### Phase 3: README, plan template, cleanup

Document the standalone harness and leave verify green.

**Public contracts**

- `README.md`: clone, install, `--project`, workflow, Claude/Cursor/Codex
- `.agents/plans/_template/plan.md`: Spec sections, no model metadata
- `.gitignore`: keep the new unify plan; drop stale playbook-link comments
- `Makefile` / `verify.sh`: final structural checks

**To-do**

- [x] Rewrite `README.md` for the self-contained harness and the three agents
- [x] Update the plan template
- [x] Align OpenCode planner/implementer agents with `create-plan` and `implement-plan-phase`
- [x] Run `make verify` and fix every failure
- [x] STOP. Present the changes for review and suggest commit messages.

## Next step

All phases are complete. Review Phase 3, then commit when asked.
