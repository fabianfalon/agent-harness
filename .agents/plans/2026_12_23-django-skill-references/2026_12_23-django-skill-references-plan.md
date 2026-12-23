---
name: "2026_12_23-django-skill-references"
description: "Move the Django scaffold out of new-django-project into Markdown references and keep the skill short."
created_at: "2026-12-23T08:26:15Z"
status: completed
last_implementation_at: "2026-12-23T08:34:34Z"
---

# Django skill Markdown references

## Spec

### Goal

Keep `new-django-project` usable as a short skill. Store the current scaffold in Markdown references beside the skill so the harness does not contain a real Django project tree.

### Acceptance criteria

- Given the harness clone, When `.agents/skills/new-django-project/SKILL.md` is opened, Then it has fewer than 100 lines and points at `references/`.
- Given a request to scaffold a Django project, When the agent follows the skill, Then it writes the same files as today: backend always, frontend only when requested, and every `<project_name>` placeholder replaced.
- Given a global skill install or `--vendor-skills`, When the skill is installed, Then the Markdown references travel with the skill directory.
- Given `.agents/skills/new-django-project/`, When that directory is listed, Then it contains only `SKILL.md` and `.md` files under `references/`.
- Given the repository, When `make verify` runs, Then it fails if the skill is 100 lines or longer, if a required reference is missing, or if a `.py` file appears under that skill.

### Out of scope

- Extracting the scaffold into real `.py`, `.vue`, or `.ts` template files.
- Removing `.agents/docs-index.md` or rewriting historical plan paths.
- Factory overlap and rewriting the factory or playbook copies of this skill.
- Changing the generated scaffold: versions, Docker, Vue, or the accounts app.
- Adding a generator script or a tarball.

### Decisions

- The scaffold lives in `references/infra.md`, `references/backend.md`, and `references/frontend.md`.
- `SKILL.md` gathers answers, confirms the tree, and tells the agent which reference to read and copy from.
- Generated project behaviour does not change.
- New work starts from `main` on `feat/django-skill-references`. The earlier templates branch stays parked.

### Notes

- On `main`, `new-django-project` is a single 1442-line `SKILL.md`. The scaffold already exists there as fenced Markdown, not as `.py` files.
- Global install and `--vendor-skills` already copy or link the whole skill directory, so Markdown references need no new install logic.
- `create-plan` and `create-pull-request` already keep extra Markdown beside `SKILL.md`.
- PR #5, which extracted real template files, was closed without merge.

## Context

- [`.agents/skills/new-django-project/SKILL.md`](../../../.agents/skills/new-django-project/SKILL.md)
- [`.agents/skills/new-django-app/SKILL.md`](../../../.agents/skills/new-django-app/SKILL.md)
- [`.agents/skills/create-plan/resources/plan-guidelines.md`](../../../.agents/skills/create-plan/resources/plan-guidelines.md)
- [`.agents/skills/create-pull-request/references/pull-request-template.md`](../../../.agents/skills/create-pull-request/references/pull-request-template.md)
- [`scripts/install.sh`](../../../scripts/install.sh)
- [`scripts/verify.sh`](../../../scripts/verify.sh)
- [`docs/backend/django-app-structure.md`](../../../docs/backend/django-app-structure.md)
- [`docs/frontend/vue-best-practices.md`](../../../docs/frontend/vue-best-practices.md)
- [`docs/frontend/vue-router-guards.md`](../../../docs/frontend/vue-router-guards.md)
- [`docs/workflow/spec-driven-development.md`](../../../docs/workflow/spec-driven-development.md)

## Public contracts

| Contract | Change |
|----------|--------|
| `.agents/skills/new-django-project/SKILL.md` | Short skill under 100 lines |
| `.agents/skills/new-django-project/references/*.md` | Current scaffold in Markdown |
| `scripts/verify.sh` | Require a short skill and the references; reject `.py` files in that skill; check `--vendor-skills` copies the references |

## Phases

### Phase 1: Markdown scaffold references

**Description:** Move the current scaffold into Markdown references, rewrite `new-django-project` as a short skill, and make `make verify` check the new layout. A user can still generate the same project, and the skill directory contains no real Django source files.

**Public contracts**

- `.agents/skills/new-django-project/SKILL.md` becomes a short skill
- `.agents/skills/new-django-project/references/infra.md`, `backend.md`, and `frontend.md` hold the scaffold
- `scripts/verify.sh` requires the short skill and those references, rejects `.py` files under the skill, and checks that `--vendor-skills` copies a reference file

- [x] Add failing `make verify` checks for a short `new-django-project` skill, the three Markdown references, no `.py` files under that skill, and `--vendor-skills` copying a reference file.
- [x] Move the current scaffold into `references/infra.md`, `references/backend.md`, and `references/frontend.md`.
- [x] Rewrite `.agents/skills/new-django-project/SKILL.md` under 100 lines so it reads those references and keeps the current generation rules.
- [x] Run `/run-checks` and fix every failure.
- [x] STOP. Present the changes for review and suggest commit messages. Do not start the next phase until the user asks.

**Notes**

- `SKILL.md` is 69 lines. The skill directory contains only `SKILL.md` and the three Markdown references.
- The substitution scan list names `django.env.example` because that file still contains `<project_name>` in `DATABASE_URL`.
- `--vendor-skills` is checked for all three reference files.
- Makefile recipe lines in `references/infra.md` still use tabs. The original `<Project_name>` Makefile comment is unchanged.
- The pre-existing unpaginated `UserListView` in the accounts scaffold was left unchanged.
- This plan has one phase. The parked templates branch and the docs-index stash were left untouched.

## Next step

The plan is complete. Review the Phase 1 changes, then commit only if asked. Optionally export the conversation next to the plan as `2026_12_23-django-skill-references-conversation.md`.
