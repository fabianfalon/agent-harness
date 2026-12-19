---
name: tdd
description: Drive Python feature development using TDD (Red, Green, Refactor). Use when implementing a new function, class, or service from scratch, one behavior at a time.
---

# TDD: Red → Green → Refactor

Drive the implementation one behavior at a time. No production code before a failing test exists.

## Before starting

1. Read `docs/testing/tdd-process.md` for the cycle rules, philosophy, and what makes a good test.
2. Read `docs/testing/pytest-conventions.md` for project-specific test conventions.
3. Prefer the **target repository's** testing docs if they conflict; state the conflict.
4. Ask the user: **what is the first behavior to implement?**
   - If given a full feature description, break it into the smallest independently testable unit and confirm before proceeding.
   - One behavior = one test.
5. Identify the framework context:
   - **Django**: module lives in `apps/<name>/`, tests in `apps/<name>/tests/`
   - **FastAPI**: module lives in `src/`, tests in `tests/`

## The cycle

### RED: Write a failing test

Write one test that describes the next behavior. Run it and confirm it fails:

```bash
pytest <test_path>::<TestClass>::<test_name> -v
```

If it passes with no production code, the test asserts nothing useful. Rewrite it.

### GREEN: Write the minimum code to pass

Run the test again:

```bash
pytest <test_path>::<TestClass>::<test_name> -v
```

If it does not pass, fix the production code. Never modify the test to make it pass.

### REFACTOR: Clean up without changing behavior

Only refactor once green. After every refactor step, run the full test suite:

```bash
# Django
pytest apps/<name>/tests/ -v

# FastAPI
pytest tests/ -v
```

All tests must remain green.

## Repeat

After each passing cycle, ask the user: **what is the next behavior?**

- If there is one, return to RED.
- If the feature is complete, run `/run-checks` before finishing.
