---
name: rpi-plan-create
description: Research a non-trivial task and create a reviewable vertical-slice plan under .agents/plans/. Do not implement.
compatibility: opencode
---
# Research → Plan (`rpi-plan-create`)

Create a reviewable implementation plan. **Do not modify production code.** Research is part of this skill (there is no separate `rpi-research` skill).

Read [`resources/plan-guidelines.md`](resources/plan-guidelines.md) before proposing anything.

## Steps

1. **Clarify the task** if the user did not specify it.
2. **Research / explore** the codebase (structure, similar features, tests, configs, contracts, persistence, integrations). Prefer delegating broad exploration to subagents when the tool allows; synthesize results yourself. Identify constraints, assumptions, edge cases, and regression risks.
3. **Propose phase granularity** (minimum / intermediate / granular) and the public contracts in scope. Wait for user agreement before writing the plan file.
4. **Write the plan** only after approval, at:
   `.agents/plans/{plan-name}/{plan-name}-plan.md`
   Follow the required sections in the guidelines. Each phase is a vertical slice ending with verify + STOP to-dos.
5. **Stop.** Present the plan path and ask what to do next:
   - Leave it for later
   - Implement phase 1 only via `rpi-plan-implement`
   - Commit the plan file (only if the user explicitly asks to commit)

## Hard rules

- Never start implementing while planning.
- Never implement all phases at once after planning; phase 1 only if the user asks to implement immediately.
- Never commit or push automatically.
- If the task is trivial, say so and suggest skipping RPI instead of forcing a plan.
