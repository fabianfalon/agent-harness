---
name: run-checks
description: Run project quality checks (ruff, optional architecture contracts, pytest). Stop on first failure. Use before commit or PR.
compatibility: opencode
---
# Run checks

Run quality checks in order. **Stop on first failure**, explain it, and suggest a fix.

Adapt to what the **target repository** actually has. Skip steps that do not apply; say what you skipped and why.

## Default sequence (Python projects)

1. **Lint** (if ruff is configured):
   ```bash
   ruff check . --fix
   ```
2. **Format** (if ruff is configured):
   ```bash
   ruff format .
   ```
   Prefer formatting only files you touched when the project is large or the user asks to avoid unrelated diffs.
3. **Architecture contracts** (only if present):
   ```bash
   make contracts
   ```
   If there is no `contracts` target / import-linter config, skip and note it.
4. **Tests** (if pytest is available):
   ```bash
   pytest -x -q
   ```
   Prefer a focused subset when the user is mid-slice and asks for speed; run the broader suite before calling the work done.

## This harness repo

```bash
make verify
```

## Report

For each step: pass / fail / skipped. Never claim a check passed unless it was actually run.
