---
name: debugging
description: Diagnose bugs systematically by reproducing them, finding root cause, adding regression coverage, fixing minimally, and verifying.
---

# Debugging

Reproduce → trace → establish root cause → regression test → minimal fix → verify.

Do not start by changing production code.

1. Reproduce the bug. Capture the command, request, or steps, and the actual vs expected result.
2. Trace the failing path. Read the surrounding code, logs, and tests.
3. Establish the root cause. Do not patch a symptom.
4. Add a regression test that fails for this bug.
5. Apply the smallest correct fix.
6. Re-run the regression test and `/run-checks`.

For Django/PostgreSQL consider transactions, isolation, races, stale ORM state, N+1 queries, indexes, and migrations.

For FastAPI consider dependency lifecycle, validation, exception handlers, authentication/authorization, and async/sync boundaries.

Final report: root cause, fix, regression coverage, verification.
