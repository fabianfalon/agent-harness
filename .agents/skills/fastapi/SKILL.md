---
name: fastapi
description: Route to playbook FastAPI DDD and API design docs under .agents/docs before changing FastAPI code.
compatibility: opencode
---
# FastAPI

Before creating or modifying FastAPI endpoints, schemas, use cases, or repositories:

1. Read [`.agents/docs/backend/fastapi-ddd-structure.md`](../../docs/backend/fastapi-ddd-structure.md).
2. Read [`.agents/docs/backend/api-design.md`](../../docs/backend/api-design.md).
3. Prefer the **target repository's** docs if they differ; state the conflict.

## Quick checklist

- Respect documented layer boundaries (`api` → `application` → `domain` / `infrastructure` as the project defines).
- Keep endpoints thin: validate with schemas, delegate to use cases.
- Be deliberate about async/sync boundaries and authz.
- Test success, validation failures, authorization failures, and error paths.

See also [`.agents/docs-index.md`](../../docs-index.md).
