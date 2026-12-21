---
name: new-django-project
description: Scaffold a new Django project: Django LTS backend, optional Vue 3 + Vuetify + Pinia frontend, Docker Compose in infra/ and a root Makefile.
---

Scaffold a new Django project from the templates in this skill directory.

Templates live in `templates/` next to this file. Copy those files; do not rewrite the scaffold from memory.

## Step 1 — Gather information

Ask the user:
- **Base directory** — absolute path where the project folder will be created; default is the current working directory
- **Project name** (snake_case, e.g. `inventory_service`) — files go under `<base_dir>/<project_name>/`
- **First domain app** — first bounded context beyond `accounts` (e.g. `orders`); optional
- **Include frontend?** — yes/no; default is yes. If yes, generate the Vue 3 + Vuetify + Pinia skeleton under `frontend/`

`apps/accounts` is always generated with a custom User model. Django requires `AUTH_USER_MODEL` before the first migration.

## Step 2 — Confirm structure

Show this tree (omit `frontend/` if the user declined a frontend) and ask "Should I generate this now?"

```
<project_name>/
├── Makefile
├── infra/          aliases.mk, docker-compose.yaml, .env.example
├── backend/        Django 5.2 LTS, apps/accounts, config/, pytest, ruff
└── frontend/       Vue 3 + Vuetify + Pinia (only if requested)
```

## Step 3 — Generate all files

1. Read `docs/backend/django-app-structure.md` before writing Django apps.
2. If frontend was requested, read `docs/frontend/vue-best-practices.md` and `docs/frontend/vue-router-guards.md`.
3. Copy every file under `templates/` into `<base_dir>/<project_name>/`, keeping the same relative paths.
4. Skip `templates/frontend/` when frontend was declined.
5. Copy `templates/infra/docker-compose.yaml` when frontend was requested. Copy `templates/infra/docker-compose.backend.yaml` to `infra/docker-compose.yaml` when frontend was declined. Do not leave `docker-compose.backend.yaml` in the generated project.
6. Do not copy `.gitkeep` files; create the empty directories `frontend/src/assets/`, `frontend/src/components/`, `frontend/src/composables/`, and `frontend/public/` when frontend was requested.
7. Before writing, replace every `<project_name>` with the real name. Scan `Makefile`, Compose files, `.env.example` files, `frontend/index.html`, and `frontend/package.json`.
8. Keep Makefile indentation as tabs.
9. Make `backend/entrypoint.sh` executable.
10. If an extra app was requested, apply `/new-django-app` and add it to `INSTALLED_APPS` and `config/urls.py`.

## Step 4 — Show manual steps after generation

Show the backend steps always. Show the frontend steps only if frontend was generated.

```
Manual steps required:

1. cd <base_dir>/<project_name>
2. cp infra/.env.example infra/.env
   cp backend/django.env.example backend/django.env
   # Edit backend/django.env: set SECRET_KEY at minimum
   [if frontend] cp frontend/.env.example frontend/.env
3. make up-daemon

Local backend tests:
   cd backend && pip install -r requirements-tests.txt && pytest

Local frontend:
   [if frontend] cd frontend && corepack enable && pnpm install && pnpm dev
```

## Rules

- Keep the template versions and pins. Do not introduce ranges, axios, or a different package manager.
- `AUTH_USER_MODEL = "accounts.User"` stays in `config/settings.py`.
- Secrets come from environment files, never from committed defaults that look real.
- No generated file may still contain the literal `<project_name>`.
