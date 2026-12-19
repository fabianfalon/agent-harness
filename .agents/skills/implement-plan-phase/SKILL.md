---
name: implement-plan-phase
description: Implement exactly one phase of an approved plan. Runs tests first, updates plan checkboxes, runs checks, then stops for user review. Never commits automatically.
---

# Implement a plan phase

Implement **only one phase** per invocation. After completing the current phase, **STOP** and wait for the user to review the changes. Never proceed to the next phase without explicit user approval.

**Never commit or push changes automatically.** Only suggest commit messages. The user decides when to commit. Answering something like "commit with 2" means run the `/commit` skill with that message.

## Determining the current phase

The **current phase** is the first phase in the plan that has at least one unchecked (`- [ ]`) to-do item. If all phases are fully checked, inform the user that all phases are complete and do not re-implement.

## Steps

1. Ask the user for the plan path if not already specified. If they did not give it, list `.agents/plans/` and ask.
2. Identify the current phase using the rule above.
3. Set frontmatter `status` to `in_progress` if it is still `draft`.
4. Implement **only** the to-do actions of the current phase:
   - Prefer tests first via the `/tdd` skill.
   - Follow `AGENTS.md` and the docs named in the plan Context.
   - Respect the contracts of the plan. If a contract turns out to be wrong, stop and propose the change before continuing.
5. After implementation:
   - Run `/run-checks`.
   - Run `make contracts` if any import crossed FastAPI DDD layers.
   - Run `/make-migration` if Django models changed.
   - Review the changed code against `AGENTS.md` and the docs named in Context. Use a code-review subagent when the tool has one.
6. Update the plan file (checkboxes + frontmatter + Next step) as described below.
7. **STOP.** Ask the user to review and **suggest 3 alternative commit messages** following `docs/workflow/conventional-commits.md`. Use different plausible types. Make it easy to reply "commit with 2". Then use `/commit` with the chosen message when the user asks.
8. If this was the last phase, set `status: completed` and suggest exporting the conversation next to the plan as `{plan-name}-conversation.md`.

## How to update the plan file

### Frontmatter

Do not add tool, model, or AI attribution. Only update:

```markdown
---
status: in_progress
last_implementation_at: "{ current_date }"
---
```

Use `status: completed` when all phases are done.

- `last_implementation_at`: ISO 8601 RFC 3339 (`YYYY-MM-DDTHH:MM:SSZ`).

Keep existing `name`, `description`, and `created_at`.

### Content

- Check the checkboxes of the current phase that have been completed.
- Under the phase, add a `Notes` list only for decisions or deviations a reviewer must know.
- Update the Next step section to name the following phase, or state that the plan is complete.

## General considerations

- Use `AGENTS.md` and `docs/` for architecture and conventions.
- Never weaken tests or requirements to make a phase pass.
- Never implement work from Notes unless the user explicitly expands scope.
- If the plan is wrong or blocked, stop and explain. Do not silently expand scope.
