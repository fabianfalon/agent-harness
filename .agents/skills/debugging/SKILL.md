---
name: debugging
description: Diagnose bugs systematically by reproducing them, finding root cause, adding regression coverage, fixing minimally and verifying.
compatibility: opencode
---
# Debugging

Reproduce → trace → establish root cause → regression test → minimal fix → verify.

Do not start by changing production code.

For Django/PostgreSQL consider transactions, isolation, races, stale ORM state, N+1 queries, indexes and migrations.

For FastAPI consider dependency lifecycle, validation, exception handlers, authentication/authorization and async/sync boundaries.

Final report: root cause, fix, regression coverage, verification.
