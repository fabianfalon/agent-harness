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
