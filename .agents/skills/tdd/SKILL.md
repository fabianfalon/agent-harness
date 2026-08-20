---
name: tdd
description: Drive Python feature development with TDD (red → green → refactor), one behavior at a time. Links to playbook testing docs.
compatibility: opencode
---
# TDD: Red → Green → Refactor

Drive the implementation one behavior at a time. No production code before a failing test exists.

## Before starting

1. Read [`.agents/docs/testing/tdd-process.md`](../../docs/testing/tdd-process.md).
2. Read [`.agents/docs/testing/pytest-conventions.md`](../../docs/testing/pytest-conventions.md).
3. Prefer the **target repository's** testing docs if they conflict; state the conflict.
4. Ask the user: **what is the first behavior to implement?**
   - If given a full feature, break it into the smallest independently testable unit and confirm before proceeding.
   - One behavior = one test.
5. Identify framework context (adapt to the target repo if layout differs):
   - **Django:** module in `apps/<name>/`, tests in `apps/<name>/tests/`
   - **FastAPI:** module in `src/`, tests in `tests/`

## The cycle

### RED — Write a failing test

Write one test that describes the next behavior. Run it and confirm it fails:

```bash
pytest <test_path>::<TestClass>::<test_name> -v
```

If it passes with no production code, the test asserts nothing useful — rewrite it.

### GREEN — Write the minimum code to pass

Run the same focused test again. Fix production code only — never weaken the test to make it pass.

### REFACTOR — Clean up without changing behavior

Only refactor once green. After refactor, run the relevant suite:

```bash
# Django (example)
pytest apps/<name>/tests/ -v

# FastAPI (example)
pytest tests/ -v
```

All tests must remain green.

## Repeat

After each passing cycle, ask: **what is the next behavior?**

- If there is one → return to RED.
- If the feature is complete → run the `run-checks` skill before finishing.
