# Agent Harness

Skills, convention docs, and a Spec-Driven workflow for Claude Code, Cursor, and Codex.

You clone this repository once, run one install command, and your agents pick up the same skills on this machine. Convention docs live in `docs/` and travel with the clone.

## What you need

- `git`
- `bash`
- `python3`
- Claude Code, Cursor, or Codex

`make` is optional. Every `make` command below has an equivalent `./scripts/install.sh` command.

Check the tools:

```bash
git --version
bash --version
python3 --version
```

## Install in 4 steps

### 1. Clone the repository

```bash
git clone https://github.com/fabianfalon/agent-harness.git
cd agent-harness
```

If you already use SSH with GitHub:

```bash
git clone git@github.com:fabianfalon/agent-harness.git
cd agent-harness
```

Keep this folder. The installer links your agents to this clone. If you move or delete it, run the install again from the new path.

### 2. Preview the install

```bash
./scripts/install.sh --dry-run
```

This prints the links it would create. It writes nothing.

### 3. Install

```bash
./scripts/install.sh
```

The same command with `make`:

```bash
make install-symlinks
```

A successful run ends with:

```text
Agent harness installed.
```

### 4. Open a new agent session

Close the current Claude Code, Cursor, or Codex session and open a new one. Then ask the agent to use `create-plan`, or type `/create-plan` in Claude Code or Cursor.

## What the install does

It does two things.

**Inside this repository**, it wires the agent adapters:

- `CLAUDE.md` points to `AGENTS.md`
- `.claude/skills`, `.cursor/skills`, and `.opencode/skills` point to `.agents/skills`

**On your user account**, it links each skill into:

| Directory | Used by |
|-----------|---------|
| `~/.agents/skills` | Codex and Cursor |
| `~/.claude/skills` | Claude Code |
| `~/.cursor/skills` | Cursor |

After this, those agents can find the skills in any project on this machine.

The install is safe to re-run:

- It creates a link only when the path is missing.
- It leaves real files and real skill folders alone.
- It never deletes your existing skills.

## Use it in another project

The global install gives every project the skills. Each project still needs its own rules and convention docs.

You have two options.

### Option A: the project already has `AGENTS.md` and `docs/`

Open that project in your agent and work. The agent reads that project's rules. The skills come from the global install.

### Option B: add this harness to the project

The target directory must already exist.

```bash
mkdir -p ~/Projects/my-app
./scripts/install.sh --project ~/Projects/my-app
```

The same command with `make`:

```bash
make install-project PROJECT=~/Projects/my-app
```

`--project` copies:

- `AGENTS.md`, unless the project already has one
- `CLAUDE.md`
- `docs/`, without overwriting files that already exist
- `.agents/plans/` and the plan template
- safety hooks

Skills stay on the global install from step 3. The project does not get skill links to this clone.

Then open `~/Projects/my-app` in your agent and run `create-plan`.

To copy the skills into the project instead, for example when the machine has no global install:

```bash
./scripts/install.sh --project ~/Projects/my-app --vendor-skills
```

`--vendor-skills` copies each skill and leaves existing files unchanged.

## If install stops with an error

Read the last error line. These are the usual cases.

**A skill path already exists and is not a symlink**

Install refuses to delete real content. Move that file or folder aside, then run `./scripts/install.sh` again.

**A symlink points somewhere else**

Preview first:

```bash
./scripts/install.sh --dry-run --force
```

If the preview looks right, replace only those wrong symlinks:

```bash
./scripts/install.sh --force
```

`--force` replaces a symlink that points to a different target. It still leaves real files and folders alone.

**You moved the clone**

`cd` into the new clone path and run `./scripts/install.sh --force`.

## Update

```bash
cd agent-harness
git pull
./scripts/install.sh
```

`git pull` updates skill files in place, because the installed skills are links to this clone. Run install again so any new skill names get linked.

Then open a new agent session.

## Daily workflow

For a small change that fits in one commit, just do the change.

For a non-trivial feature:

```text
create-plan → review → implement-plan-phase → review → commit → next phase
```

- **`create-plan`**: explores the repo, drafts a Spec with Given/When/Then, proposes vertical-slice phases, and writes the plan only after you approve it.
- **`implement-plan-phase`**: implements one phase, runs checks, updates the plan, and stops. It never commits on its own.
- **`commit`**: Conventional Commits, only when you ask. It pushes only when you ask.
- **`create-pull-request`**: opens or updates a pull request when you ask.

How to start a skill:

| Agent | Example |
|-------|---------|
| Claude Code | `/create-plan` |
| Cursor | `/create-plan` |
| Codex | `/skills`, or `$create-plan` |

Other skills: `grill-me`, `tdd`, `add-tests`, `run-checks`, `review-pr`, `log-session`, `debugging`, `security-audit`, `make-migration`, `new-endpoint`, `new-django-app`, `new-django-project`, `create-doc`.

Convention index: [`docs/README.md`](docs/README.md). Full rules: [`AGENTS.md`](AGENTS.md).

The harness never commits, pushes, merges, or deploys on its own.

## Supported agents

| Agent | How it finds the harness |
|-------|--------------------------|
| Claude Code | `CLAUDE.md` → `AGENTS.md`, skills in `.claude/skills` and `~/.claude/skills` |
| Cursor | `AGENTS.md`, skills in `.cursor/skills`, `.agents/skills`, and `~/.cursor/skills` |
| Codex | `AGENTS.md`, skills in `.agents/skills` and `~/.agents/skills` |

OpenCode adapters stay in the repo as optional extras: `.opencode/skills`, agents, and the safety plugin.

## Check the repository

From this clone:

```bash
make verify
```

This checks the layout, docs, skill names, safety hooks, and a temporary install. It does not change your real home directory.

## Safety model

Hooks and plugins block naive `export`, env dumps, and some `.env` reads. Claude Code also denies Read of `.env` files through `permissions.deny` in `.claude/settings.json`.

| Agent | Mechanism |
|-------|-----------|
| Claude Code | `.claude/settings.json` PreToolUse guard and `permissions.deny` |
| Cursor | `.cursor/hooks.json` and `.cursor/hooks/block-env-dump.sh` |
| OpenCode | `.opencode/plugins/block-env-dump.ts` |

These are guardrails. They are easy to bypass. Do not treat them as secret protection.

## Layout

```text
AGENTS.md                 agent rules; CLAUDE.md points here
docs/                     convention docs
.agents/skills/           shared skills
.agents/plans/            Spec-Driven plans
.agents/sessions/         local session logs, gitignored
.claude/skills            link to .agents/skills
.cursor/skills            link to .agents/skills
.opencode/skills          link to .agents/skills
scripts/install.sh        install and --project
scripts/verify.sh         repository checks
```
