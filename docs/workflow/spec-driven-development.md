# Spec-Driven Development

## Convention

Non-trivial features follow a lightweight Spec-Driven flow: agree a short spec and phased plan before coding, then implement **one vertical-slice phase at a time** with human review between phases.

Flow:

```
create-plan → review → implement-plan-phase → review → commit → next phase
```

- **`create-plan`**: explores the codebase, drafts Spec + phases + public contracts, writes the plan only after approval to `.agents/plans/YYYY_MM_DD-slug/YYYY_MM_DD-slug-plan.md`.
- **`implement-plan-phase`**: implements the first phase with unchecked tasks (tests first), runs `run-checks` and a review, updates checkboxes, stops, and suggests commit messages. Never auto-commits.

Plans are written in English. Spec lives inside the plan file (Given/When/Then, out of scope, decisions). There is no separate OpenSpec store in this harness.

## Why

- Forces shared understanding of behaviour and boundaries before code lands.
- Vertical slices stay reviewable and mergeable on their own.
- Keeps the workflow inside this versioned harness instead of an external framework.
- Avoids AI attribution in plans and commits: authorship stays with the team member.

## When to skip the plan

Skip `create-plan` when:

- The change fits in one small commit, or
- Writing the spec would take longer than doing the change.

## Good example

```
create-plan add order cancellation for the owner

# After approval, plan exists under .agents/plans/...
implement-plan-phase .agents/plans/2026_10_21-add_order_cancellation/2026_10_21-add_order_cancellation-plan.md

# Review diff, then commit when asked.
```

Each phase ends with green checks and a human decision to commit before the next phase starts.

## Bad example

- Implementing all phases in one shot without stopping.
- Splitting work by layer (models → API → UI) instead of vertical slices.
- Putting discovered bugs into the Spec without asking the user.
- Auto-committing or adding `Co-Authored-By` / model metadata.

## Related

- `.agents/skills/create-plan/`
- `.agents/skills/implement-plan-phase/`
- `docs/workflow/conventional-commits.md`
- `AGENTS.md` (docs map and finishing checklist)
