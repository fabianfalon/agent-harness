# Personal Agent Harness

Personal, provider-neutral engineering harness for Python / Django / FastAPI work.

Process inspiration: [CodelyTV/agent-harness](https://github.com/CodelyTV/agent-harness) (shared skills, RPI, safe symlinks, safety hooks). Domain conventions come from the personal [agentic-engineering-playbook](../agentic-engineering-playbook) via a **live symlink** at `.agents/docs`.

## What works today

| Surface | Status |
|---------|--------|
| Shared skills in `.agents/skills/` | Present |
| `AGENTS.md` rules + doc routing | Present |
| `CLAUDE.md` → `AGENTS.md` | After `make install-symlinks` |
| Skills linked for OpenCode / Claude Code / Cursor | After `make install-symlinks` |
| Scaffold into another project | `./scripts/install.sh --project <path>` |
| RPI plan → one-phase implement | `rpi-plan-create` / `rpi-plan-implement` |
| Playbook docs at `.agents/docs` | Symlink to playbook `docs/` |
| Workflow skills | `tdd`, `run-checks`, `git-conventional-commit` |
| Safety hooks | OpenCode plugin + Cursor hooks + Claude settings |

## Install (this harness repo)

```bash
make install-symlinks
# or: ./scripts/install.sh
```

Requires the playbook checkout as a sibling directory by default:

```text
Documents/Projects/
  agent-harness/                  # this repo (local folder may differ)
  agentic-engineering-playbook/   # docs/ is linked into .agents/docs
```

Override the path if needed:

```bash
PLAYBOOK_DOCS=/path/to/agentic-engineering-playbook/docs ./scripts/install.sh
```

Safe by default:

- Creates relative symlinks when missing (absolute for cross-path project skill links).
- Refuses to delete real files/directories.
- Ensures safety hook assets exist and marks the Cursor hook executable.
- Use `--force` only to replace a **wrong symlink** (never real content).
- `--dry-run` prints actions without writing.

```bash
./scripts/install.sh --dry-run
./scripts/install.sh --force   # only if a link points elsewhere
```

**Portability:** `.agents/docs` is created by install and **not committed** (see `.gitignore`). Another machine needs the playbook sibling layout (or `PLAYBOOK_DOCS`) and then `make install-symlinks`.

## Scaffold a greenfield project

```bash
mkdir -p ~/Documents/Projects/mi-app
make install-project PROJECT=~/Documents/Projects/mi-app
# or: ./scripts/install.sh --project ~/Documents/Projects/mi-app
```

That copies/links into the target:

- `AGENTS.md` (skipped if it already exists) + `CLAUDE.md`
- `.agents/skills` → this harness (live updates)
- Cursor / Claude / OpenCode skill adapters
- `.agents/plans/` + plan template
- Safety hooks/plugins
- `.agents/docs` → playbook docs when available + `docs-index.md`

Then open `mi-app` in Cursor and run `rpi-plan-create`.

## Verify

```bash
make verify
```

Includes a temp-dir smoke test for `--project`.

## Workflow

- Feature: Research → Plan (`rpi-plan-create`) → one vertical slice (`rpi-plan-implement`) → TDD (`tdd`) → `run-checks` → review
- Bug: Reproduce → root cause → regression test → fix → verify
- Commit: `git-conventional-commit` only when you ask
- Review: read-only → findings → human decision

Convention map: [`.agents/docs-index.md`](.agents/docs-index.md).

No automatic commits, pushes, merges, or deployments.

## Safety model (honest)

Hooks/plugins block naive `export`, env dumps, and some `.env` reads:

| Agent | Mechanism |
|-------|-----------|
| OpenCode | `.opencode/plugins/block-env-dump.ts` |
| Cursor | `.cursor/hooks.json` + `.cursor/hooks/block-env-dump.sh` |
| Claude Code | `.claude/settings.json` PreToolUse → same shell guard script |

These are **guardrails, not a security boundary**. They are easy to bypass (custom scripts, other tools). Do not treat them as secret protection.

## Layout

```
AGENTS.md                 # canonical agent rules (CLAUDE.md symlinks here)
.agents/skills/           # shared skills (source of truth)
.agents/plans/            # RPI plans
.agents/docs -> ...       # local symlink to playbook docs/ (gitignored; from install)
.agents/docs-index.md     # harness-side index (not inside playbook)
.opencode/agents/         # OpenCode subagents
.opencode/plugins/        # OpenCode safety plugin
.cursor/hooks/            # Cursor shell hooks (block-env-dump)
.claude/settings.json     # Claude Code PreToolUse → same guard script
scripts/install.sh        # harness wiring + --project scaffold
scripts/verify.sh         # structural checks + --project smoke
```
