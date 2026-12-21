from django.urls import path
from apps.accounts.views import UserDetailView, UserListView

urlpatterns = [
    path("", UserListView.as_view()),
    path("<int:user_id>/", UserDetailView.as_view()),
]
