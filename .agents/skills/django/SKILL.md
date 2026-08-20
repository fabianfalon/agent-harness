---
name: django
description: Route to playbook Django conventions under .agents/docs before changing Django code.
compatibility: opencode
---
# Django

Before creating or modifying Django apps, models, views, serializers, or migrations:

1. Read [`.agents/docs/backend/django-app-structure.md`](../../docs/backend/django-app-structure.md).
2. Read [`.agents/docs/database/migration-conventions.md`](../../docs/database/migration-conventions.md) when touching migrations.
3. Prefer the **target repository's** docs if they differ; state the conflict.

## Quick checklist

- One app per bounded domain under `apps/` (unless the project documents otherwise).
- Models are data definitions; keep business logic out of `save()` / `clean()` unless the project already does that.
- Watch N+1, `select_related` / `prefetch_related`, transactions, authz, and migration safety.
- Do not invent architecture from memory when the docs are available.

See also [`.agents/docs-index.md`](../../docs-index.md).
