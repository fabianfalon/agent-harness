from django.contrib import admin
from django.urls import include, path

urlpatterns = [
    path("admin/", admin.site.urls),
    path("api/v1/users/", include("apps.accounts.urls")),
    # path("api/v1/<extra_app>/", include("apps.<extra_app>.urls")),
]
