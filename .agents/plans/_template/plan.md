---
name: "{plan_name}"
description: "{one-line description}"
created_at: "{YYYY-MM-DDTHH:MM:SSZ}"
status: draft
---

# {Title}

## Spec

### Goal

{1-3 sentences}

### Acceptance criteria

- Given {context}, When {action}, Then {observable result}.

### Out of scope

- {what this plan will not do}

### Decisions

- {agreed or proposed decision}

### Notes

- {optional: bugs or discoveries found while exploring; not work items unless asked}

## Context

- Relevant paths and docs (link them)

## Public contracts

| Contract | Change |
|----------|--------|
| {name} | {create/modify/delete} |

## Phases

### Phase 1: {short name}

**Description:** {vertical slice}

**Public contracts**

- {contracts this phase creates, changes, or deletes}

- [ ] {action}
- [ ] Run `/run-checks` and fix every failure.
- [ ] STOP. Present the changes for review and suggest commit messages. Do not start the next phase until the user asks.

### Phase 2: {short name}

**Description:** {vertical slice}

**Public contracts**

- {contracts this phase creates, changes, or deletes}

- [ ] {action}
- [ ] Run `/run-checks` and fix every failure.
- [ ] STOP. Present the changes for review and suggest commit messages. Do not start the next phase until the user asks.

## Next step

Implement **Phase 1** after plan approval.
