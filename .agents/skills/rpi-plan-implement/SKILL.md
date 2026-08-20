---
name: rpi-plan-implement
description: Implement exactly one incomplete RPI plan phase, verify, update the plan, suggest commits, and stop. Never auto-commit.
compatibility: opencode
---
# Implement one RPI phase (`rpi-plan-implement`)

> **CRITICAL:** Implement **only one** phase per invocation. After that phase, **STOP**. Never start the next phase without explicit user approval.
>
> **CRITICAL:** Never commit or push automatically. Only suggest commit messages.

## Determine the current phase

The current phase is the first phase in the plan that still has at least one unchecked (`- [ ]`) to-do. If every phase is complete, say so and do not re-implement.

## Steps

1. Ask for the plan path if not given. Read the full plan.
2. Identify the current phase (rule above).
3. Implement **only** that phase's to-dos. Use the `tdd` skill for behavior changes when applicable. Prefer project docs over stub skills.
4. Run verification required by the phase / project (`make verify`, pytest, ruff, etc.). Fix issues belonging to this phase.
5. Update the plan file:
   - Check completed to-dos in the current phase.
   - Refresh frontmatter `implemented_by`, `last_implementation_at`, `has_completed_all_phases`.
   - Set **Next step** to the following incomplete phase (or “all phases complete”).
6. **STOP.** Ask the user to review. Suggest **3 alternative commit messages** (different plausible types, e.g. `feat`, `fix`, `docs` / `chore`). Make it easy to reply “commit with message 1”. Commit only if the user explicitly asks.

If this was the last phase, optionally suggest exporting the conversation next to the plan as `{plan-name}-conversation.md`.

## Frontmatter to add/update on implement

Do not remove existing frontmatter keys. Add or update:

```markdown
implemented_by:
  tool: "{ tool }"
  model:
    name: "{ model.name }"
    version: "{ model.version }"
    reasoning_effort: "{ model.reasoning_effort }"

last_implementation_at: "{ ISO8601 timestamp }"
has_completed_all_phases: "{ true | false }"
```

## Hard rules

- Never implement later phases in the same turn.
- If the plan is wrong or blocked, stop and explain; do not silently expand scope.
- Never weaken tests or requirements to force a green phase.
