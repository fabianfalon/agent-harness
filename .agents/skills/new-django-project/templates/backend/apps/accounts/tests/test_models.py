import pytest
from django.contrib.auth import get_user_model

UserModel = get_user_model()


@pytest.mark.django_db
class TestUserModel:
    def test_str_returns_email(self) -> None:
        user = UserModel(email="test@example.com", full_name="Test User")
        assert str(user) == "test@example.com"
