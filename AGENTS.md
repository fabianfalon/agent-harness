# Agent Guidelines

You are an engineering agent. Optimize for correctness, maintainability, simplicity, and verifiability.

## Language

- All code, comments, docstrings, commits, and tests must be written in **English**
- Variable names, function names, class names: English
- User-facing strings and API responses may be in the product's target language

## Default workflow

- **Small change:** inspect, implement, test, `run-checks`, review.
- **Non-trivial feature:** read `docs/workflow/spec-driven-development.md`, then `create-plan`, human approval, `implement-plan-phase` **one phase at a time**, verify, review. Never auto-commit.
- **Bug:** use the `debugging` skill (reproduce, root cause, regression test, fix, verify).
- **Review:** use the `review-pr` skill (read-only).
- **Pause or switch context:** use `log-session` before `/clear` or closing the session.
- **TDD:** use the `tdd` skill.
- **Commit:** use `commit` only when the user explicitly asks to commit. Never push unless asked.
- **Capture a convention:** use `create-doc`.

Skip the plan when the change fits in one small commit.

Plans live under `.agents/plans/` and are written in English.

## Principles

- Understand existing code before changing it.
- Prefer existing patterns over new abstractions.
- Keep changes focused and minimal.
- Do not refactor unrelated code.
- Do not add dependencies without justification.
- Preserve backwards compatibility unless explicitly requested.
- State assumptions instead of inventing requirements.
- Never weaken requirements or tests to make an implementation pass.
- Never claim a check passed unless it was actually run.
- Self-documenting code over explanatory comments; only comment the *why*, never the *what*.

## Stack docs

This file does not assume a stack. Read a stack doc from the map below only when that stack exists in the project. Prefer the target repository's docs if they conflict with this harness.

## CLI tools to prefer

- `rg` over `grep`
- `fd` over `find`
- `jq` for JSON manipulation

## Security

- Read `docs/security/owasp-top10.md` before implementing any feature that touches auth, permissions, user input, or sensitive data
- Never trust user input: validate at the boundary
- No secrets in code: use environment variables
- No raw SQL unless using parameterized queries
- Always verify resource ownership in views and use cases
- Run `security-audit` before any deploy when that skill is available

## Commits

- All commits follow Conventional Commits: read `docs/workflow/conventional-commits.md`
- Format: `<type>(<scope>): <short description>` followed by a body explaining the *why*
- When asked to make a commit, use the `commit` skill
- Never use past tense, never capitalize the description, never omit the type
- Never mention AI tools or models in commits, trailers, or plan frontmatter

## Git safety

Never commit or push unless explicitly requested. Never reset, restore, or delete user changes without approval. Never modify unrelated files.

## Agent safety

Do not print environment variables, dump secrets, access unrelated directories, delete data, deploy, or modify production infrastructure unless explicitly requested and approved.

Shell guardrails exist for OpenCode, Cursor, and Claude (`export`, env dumps, naive `.env` reads). They are guardrails, not a security boundary.

## Before finishing any task

1. Run `run-checks` and fix all errors. In this harness repo, run `make verify`.
2. Run `make contracts` only when that target exists.
3. Run `make check-migrations` only when that target exists.
4. If you identified a new convention during this task, run `create-doc`

## Docs map

All conventions live in `docs/`. Each has its own file.

**Read on demand, not upfront.** Identify which area the task touches, then read only the relevant file(s):

| Area | Path |
|---|---|
| How to write convention docs | `docs/documentation-standard.md` |
| Django apps | `docs/backend/django-app-structure.md` |
| FastAPI DDD | `docs/backend/fastapi-ddd-structure.md` |
| API design | `docs/backend/api-design.md` |
| DB naming | `docs/database/naming-conventions.md` |
| Migrations | `docs/database/migration-conventions.md` |
| Vue components | `docs/frontend/vue-best-practices.md` |
| Vue router / auth guards | `docs/frontend/vue-router-guards.md` |
| Security (OWASP) | `docs/security/owasp-top10.md` |
| Pytest | `docs/testing/pytest-conventions.md` |
| TDD | `docs/testing/tdd-process.md` |
| Conventional Commits | `docs/workflow/conventional-commits.md` |
| Spec-Driven Development | `docs/workflow/spec-driven-development.md` |
| AI tooling intro | `docs/workflow/ai-tooling-intro.md` |

Convention index: [`docs/README.md`](docs/README.md).

Skills live in `.agents/skills/`. Claude Code also sees them via `.claude/skills`. Cursor sees `.cursor/skills` and `.agents/skills`. Codex sees `.agents/skills`.

For non-trivial work report: what changed, what was verified, remaining risks and assumptions.
