# Backend scaffold

Write these files under `backend/`.
`apps/accounts` is always generated.
If an extra app was requested, apply `/new-django-app`.
Before writing, replace every `<project_name>` with the real project name.
Read `docs/backend/django-app-structure.md` before writing Django apps.

### `backend/requirements.txt`

```
Django==5.2.6
djangorestframework==3.16.0
django-environ==0.11.2
django-filter==24.3
psycopg[binary]==3.2.4
gunicorn==23.0.0
```

### `backend/requirements-tests.txt`

```
-r requirements.txt
pytest==8.3.5
pytest-django==4.9.0
factory-boy==3.3.1
```

### `backend/manage.py`

```python
#!/usr/bin/env python
import os
import sys


def main() -> None:
    os.environ.setdefault("DJANGO_SETTINGS_MODULE", "config.settings")
    try:
        from django.core.management import execute_from_command_line
    except ImportError as exc:
        raise ImportError(
            "Couldn't import Django. Are you sure it's installed and "
            "available on your PYTHONPATH environment variable? Did you "
            "forget to activate a virtual environment?"
        ) from exc
    execute_from_command_line(sys.argv)


if __name__ == "__main__":
    main()
```

### `backend/config/__init__.py`

Empty file.

### `backend/config/settings.py`

```python
from pathlib import Path

import environ

BASE_DIR = Path(__file__).resolve().parent.parent

env = environ.Env(DEBUG=(bool, False))
environ.Env.read_env(BASE_DIR / "django.env")

SECRET_KEY = env("SECRET_KEY")
DEBUG = env("DEBUG")
ALLOWED_HOSTS = env.list("ALLOWED_HOSTS", default=[])

INSTALLED_APPS = [
    "django.contrib.admin",
    "django.contrib.auth",
    "django.contrib.contenttypes",
    "django.contrib.sessions",
    "django.contrib.messages",
    "django.contrib.staticfiles",
    "rest_framework",
    "django_filters",
    "apps.accounts",
    # "apps.<extra_app>",
]

MIDDLEWARE = [
    "django.middleware.security.SecurityMiddleware",
    "django.contrib.sessions.middleware.SessionMiddleware",
    "django.middleware.common.CommonMiddleware",
    "django.middleware.csrf.CsrfViewMiddleware",
    "django.contrib.auth.middleware.AuthenticationMiddleware",
    "django.contrib.messages.middleware.MessageMiddleware",
    "django.middleware.clickjacking.XFrameOptionsMiddleware",
]

ROOT_URLCONF = "config.urls"

TEMPLATES = [
    {
        "BACKEND": "django.template.backends.django.DjangoTemplates",
        "DIRS": [],
        "APP_DIRS": True,
        "OPTIONS": {
            "context_processors": [
                "django.template.context_processors.debug",
                "django.template.context_processors.request",
                "django.contrib.auth.context_processors.auth",
                "django.contrib.messages.context_processors.messages",
            ],
        },
    },
]

WSGI_APPLICATION = "config.wsgi.application"

DATABASES = {"default": env.db()}

AUTH_USER_MODEL = "accounts.User"

AUTH_PASSWORD_VALIDATORS = [
    {"NAME": "django.contrib.auth.password_validation.UserAttributeSimilarityValidator"},
    {"NAME": "django.contrib.auth.password_validation.MinimumLengthValidator"},
    {"NAME": "django.contrib.auth.password_validation.CommonPasswordValidator"},
    {"NAME": "django.contrib.auth.password_validation.NumericPasswordValidator"},
]

LANGUAGE_CODE = "en-us"
TIME_ZONE = "UTC"
USE_I18N = True
USE_TZ = True

STATIC_URL = "static/"
STATIC_ROOT = BASE_DIR / "staticfiles"

DEFAULT_AUTO_FIELD = "django.db.models.BigAutoField"

# Security headers (OWASP A02)
SECURE_CONTENT_TYPE_NOSNIFF = True
X_FRAME_OPTIONS = "DENY"
SESSION_COOKIE_SECURE = not DEBUG
CSRF_COOKIE_SECURE = not DEBUG
SECURE_HSTS_SECONDS = 0 if DEBUG else 31536000

REST_FRAMEWORK = {
    "DEFAULT_PAGINATION_CLASS": "rest_framework.pagination.PageNumberPagination",
    "PAGE_SIZE": 20,
    "DEFAULT_FILTER_BACKENDS": [
        "django_filters.rest_framework.DjangoFilterBackend",
        "rest_framework.filters.OrderingFilter",
    ],
}

LOGGING = {
    "version": 1,
    "disable_existing_loggers": False,
    "formatters": {
        "verbose": {"format": "{levelname} {asctime} {module} {message}", "style": "{"},
    },
    "handlers": {"console": {"class": "logging.StreamHandler", "formatter": "verbose"}},
    "root": {"handlers": ["console"], "level": "INFO"},
}
```

### `backend/config/settings_test.py`

```python
from config.settings import *  # noqa: F401, F403

PASSWORD_HASHERS = ["django.contrib.auth.hashers.MD5PasswordHasher"]
EMAIL_BACKEND = "django.core.mail.backends.locmem.EmailBackend"
```

### `backend/config/urls.py`

```python
from django.contrib import admin
from django.urls import include, path

urlpatterns = [
    path("admin/", admin.site.urls),
    path("api/v1/users/", include("apps.accounts.urls")),
    # path("api/v1/<extra_app>/", include("apps.<extra_app>.urls")),
]
```

### `backend/config/wsgi.py`

```python
import os
from django.core.wsgi import get_wsgi_application

os.environ.setdefault("DJANGO_SETTINGS_MODULE", "config.settings")
application = get_wsgi_application()
```

### `backend/config/asgi.py`

```python
import os
from django.core.asgi import get_asgi_application

os.environ.setdefault("DJANGO_SETTINGS_MODULE", "config.settings")
application = get_asgi_application()
```

### `backend/django.env.example`

```env
DEBUG=True
SECRET_KEY=change-me-use-a-long-random-string
ALLOWED_HOSTS=localhost,127.0.0.1
DATABASE_URL=postgres://<project_name>:<project_name>@localhost:5432/<project_name>
```

### `backend/pytest.ini`

```ini
[pytest]
DJANGO_SETTINGS_MODULE = config.settings_test
python_files = test_*.py
python_classes = Test*
python_functions = test_*
```

### `backend/ruff.toml`

```toml
target-version = "py312"
line-length = 100

[lint]
select = ["E", "F", "I", "N", "UP", "B", "SIM"]
ignore = []

[lint.isort]
known-first-party = ["apps", "config"]
```

### `backend/.dockerignore`

```
.git/
.pytest_cache/
.ruff_cache/
__pycache__/
*.py[cod]
*.egg-info/
*.sqlite3
django.env
.env
staticfiles/
```

### `backend/Dockerfile`

```dockerfile
FROM python:3.12-slim

WORKDIR /app

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

COPY requirements.txt .
# BuildKit cache mount: pip cache persists across builds but is NOT included in the image
RUN --mount=type=cache,mode=0755,target=/root/.cache/pip \
    pip install -r requirements.txt

# Non-root user (OWASP A05)
RUN addgroup --system app && adduser --system --ingroup app app

COPY --chown=app:app . .
RUN chmod +x entrypoint.sh

# Bake static files into the image — required for production
# Dummy env vars are enough: collectstatic does not touch the database
RUN SECRET_KEY=dummy DATABASE_URL=sqlite://:memory: \
    python manage.py collectstatic --no-input --verbosity 1

# Pre-compile all .py to .pyc for faster container startup
RUN python -m compileall -q .

USER app

EXPOSE 8000
ENTRYPOINT ["./entrypoint.sh"]
```

### `backend/entrypoint.sh`

```bash
#!/bin/sh
set -e

python manage.py migrate --noinput
exec gunicorn config.wsgi:application --bind 0.0.0.0:8000 --workers 2
```

### `backend/.python-version`

```
3.12
```

### `backend/.gitignore`

```
__pycache__/
*.py[cod]
*.egg-info/
.env
django.env
*.sqlite3
staticfiles/
.ruff_cache/
.pytest_cache/
```

### `backend/apps/accounts/` — always generated

#### `apps/accounts/__init__.py` — empty

#### `apps/accounts/apps.py`

```python
from django.apps import AppConfig

class UsersConfig(AppConfig):
    default_auto_field = "django.db.models.BigAutoField"
    name = "apps.accounts"
```

#### `apps/accounts/managers.py`

```python
from django.contrib.auth.models import BaseUserManager


class UserManager(BaseUserManager):
    def create_user(self, email: str, password: str | None = None, **extra_fields) -> "User":
        if not email:
            raise ValueError("Email is required")
        email = self.normalize_email(email)
        user = self.model(email=email, **extra_fields)
        user.set_password(password)
        user.save(using=self._db)
        return user

    def create_superuser(self, email: str, password: str, **extra_fields) -> "User":
        extra_fields.setdefault("is_staff", True)
        extra_fields.setdefault("is_superuser", True)
        return self.create_user(email, password, **extra_fields)
```

#### `apps/accounts/models.py`

```python
from django.contrib.auth.models import AbstractBaseUser, PermissionsMixin
from django.db import models

from apps.accounts.managers import UserManager


class User(AbstractBaseUser, PermissionsMixin):
    email = models.EmailField(unique=True)
    full_name = models.TextField()
    is_active = models.BooleanField(default=True)
    is_staff = models.BooleanField(default=False)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    USERNAME_FIELD = "email"
    REQUIRED_FIELDS = ["full_name"]

    objects = UserManager()

    class Meta:
        db_table = "users"

    def __str__(self) -> str:
        return self.email
```

#### `apps/accounts/serializers.py`

```python
from django.contrib.auth import get_user_model
from rest_framework import serializers

UserModel = get_user_model()


class UserSerializer(serializers.ModelSerializer):
    class Meta:
        model = UserModel
        fields = ["id", "email", "full_name", "is_active", "created_at", "updated_at"]


class UserCreateSerializer(serializers.ModelSerializer):
    class Meta:
        model = UserModel
        fields = ["email", "full_name", "password"]
        extra_kwargs = {"password": {"write_only": True}}
```

#### `apps/accounts/views.py`

```python
from rest_framework import status
from rest_framework.request import Request
from rest_framework.response import Response
from rest_framework.views import APIView

from django.contrib.auth import get_user_model

from apps.accounts.exceptions import UserNotFoundError
from apps.accounts.serializers import UserCreateSerializer, UserSerializer

UserModel = get_user_model()


class UserListView(APIView):
    def get(self, request: Request) -> Response:
        users = UserModel.objects.all()
        return Response(UserSerializer(users, many=True).data)

    def post(self, request: Request) -> Response:
        serializer = UserCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        user = UserModel.objects.create_user(**serializer.validated_data)
        return Response(UserSerializer(user).data, status=status.HTTP_201_CREATED)


class UserDetailView(APIView):
    def get(self, request: Request, user_id: int) -> Response:
        try:
            user = UserModel.objects.get(pk=user_id)
        except UserModel.DoesNotExist:
            raise UserNotFoundError(user_id)
        return Response(UserSerializer(user).data)
```

#### `apps/accounts/urls.py`

```python
from django.urls import path
from apps.accounts.views import UserDetailView, UserListView

urlpatterns = [
    path("", UserListView.as_view()),
    path("<int:user_id>/", UserDetailView.as_view()),
]
```

#### `apps/accounts/admin.py`

```python
from django.contrib import admin
from django.contrib.auth import get_user_model
from django.contrib.auth.admin import UserAdmin as BaseUserAdmin

UserModel = get_user_model()


@admin.register(UserModel)
class UserAdmin(BaseUserAdmin):
    list_display = ["id", "email", "full_name", "is_active", "is_staff", "created_at"]
    list_filter = ["is_active", "is_staff"]
    search_fields = ["email", "full_name"]
    ordering = ["-created_at"]
    fieldsets = (
        (None, {"fields": ("email", "password")}),
        ("Personal info", {"fields": ("full_name",)}),
        ("Permissions", {"fields": ("is_active", "is_staff", "is_superuser", "groups", "user_permissions")}),
    )
    add_fieldsets = (
        (None, {"classes": ("wide",), "fields": ("email", "full_name", "password1", "password2")}),
    )
```

#### `apps/accounts/exceptions.py`

```python
class UserNotFoundError(Exception):
    def __init__(self, user_id: int) -> None:
        super().__init__(f"User {user_id} not found")
```

#### `apps/accounts/migrations/__init__.py` — empty
#### `apps/accounts/tests/__init__.py` — empty

#### `apps/accounts/tests/test_models.py`

```python
import pytest
from django.contrib.auth import get_user_model

UserModel = get_user_model()


@pytest.mark.django_db
class TestUserModel:
    def test_str_returns_email(self) -> None:
        user = UserModel(email="test@example.com", full_name="Test User")
        assert str(user) == "test@example.com"
```

#### `apps/accounts/tests/test_views.py`

```python
import pytest
from rest_framework.test import APIClient


@pytest.fixture
def client() -> APIClient:
    return APIClient()


@pytest.mark.django_db
class TestUserListView:
    def test_get_returns_200(self, client: APIClient) -> None:
        response = client.get("/api/v1/users/")
        assert response.status_code == 200
```

### Extra app (`backend/apps/<extra_app>/`) — only if requested

Apply the full skeleton from `/new-django-app`.
