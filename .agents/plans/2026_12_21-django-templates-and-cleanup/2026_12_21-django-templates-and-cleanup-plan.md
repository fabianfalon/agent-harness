---
name: "2026_12_21-django-templates-and-cleanup"
description: "Move the Django scaffold out of new-django-project and remove leftover compatibility files and machine paths."
created_at: "2026-12-21T20:15:04Z"
status: in_progress
last_implementation_at: "2026-12-21T20:17:16Z"
---

# Django templates and harness cleanup

## Spec

### Goal

Keep `new-django-project` usable as a short skill that copies templates from its own directory. Remove the compatibility docs index and machine-local paths from the public harness.

### Acceptance criteria

- Given the harness clone, When `.agents/skills/new-django-project/SKILL.md` is opened, Then it has fewer than 100 lines and points at templates inside that skill directory.
- Given a request to scaffold a Django project, When the agent follows the skill, Then it writes the same files as today: backend always, frontend only when requested, and every `<project_name>` placeholder replaced.
- Given a global skill install or `--vendor-skills`, When the skill is installed, Then the templates travel with the skill directory.
- Given `./scripts/install.sh --project`, When install finishes, Then the project does not receive `.agents/docs-index.md`.
- Given the repository, When `make verify` runs, Then it fails if `docs-index` reappears, if `new-django-project/SKILL.md` is 100 lines or longer, or if a tracked file contains `/Users/`.

### Out of scope

- Factory overlap and making factory consume harness skills.
- Rewriting the factory or playbook copies of `new-django-project`.
- Changing the generated scaffold: versions, Docker, Vue, or the accounts app.
- Rewriting the August 2026 historical plans, unless a `/Users/` path appears there.
- Adding a generator script.

### Decisions

- Templates live in `.agents/skills/new-django-project/templates/` so the global directory symlink and `--vendor-skills` include them.
- The skill stays instructional: copy templates, substitute `<project_name>`, omit frontend files when declined, and use `new-django-app` for an extra app.
- Generated project behaviour does not change.
- `.agents/docs-index.md` is deleted. The public convention index stays `docs/README.md`.
- The unify-harness plan replaces the two `/Users/fabianfalon/...` paths with portable descriptions. August plans stay as history.

### Notes

- `new-django-project/SKILL.md` is 1442 lines and is the only file in that skill directory. Every other skill is under 100 lines.
- Global install and `--vendor-skills` already copy or link the whole skill directory, so templates inside the skill need no new install logic.
- `.agents/docs-index.md` is copied by `--project` and required by `verify.sh`. README, AGENTS.md, docs, and skills do not mention it.
- The only tracked `/Users/` paths are in `.agents/plans/2026_12_19-unify-harness/2026_12_19-unify-harness-plan.md`.

## Context

- [`.agents/skills/new-django-project/SKILL.md`](../../../.agents/skills/new-django-project/SKILL.md)
- [`.agents/skills/new-django-app/SKILL.md`](../../../.agents/skills/new-django-app/SKILL.md)
- [`scripts/install.sh`](../../../scripts/install.sh)
- [`scripts/verify.sh`](../../../scripts/verify.sh)
- [`.agents/docs-index.md`](../../../.agents/docs-index.md)
- [`docs/README.md`](../../../docs/README.md)
- [`docs/backend/django-app-structure.md`](../../../docs/backend/django-app-structure.md)
- [`docs/frontend/vue-best-practices.md`](../../../docs/frontend/vue-best-practices.md)
- [`docs/frontend/vue-router-guards.md`](../../../docs/frontend/vue-router-guards.md)
- [`.agents/plans/2026_12_19-unify-harness/2026_12_19-unify-harness-plan.md`](../2026_12_19-unify-harness/2026_12_19-unify-harness-plan.md)
- [`docs/workflow/spec-driven-development.md`](../../../docs/workflow/spec-driven-development.md)

## Public contracts

| Contract | Change |
|----------|--------|
| `.agents/skills/new-django-project/SKILL.md` | Short skill under 100 lines |
| `.agents/skills/new-django-project/templates/` | Current scaffold files |
| `scripts/install.sh --project` | Stop copying `.agents/docs-index.md` |
| `scripts/verify.sh` | Require a short skill and templates; reject `docs-index` and `/Users/` |
| `.agents/docs-index.md` | Delete |
| Unify-harness plan | Remove machine-absolute paths |

## Phases

### Phase 1: Django project templates

**Description:** Extract the current scaffold into templates beside the skill, rewrite `new-django-project` as a short skill, and make `make verify` check the new layout. A user can still generate the same project.

**Public contracts**

- `.agents/skills/new-django-project/SKILL.md` becomes a short skill
- `.agents/skills/new-django-project/templates/` holds the scaffold
- `scripts/verify.sh` requires the short skill, key templates, and a `--vendor-skills` copy of those templates

- [x] Add failing `make verify` checks for a short `new-django-project` skill, required templates, and `--vendor-skills` copying those templates.
- [x] Extract the current scaffold into `.agents/skills/new-django-project/templates/`, including a backend-only Compose file for projects without a frontend.
- [x] Rewrite `.agents/skills/new-django-project/SKILL.md` under 100 lines so it copies those templates and keeps the current generation rules.
- [x] Run `/run-checks` and fix every failure.
- [x] STOP. Present the changes for review and suggest commit messages. Do not start the next phase until the user asks.

**Notes**

- `SKILL.md` is 71 lines. Templates live beside the skill so the global directory symlink and `--vendor-skills` include them.
- Empty frontend directories are kept with `.gitkeep` in the skill. The skill tells the agent not to copy those files and to create the directories instead.
- The Makefile comment placeholder changed from `<Project_name>` to `<project_name>` so substitution covers that line.
- `.gitignore` un-ignores this plan directory. Phase 2 has not started.

### Phase 2: Compatibility cleanup

**Description:** Remove `.agents/docs-index.md` from the repo, installer, and verify checks, and replace machine-absolute paths in the committed unify-harness plan.

**Public contracts**

- `.agents/docs-index.md` is deleted
- `scripts/install.sh --project` no longer copies that file
- `scripts/verify.sh` rejects `docs-index` and `/Users/` in tracked files
- Unify-harness plan paths become portable descriptions

- [ ] Add failing `make verify` checks that `.agents/docs-index.md` is absent, `--project` does not copy it, and tracked files contain no `/Users/` paths.
- [ ] Delete `.agents/docs-index.md` and stop copying it from `scripts/install.sh`.
- [ ] Replace the `/Users/fabianfalon/...` paths in the unify-harness plan with portable descriptions.
- [ ] Run `/run-checks` and fix every failure.
- [ ] STOP. Present the changes for review and suggest commit messages. Do not start the next phase until the user asks.

## Next step

Review Phase 1. Implement **Phase 2** only after that review.
