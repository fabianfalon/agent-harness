---
name: python-quality
description: Route to playbook Python, pytest, and backend quality conventions under .agents/docs.
compatibility: opencode
---
# Python quality

Follow the target repo's tooling first (ruff, mypy, pytest, pre-commit). Then read playbook docs when relevant:

1. [`.agents/docs/testing/pytest-conventions.md`](../../docs/testing/pytest-conventions.md)
2. [`.agents/docs/testing/tdd-process.md`](../../docs/testing/tdd-process.md)
3. Backend docs via the `django` / `fastapi` skills as needed.

## Quick checklist

- Prefer clear names, cohesive functions, useful typing, explicit dependencies.
- Avoid premature abstractions, hidden global state, and unnecessary dependencies.
- Prefer behavioral tests; avoid excessive mocking.
- Never reformat unrelated files.
- For this harness repo, run `make verify`.

See also [`.agents/docs-index.md`](../../docs-index.md).
