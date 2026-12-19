---
name: create-plan
description: Create a Spec-Driven Development plan. Explores the codebase, drafts a spec with Given/When/Then acceptance criteria, proposes vertical-slice phases and public contracts, and writes the plan only after user approval.
---

# Create a plan

Read [`resources/plan-guidelines.md`](resources/plan-guidelines.md) before proposing anything.

Also read `docs/workflow/spec-driven-development.md` for when to use or skip this flow.

1. Ask the user for the task if it was not specified.

2. Explore the codebase. Prefer subagents for wide searches so the main context stays small. If the tool has no subagents, explore directly. Read `AGENTS.md` and the convention docs the task touches. Synthesize file paths, existing contracts, and conventions before proposing anything.

3. Draft the **Spec** section: Goal, acceptance criteria as Given/When/Then, Out of scope, Decisions. Bugs or smells found while exploring go into **Notes**, never into the Spec or Phases as work items unless the user asks to include them.

4. Define task phases. Let the user choose the number of phases as described in the guidelines.

5. Specify the public contracts to be created, modified, or deleted on each phase, as described in the guidelines.

6. Propose the plan to the user for approval. Do not create the plan file until the user has agreed on the contracts and the phases.

7. Save the plan at `.agents/plans/{plan-name}/{plan-name}-plan.md`. Example: `2026_10_21-add_order_cancellation/2026_10_21-add_order_cancellation-plan.md`.

8. Suggest next steps:
   - Do not do anything else.
   - Commit the plan file with `/commit`. Plan-file-only changes are `docs` type.
   - Implement Phase 1 with `/implement-plan-phase` and the plan path.
   - Commit the plan file and then implement Phase 1 only.

If the user asks to commit and implement, commit the plan file first, then implement **only Phase 1**. Never implement all phases at once.

## Frontmatter

The plan file contains this frontmatter only. Do not record the tool, model, or any AI attribution:

```markdown
---
name: "{ plan_name }"
description: "{ plan_description }"
created_at: "{ current_date }"
status: draft
---
```

- `current_date`: ISO 8601 RFC 3339 (`YYYY-MM-DDTHH:MM:SSZ`).
- `status`: `draft` when written; `/implement-plan-phase` updates it to `in_progress` or `completed`.

## Writing

- Always write the plan contents in **English**, even if the conversation with the user is in another language.
- Do not modify production code while planning.
- If the task fits in one small commit, say so and suggest skipping the plan.
