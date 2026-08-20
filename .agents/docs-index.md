# Convention docs index

Harness-side map of engineering conventions. The files themselves live in the playbook and are exposed here via the `.agents/docs` symlink (see `scripts/install.sh` / `PLAYBOOK_DOCS`).

Do not edit this index inside the playbook tree; keep it in the harness repo.

## How docs are wired

| Path in harness | Resolves to |
|-----------------|-------------|
| `.agents/docs` | Local symlink from `make install-symlinks` (gitignored) → playbook `docs/` or `$PLAYBOOK_DOCS` |

Portability tradeoff: cloning this harness on another machine requires the playbook sibling (or `PLAYBOOK_DOCS=... make install-symlinks`).

## Backend

| Topic | Doc |
|-------|-----|
| Django app layout | [`.agents/docs/backend/django-app-structure.md`](docs/backend/django-app-structure.md) |
| FastAPI DDD layers | [`.agents/docs/backend/fastapi-ddd-structure.md`](docs/backend/fastapi-ddd-structure.md) |
| API design | [`.agents/docs/backend/api-design.md`](docs/backend/api-design.md) |

## Testing

| Topic | Doc |
|-------|-----|
| TDD process | [`.agents/docs/testing/tdd-process.md`](docs/testing/tdd-process.md) |
| Pytest conventions | [`.agents/docs/testing/pytest-conventions.md`](docs/testing/pytest-conventions.md) |

## Database

| Topic | Doc |
|-------|-----|
| Naming | [`.agents/docs/database/naming-conventions.md`](docs/database/naming-conventions.md) |
| Migrations | [`.agents/docs/database/migration-conventions.md`](docs/database/migration-conventions.md) |

## Security

| Topic | Doc |
|-------|-----|
| OWASP Top 10 | [`.agents/docs/security/owasp-top10.md`](docs/security/owasp-top10.md) |

## Frontend (reference only)

| Topic | Doc |
|-------|-----|
| Vue practices | [`.agents/docs/frontend/vue-best-practices.md`](docs/frontend/vue-best-practices.md) |
| Vue router guards | [`.agents/docs/frontend/vue-router-guards.md`](docs/frontend/vue-router-guards.md) |

No Vue workflow skills in this harness yet; read these when the target project uses Vue.

## Workflow / docs craft

| Topic | Doc |
|-------|-----|
| Conventional commits | [`.agents/docs/workflow/conventional-commits.md`](docs/workflow/conventional-commits.md) |
| Documentation standard | [`.agents/docs/documentation-standard.md`](docs/documentation-standard.md) |
