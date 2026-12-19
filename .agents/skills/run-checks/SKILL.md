---
name: run-checks
description: Run the project's quality checks (format, lint, architecture contracts, tests) and fix what fails. Use before committing, before opening a PR, and at the end of any task.
---

# Run checks

Run quality checks in order. **Stop on first failure**, explain it, and fix the cause.

Adapt to what the **target repository** actually has. Skip steps that do not apply; say what you skipped and why. Do not invent commands the repository cannot run. Prefer commands named in `AGENTS.md` or a Makefile when they exist.

## This harness repo

```bash
make verify
```

## Default sequence (Python projects)

1. **Format** (if ruff is configured):
   ```bash
   ruff format .
   ```
   Prefer formatting only files you touched when the project is large or the user asks to avoid unrelated diffs.
2. **Lint** (if ruff is configured):
   ```bash
   ruff check . --fix
   ```
3. **Architecture contracts** (only if present):
   ```bash
   make contracts
   ```
   If there is no `contracts` target or import-linter config, skip and note it.
4. **Tests** (if pytest is available):
   ```bash
   pytest -x -q
   ```
   Prefer a focused subset when the user is mid-slice and asks for speed; run the broader suite before calling the work done.

For a frontend, also run the project's type-check and test scripts when they exist (`pnpm type-check`, `pnpm test`).

## Report

For each step: pass / fail / skipped. Never claim a check passed unless it was actually run.

On a failure, read the output, fix the cause, and run the step again. Never weaken a check, add an ignore, or skip a test to make it pass. After 3 failed attempts at the same failure, stop and report.
