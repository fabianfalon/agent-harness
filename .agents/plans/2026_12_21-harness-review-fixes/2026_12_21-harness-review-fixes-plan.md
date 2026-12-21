---
name: "2026_12_21-harness-review-fixes"
description: "Fix the Claude safety hook, add deny rules, stop absolute --project skill links, and make AGENTS.md stack-neutral."
created_at: "2026-12-21T19:55:02Z"
status: completed
last_implementation_at: "2026-12-21T20:09:11Z"
---

# Harness review fixes

## Spec

### Goal

Make the first four review items usable: the safety hook blocks in Claude Code and Cursor, `--project` leaves no machine-local skill links, and a project without Django or FastAPI does not receive commands it cannot run.

### Acceptance criteria

- Given the Claude Code payload `{"tool_name":"Bash","tool_input":{"command":"printenv"}}`, When the safety hook runs, Then it exits 2.
- Given the Cursor payload `{"command":"printenv"}`, When the safety hook runs, Then it exits 2.
- Given `ls` or `export FOO=bar`, When the safety hook runs, Then it exits 0.
- Given Claude Code Read of a `.env` file, When `.claude/settings.json` is loaded, Then a `permissions.deny` rule blocks that Read, and the hook still blocks `cat backend/.env`.
- Given `--project` on an empty directory, When install finishes, Then the project has no absolute symlinks and no duplicated project skill copies.
- Given `--project --vendor-skills`, When install finishes, Then skills are copied into the project and existing files are left unchanged.
- Given a project with no Django or FastAPI files, When `--project` writes `AGENTS.md`, Then that file does not require `make contracts` or `make check-migrations` as if those targets exist.

### Out of scope

- Shrinking `new-django-project` or moving its scaffold to templates.
- Making the factory consume harness skills and docs.
- Removing `.agents/docs-index.md` or rewriting historical plan paths.
- A real sandbox or container boundary. The hook stays a guardrail.

### Decisions

- The hook keeps exit code 2. Cursor and Claude Code both treat that as deny.
- `--project` relies on the global skill install unless `--vendor-skills` is passed.
- Phase 4 does not auto-detect the stack. `AGENTS.md` stays short and tells the agent to read a stack doc only when that stack exists, and to run `make contracts` or `make check-migrations` only when that target exists.
- `--project` still copies the full `docs/` tree.

### Notes

- The current hook reads only `.input.command` and `.command`. A Claude Code payload exits 0 for `printenv`.
- Without `jq`, the current hook exits 127, which both agents treat as a non-blocking hook failure.
- `cat backend/.env`, `grep . .env`, `/usr/bin/printenv`, and `python3 -c "print(os.environ)"` currently pass the hook.
- `--project` writes `.agents/skills` as an absolute symlink to the harness clone.

## Context

- [`.cursor/hooks/block-env-dump.sh`](../../../.cursor/hooks/block-env-dump.sh)
- [`.claude/settings.json`](../../../.claude/settings.json)
- [`.cursor/hooks.json`](../../../.cursor/hooks.json)
- [`scripts/install.sh`](../../../scripts/install.sh)
- [`scripts/verify.sh`](../../../scripts/verify.sh)
- [`AGENTS.md`](../../../AGENTS.md)
- [`README.md`](../../../README.md)
- [`Makefile`](../../../Makefile)
- [`docs/backend/django-app-structure.md`](../../../docs/backend/django-app-structure.md)
- [`docs/backend/fastapi-ddd-structure.md`](../../../docs/backend/fastapi-ddd-structure.md)
- [`docs/frontend/vue-best-practices.md`](../../../docs/frontend/vue-best-practices.md)
- [`docs/workflow/spec-driven-development.md`](../../../docs/workflow/spec-driven-development.md)

## Public contracts

| Contract | Change |
|----------|--------|
| `.cursor/hooks/block-env-dump.sh` stdin JSON and exit codes | modify |
| `.claude/settings.json` hook command and `permissions.deny` | modify |
| `./scripts/install.sh --project` | modify |
| `./scripts/install.sh --project --vendor-skills` | create |
| `AGENTS.md` core rules and docs map | modify |
| `README.md` install and `--project` instructions | modify |
| `scripts/verify.sh` hook and `--project` checks | modify |

## Phases

### Phase 1: Claude and Cursor hook payloads

**Description:** Make the safety hook read Claude Code, Cursor, and legacy payloads, parse them with `python3`, and block `printenv` in both agents. Cover those payloads in `make verify`.

**Public contracts**

- Modify `.cursor/hooks/block-env-dump.sh` to read `.tool_input.command`, `.input.command`, or `.command`.
- Modify `.claude/settings.json` to call `bash "$CLAUDE_PROJECT_DIR/.cursor/hooks/block-env-dump.sh"`.
- Modify `scripts/verify.sh` with Claude and Cursor payload smoke tests.

- [x] Add verify cases first: Claude `printenv` and `cat .env` must exit 2; Cursor `printenv` must exit 2; `ls` and `export FOO=bar` must exit 0.
- [x] Update the hook to parse every known payload with `python3` and keep the current block and allow rules.
- [x] Point the Claude hook at `$CLAUDE_PROJECT_DIR`.
- [x] Run `/run-checks` and fix every failure.
- [x] STOP. Present the changes for review and suggest commit messages. Do not start the next phase until the user asks.

**Notes**

- If `python3` cannot extract a command, the hook still exits 0. That keeps the guardrail fail-open when the interpreter is missing.
- `make verify` also checks that Claude `ls` is allowed.

### Phase 2: Deny rules and wider hook matches

**Description:** Block Claude Code Read of `.env` files with native deny rules, and widen the hook so the obvious bypasses from the review are blocked. Keep the README statement that this is a guardrail.

**Public contracts**

- Modify `.claude/settings.json` to add `permissions.deny` for `Read(./.env)`, `Read(./.env.*)`, `Read(**/.env)`, and `Read(**/.env.*)`.
- Modify `.cursor/hooks/block-env-dump.sh` to block nested `.env` paths, `grep` of `.env`, `/usr/bin/printenv`, and `os.environ` dumps.
- Modify `scripts/verify.sh` for the new blocked commands.
- Modify `README.md` only if the safety section needs the deny-rule note.

- [x] Add verify cases first for `cat backend/.env`, `grep . .env`, `/usr/bin/printenv`, and a Python `os.environ` dump.
- [x] Add the Claude `permissions.deny` rules and widen the hook matches.
- [x] Keep `export FOO=bar` and ordinary commands allowed.
- [x] Run `/run-checks` and fix every failure.
- [x] STOP. Present the changes for review and suggest commit messages. Do not start the next phase until the user asks.

**Notes**

- The `os.environ` match is a literal substring check. A command that only mentions that text can be blocked. That is acceptable for a guardrail.
- README now mentions the Claude `permissions.deny` rules and still says the controls are guardrails.

### Phase 3: Portable `--project` skills

**Description:** Stop writing an absolute skill symlink into the target project. Default `--project` leaves skills to the global install. `--vendor-skills` copies skills into the project without overwriting existing files.

**Public contracts**

- Modify `./scripts/install.sh --project` so it does not create `.agents/skills`, `.claude/skills`, `.cursor/skills`, or `.opencode/skills` links.
- Create `./scripts/install.sh --project <path> --vendor-skills`.
- Modify `Makefile` `install-project` only if it must pass the new flag.
- Modify `scripts/verify.sh` so a default `--project` tree has no absolute symlinks.
- Modify `README.md` so Option B says skills come from the global install, and documents `--vendor-skills`.

- [x] Add verify cases first: default `--project` has no absolute symlinks and no project skill directories; `--vendor-skills` copies `create-plan` and does not overwrite an existing file.
- [x] Change `install.sh` and the README.
- [x] Keep `--project` copying `AGENTS.md`, `CLAUDE.md`, `docs/`, plans, and hooks.
- [x] Run `/run-checks` and fix every failure.
- [x] STOP. Present the changes for review and suggest commit messages. Do not start the next phase until the user asks.

**Notes**

- `--vendor-skills` also writes relative adapter links from `.claude/skills`, `.cursor/skills`, and `.opencode/skills` to `.agents/skills`, so a vendored project can find the copied skills.
- A default `--project` re-run leaves an older absolute `.agents/skills` symlink in place. `--vendor-skills` refuses to copy through that symlink; move it aside first.
- `Makefile` `install-project` still runs the default `--project` path.

### Phase 4: Stack-neutral `AGENTS.md`

**Description:** Keep workflow, principles, git safety, security, and commits in `AGENTS.md`. Move stack commands out of the unconditional path so a project without Django or FastAPI is not told to run missing Make targets.

**Public contracts**

- Modify `AGENTS.md` so stack rules live behind the docs map and commands are conditional.
- Modify `scripts/install.sh --project` only if it must keep skipping an existing `AGENTS.md`.
- Modify `scripts/verify.sh` so a scaffolded empty project `AGENTS.md` does not require `make contracts` or `make check-migrations`.
- Modify `README.md` if the scaffold description names stack commands.

- [x] Add a verify case first: `--project` on an empty directory writes an `AGENTS.md` with no unconditional `make contracts` or `make check-migrations`.
- [x] Rewrite `AGENTS.md` as the neutral core plus the docs map.
- [x] Keep Django, FastAPI, and Vue conventions in the existing docs files.
- [x] Run `/run-checks` and fix every failure.
- [x] STOP. Present the changes for review and suggest commit messages. Do not start the next phase until the user asks.

**Notes**

- Phase 4 does not auto-detect the stack. `AGENTS.md` tells the agent to read a stack doc only when that stack exists.
- `install.sh` already skips an existing `AGENTS.md`, so it did not change.
- README did not name stack commands, so it did not change.
- Django, FastAPI, and Vue conventions stayed in the existing docs files.

## Next step

The plan is complete. Review Phase 4.
