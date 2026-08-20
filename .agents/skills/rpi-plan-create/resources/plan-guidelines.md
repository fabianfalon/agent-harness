# Plan guidelines

How to shape an RPI plan in this harness. Write plan contents in **English**.

## Amount of phases

Offer the user a choice before writing the plan file:

- **Minimum** (1 phase): small, well-scoped change.
- **Intermediate** (2–4 phases): default for most features.
- **Granular** (5+ phases): large or high-risk work that needs frequent review.

Suggest which tasks sit in each option; let the user pick.

## Public contracts

Ask which public contracts matter. If the user does not specify, propose them from the task.

Consider only contract types that actually change:

- Application/service APIs and method signatures
- HTTP/API request and response shapes
- Domain events and their attributes
- Test suites and named cases
- Database schemas / tables / migrations
- User-visible copy (UI, emails, CLI messages)

Skip contract types with no changes.

## Required plan sections

1. **Goal** — 1–3 sentences.
2. **Context** — important files/folders with links; cite `AGENTS.md` and relevant docs.
3. **Constraints** — hard limits and non-goals.
4. **Acceptance criteria** — observable done-ness for the whole plan.
5. **Public contracts** — table or list of expected contract changes (optional if tiny).
6. **Phases** — vertical slices only (see below).
7. **Risks** / **Open questions** — as needed.
8. **Next step** — one sentence: which phase to implement next.

## Vertical slices

Each phase is an end-to-end slice that leaves the repo verifiable (tests/checks green for what it touches). Prefer early feedback: phase 1 should produce something reviewable.

Incorrect:

- Phase 1 = controllers only; phase 2 = services they call.
- Phase 1 = UI handler; phase 2 = backend endpoint it needs.

Correct:

- Phase 1 = happy path across the layers it needs, with tests.
- Later phases = edge cases, hardening, extra behaviors.

Each phase must include:

- Short description
- Checkbox to-do list

And must end with these two to-dos, in order:

1. Verify with the project's checks (`make verify`, pytest, ruff, etc. as applicable). Fix issues if any.
2. STOP. Present changes for review and suggest commit messages. Do NOT start the next phase until the user explicitly asks.

## Plan file location

```text
.agents/plans/{plan-name}/{plan-name}-plan.md
```

Example: `.agents/plans/2026_08_20-add-retry-policy/2026_08_20-add-retry-policy-plan.md`.

Prefer a dated semantic folder name: `YYYY_MM_DD-short_snake_name`.

## Frontmatter

```markdown
---
name: "{ plan_name }"
description: "{ plan_description }"
created_at: "{ ISO8601 timestamp }"

created_by:
  tool: "{ tool }"
  model:
    name: "{ model.name }"
    version: "{ model.version }"
    reasoning_effort: "{ model.reasoning_effort }"
---
```

## Rules while planning

- Do not modify production code.
- Do not create the plan file until the user has agreed on phases (and key contracts when relevant).
- Prefer existing project patterns over new abstractions.
- Never weaken requirements to make a plan “easier”.
