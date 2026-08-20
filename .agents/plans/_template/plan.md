---
name: "{plan_name}"
description: "{one-line description}"
created_at: "{YYYY-MM-DDTHH:MM:SSZ}"

created_by:
  tool: "{Cursor|Claude Code|OpenCode|...}"
  model:
    name: "{model}"
    version: "{version}"
    reasoning_effort: "{low|medium|high}"
---

# {Title}

## Goal

{1–3 sentences}

## Context

- Relevant paths and docs (link them)

## Constraints

- {hard limits / non-goals}

## Acceptance criteria

- [ ] {observable outcome}

## Public contracts

| Contract | Change |
|----------|--------|
| {name} | {create/modify/delete} |

## Phases

### Phase 1 — {short name}

**Description:** {vertical slice}

- [ ] {action}
- [ ] Verify with the project's checks. Fix issues if any.
- [ ] STOP. Present changes for review and suggest commit messages. Do NOT proceed to the next phase until the user explicitly asks.

### Phase 2 — {short name}

**Description:** {vertical slice}

- [ ] {action}
- [ ] Verify with the project's checks. Fix issues if any.
- [ ] STOP. Present changes for review and suggest commit messages. Do NOT proceed to the next phase until the user explicitly asks.

## Risks

- {risk}

## Open questions

- {question}

## Next step

Implement **Phase 1** after plan approval.
