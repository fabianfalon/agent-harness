# Django App Structure

## Convention

Apps live inside the `apps/` directory. Django configuration lives in `config/`. Each app maps to a single bounded domain and contains only what belongs to it.

## Why

Keeping apps under `apps/` separates application code from project configuration. A dedicated `config/` folder makes it explicit that `settings.py`, `urls.py`, and server entry points are infrastructure concerns, not application logic.

## Project structure

```
backend/
├── apps/
│   └── users/                  # One folder per domain
│       ├── __init__.py
│       ├── apps.py
│       ├── models.py
│       ├── serializers.py
│       ├── urls.py
│       ├── views.py
│       ├── utils.py
│       ├── admin.py
│       ├── migrations/
│       └── tests/
│           ├── __init__.py
│           ├── test_models.py
│           └── test_views.py
├── config/
│   ├── __init__.py
│   ├── asgi.py
│   ├── settings.py
│   ├── settings_test.py        # Overrides for test environment
│   ├── urls.py                 # Root URL configuration
│   └── wsgi.py
├── Dockerfile
├── entrypoint.sh
├── manage.py
├── pytest.ini
├── django.env.example
├── requirements.txt
└── requirements-tests.txt
```

## App registration

Apps must use the full dotted path including `apps.`:

```python
# config/settings.py
INSTALLED_APPS = [
    ...
    "apps.accounts",
    "apps.billing",
]
```

## Layer responsibilities inside an app

| File | Responsibility |
|---|---|
| `models.py` | Data definition only — no business logic |
| `serializers.py` | Input validation and output serialization (DRF) |
| `views.py` | Receive request, execute logic, return response |
| `urls.py` | Route definitions for this app |
| `utils.py` | Pure helper functions with no side effects |
| `admin.py` | Django admin registration |

## Good example

View that handles the request directly, keeping models as data definitions:

```python
# apps/accounts/views.py
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status
from apps.accounts.models import User
from apps.accounts.exceptions import UserNotFoundError

class UserDeactivateView(APIView):
    def post(self, request, user_id: int) -> Response:
        try:
            user = User.objects.get(pk=user_id)
        except User.DoesNotExist:
            raise UserNotFoundError(user_id)
        user.is_active = False
        user.save(update_fields=["is_active"])
        return Response(status=status.HTTP_204_NO_CONTENT)
```

## Bad example

```python
# Business logic in the model — avoid this
class User(models.Model):
    def deactivate(self) -> None:
        self.is_active = False
        self.save()
        send_deactivation_email(self)  # side effect hidden in model
```

## Test settings

`config/settings_test.py` overrides whatever is needed for the test environment (faster password hasher, in-memory cache, etc.). Referenced in `pytest.ini`:

```ini
# pytest.ini
[pytest]
DJANGO_SETTINGS_MODULE = config.settings_test
```

## Test structure

Tests live inside each app under `tests/`. Each layer has its own test file:

```
apps/accounts/tests/
├── __init__.py
├── test_models.py      # Model constraints, properties
└── test_views.py       # HTTP layer — status codes, response shape
```

## Adding a new app

1. Create `apps/<name>/` with at minimum `__init__.py`, `apps.py`, `models.py`
2. Register in `config/settings.py` as `"apps.<name>"`
3. Add URL include in `config/urls.py`
4. Create `apps/<name>/migrations/` with `__init__.py`

## Related

- [Naming Conventions](../database/naming-conventions.md)
- [Migration Conventions](../database/migration-conventions.md)
- [Input Validation](../security/input-validation.md)
