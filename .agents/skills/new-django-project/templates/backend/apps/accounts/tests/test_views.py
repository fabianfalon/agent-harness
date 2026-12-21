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
