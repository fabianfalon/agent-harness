---
name: new-django-project
description: Scaffold a new Django project: Django LTS backend, optional Vue 3 + Vuetify + Pinia frontend, Docker Compose in infra/ and a root Makefile.
---

Scaffold a new Django project from the Markdown references in this skill directory.

The scaffold lives in `references/` next to this file. Read those files and write the listed project files. Do not rewrite the scaffold from memory.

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

1. Read `references/infra.md` and write the Makefile and `infra/` files.
2. Read `references/backend.md` and write the backend files, including `apps/accounts`.
3. If frontend was requested, read `references/frontend.md` and write the frontend files.
4. If frontend was declined, omit the Compose `web` service and `node_modules` volume.
5. Before writing, replace every `<project_name>` with the real name. Scan `Makefile`, Compose files, `.env.example` files, `django.env.example`, `frontend/index.html`, and `frontend/package.json`.
6. Keep Makefile indentation as tabs.
7. Make `backend/entrypoint.sh` executable.
8. If an extra app was requested, apply `/new-django-app` and add it to `INSTALLED_APPS` and `config/urls.py`.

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

- Keep the versions and pins from the references. Do not introduce ranges, axios, or a different package manager.
- `AUTH_USER_MODEL = "accounts.User"` stays in `config/settings.py`.
- Secrets come from environment files, never from committed defaults that look real.
- No generated file may still contain the literal `<project_name>`.
