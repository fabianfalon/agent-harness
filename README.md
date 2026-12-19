# Agent Harness

Skills, convention docs, and a Spec-Driven workflow for Claude Code, Cursor, and Codex.

Clone this repository and install with git and shell. Docs live in `docs/` and travel with the clone.

## What you get

| Surface | Role |
|---------|------|
| `AGENTS.md` | Canonical agent rules. `CLAUDE.md` is a symlink to this file. |
| `.agents/skills/` | Shared skills. Source of truth for every agent. |
| `docs/` | Convention docs, read on demand from the map in `AGENTS.md`. |
| `.agents/plans/` | Spec-Driven plans, one vertical-slice phase at a time. |
| Safety hooks | Guardrails for OpenCode, Cursor, and Claude Code. |

## Install

```bash
git clone git@github.com:fabianfalon/agent-harness.git
cd agent-harness
./scripts/install.sh
# or: make install-symlinks
```

Install wires this repo and your user skill directories:

- `CLAUDE.md` → `AGENTS.md`
- `.claude/skills`, `.cursor/skills`, and `.opencode/skills` → `.agents/skills`
- `~/.agents/skills` (Codex and Cursor), `~/.claude/skills` (Claude Code), `~/.cursor/skills` (Cursor)

Safe by default:

- Creates relative symlinks when missing (absolute for cross-path project skill links).
- Refuses to delete real files or directories.
- Ensures safety hook assets exist and marks the Cursor hook executable.
- Use `--force` only to replace a **wrong symlink** (never real content).
- `--dry-run` prints actions without writing.

```bash
./scripts/install.sh --dry-run
./scripts/install.sh --force   # only if a link points elsewhere
```

## Supported agents

| Agent | How it finds the harness |
|-------|--------------------------|
| Claude Code | `CLAUDE.md` → `AGENTS.md`, skills in `.claude/skills` and `~/.claude/skills` |
| Cursor | `AGENTS.md`, skills in `.cursor/skills`, `.agents/skills`, and `~/.cursor/skills` |
| Codex | `AGENTS.md`, skills in `.agents/skills` and `~/.agents/skills` |

OpenCode adapters stay in the repo (`.opencode/skills`, agents, and the safety plugin). They are optional extras.

## Scaffold another project

The target directory must already exist.

```bash
mkdir -p ~/Projects/mi-app
./scripts/install.sh --project ~/Projects/mi-app
# or: make install-project PROJECT=~/Projects/mi-app
```

That copies or links into the target:

- `AGENTS.md` (skipped if it already exists) + `CLAUDE.md`
- `docs/` merged without overwriting existing files
- `.agents/skills` → this harness (live updates)
- Cursor / Claude / OpenCode skill adapters
- `.agents/plans/` + plan template
- Safety hooks and plugins

Then open the project in your agent and run `create-plan`.

## Workflow

Non-trivial features follow Spec-Driven Development:

```text
create-plan → review → implement-plan-phase → review → commit → next phase
```

- **`create-plan`**: explores the repo, drafts Spec (Given/When/Then), vertical-slice phases, and public contracts. Writes the plan only after you approve it.
- **`implement-plan-phase`**: implements one phase, runs checks, updates the plan, and stops. Never auto-commits.
- **`commit`**: Conventional Commits, only when you ask. Does not push unless you ask.
- **`create-pull-request`**: opens or updates a PR when you ask.

Skip the plan when the change fits in one small commit.

Other skills: `grill-me`, `tdd`, `add-tests`, `run-checks`, `review-pr`, `debugging`, `security-audit`, `make-migration`, `new-endpoint`, `new-django-app`, `new-django-project`, `create-doc`.

Convention index: [`docs/README.md`](docs/README.md). Full rules: [`AGENTS.md`](AGENTS.md).

No automatic commits, pushes, merges, or deployments.

## Verify

```bash
make verify
```

Checks the repo layout, vendored docs, skill names, safety hooks, and a temp-dir smoke test for install and `--project`.

## Safety model

Hooks and plugins block naive `export`, env dumps, and some `.env` reads:

| Agent | Mechanism |
|-------|-----------|
| OpenCode | `.opencode/plugins/block-env-dump.ts` |
| Cursor | `.cursor/hooks.json` + `.cursor/hooks/block-env-dump.sh` |
| Claude Code | `.claude/settings.json` PreToolUse → same shell guard script |

These are guardrails, not a security boundary. They are easy to bypass. Do not treat them as secret protection.

## Layout

```
AGENTS.md                 # canonical agent rules (CLAUDE.md symlinks here)
docs/                     # convention docs
.agents/skills/           # shared skills (source of truth)
.agents/plans/            # Spec-Driven plans
.agents/docs-index.md     # compatibility map; docs/README.md is the source of truth
.claude/skills            # symlink to .agents/skills
.cursor/skills            # symlink to .agents/skills
.opencode/skills          # symlink to .agents/skills
.opencode/agents/         # OpenCode subagents
.opencode/plugins/        # OpenCode safety plugin
.cursor/hooks/            # Cursor shell hooks
.claude/settings.json     # Claude Code PreToolUse guard
scripts/install.sh        # harness wiring + --project scaffold
scripts/verify.sh         # structural checks + install smoke
```
