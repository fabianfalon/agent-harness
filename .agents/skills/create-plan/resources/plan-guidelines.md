# Plan guidelines

How a plan is shaped for this harness stack (Django, FastAPI, Vue, PostgreSQL). Write plan contents in **English**.

## Amount of phases

Let the user choose the number of phases, and suggest the tasks that sit in each option:

- Minimum (1).
- Intermediate (2-3).
- Very granular (more than 3).

## Spec section

Every plan includes a Spec before Phases. Keep it short and reviewable.

### Goal

1-3 sentences summarizing what success looks like.

### Acceptance criteria

Use Given/When/Then. Each criterion should be testable.

```markdown
- Given an authenticated user who owns order 42, When they POST /api/orders/42/cancel/, Then the order status becomes cancelled and a 200 is returned.
- Given an authenticated user who does not own order 42, When they POST /api/orders/42/cancel/, Then a 404 is returned.
```

### Out of scope

Explicit list of what this plan will **not** do. Prevents scope creep during implementation.

### Decisions

Architectural or product decisions already agreed, or proposed for approval. Link to relevant docs under `docs/` when applicable.

### Notes (optional)

Bugs, tech debt, or discoveries found while exploring. **Never** promote these into Spec or Phases unless the user asks. Notes are informational only.

## Public contracts

Specify the public contracts to be created, modified, or deleted on each phase.

Ask for the contracts to be considered. If the user does not provide them, suggest based on the task and exploration.

Types of public contracts for this stack (omit any type with no changes):

- **HTTP API**: endpoints (method + path), request/response shapes, status codes. Follow `docs/backend/api-design.md`.
- **Use cases / application services**: class or function names and method signatures (FastAPI DDD use cases in `src/application/`, or Django view/service boundaries).
- **Domain models / DB schemas**: Django models or tables/columns; note migrations. Follow `docs/database/naming-conventions.md`.
- **Pinia stores / frontend contracts**: store actions, key component props/emits, routes and `meta` guards. Follow `docs/frontend/`.
- **Celery tasks** (when relevant): task names and payload shapes.
- **Test suites**: test modules and the behaviour cases inside each (not implementation details). Follow `docs/testing/pytest-conventions.md`.
- **User-facing copy**: UI strings, emails, error messages shown to end users.

## Plan sections

The plan should contain:

- Spec (Goal, Acceptance criteria, Out of scope, Decisions, Notes if any)
- Context
- Phases (each phase is a vertical slice)
  - Description
  - Public contracts for this phase
  - To-do actions (checkbox list)
- Next step

## Considerations for each section

### Context

- List important files, folders, and code to consider.
- Link paths so the user can open them easily.
- Read `AGENTS.md` and the relevant docs it maps; mention which documentation files apply.

### Phases

- Use **vertical slices**. Span UI, backend, and database in a single phase when the feature needs all of them. Do not split by technical layer.
  - Incorrect: endpoint in Phase 1, use case in Phase 2.
  - Incorrect: Vue form in Phase 1, API it calls in Phase 2.
  - Correct: happy path end-to-end in Phase 1; validation and edge cases in later phases.
- Each phase must be independently reviewable and mergeable: tests pass, build stays green.
- Prioritize early feedback. Phase 1 should produce something the user can see, interact with, or run.
- Do not mix unrelated responsibilities (for example adding dependencies in the same phase as the first use case) unless the dependency is required for that slice.
- Each phase must end with these tasks, in this order:
  1. Implement tests first (follow the `/tdd` skill and `docs/testing/`).
  2. Implement the production code for this phase only.
  3. Run `/run-checks`. Also run `make contracts` if imports crossed DDD layers, and `/make-migration` if Django models changed.
  4. Review the changed code against `AGENTS.md` and the docs named in Context.
  5. STOP. Present the changes for review and suggest commit messages. Do not proceed to the next phase until the user explicitly asks.

### Next step

- One sentence: which phase should be completed next (or that the plan is ready to implement).

## Logical reasoning

- Use `AGENTS.md` and `docs/` while proposing contracts, tests, and structure.
- Prefer asking the user when offering phase-count or contract alternatives.

## Writing

- Plan contents always in English.
- Avoid the em dash for clarifications; use `-` or `:`.
- Do not create the plan file until the user has agreed on phases and key contracts.
- Prefer existing project patterns over new abstractions.
- Never weaken requirements to make a plan easier.
