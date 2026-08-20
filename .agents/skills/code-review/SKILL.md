---
name: code-review
description: Perform a read-only engineering review focused on correctness, security, performance, architecture and test coverage.
compatibility: opencode
---
# Code Review

Read-only: never edit, format, commit or push.

Inspect the diff, surrounding code, requirements, tests, error paths, security/authorization, persistence, performance, concurrency, architecture and coverage.

Severity:
- CRITICAL: severe security/data-loss/correctness
- HIGH: important correctness/regression/auth/concurrency/reliability
- MEDIUM: meaningful performance/maintainability/coverage
- LOW: minor actionable concern

Do not report stylistic preferences as defects. Every finding needs severity, location, problem, impact and recommendation.

End with `APPROVE` or `CHANGES_REQUESTED`.
