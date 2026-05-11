# ==============================================================
# User Service Tests
# ==============================================================
import pytest
from fastapi.testclient import TestClient
from src.main import app

client = TestClient(app)

def test_health():
    res = client.get("/health")
    assert res.status_code == 200
    assert res.json()["status"] == "healthy"
    assert res.json()["service"] == "user-service"

def test_ready():
    res = client.get("/ready")
    assert res.status_code == 200
    assert res.json()["ready"] == True

def test_register_user():
    res = client.post("/api/users/register", json={
        "username": "testuser",
        "email": "test@example.com",
        "password": "password123",
        "full_name": "Test User"
    })
    assert res.status_code == 201
    data = res.json()
    assert data["email"] == "test@example.com"
    assert data["username"] == "testuser"
    assert "id" in data

def test_register_duplicate_email():
    client.post("/api/users/register", json={
        "username": "user1",
        "email": "dup@example.com",
        "password": "pass123",
    })
    res = client.post("/api/users/register", json={
        "username": "user2",
        "email": "dup@example.com",
        "password": "pass456",
    })
    assert res.status_code == 409

def test_login_success():
    client.post("/api/users/register", json={
        "username": "logintest",
        "email": "login@example.com",
        "password": "mypassword",
    })
    res = client.post("/api/users/login", json={
        "email": "login@example.com",
        "password": "mypassword"
    })
    assert res.status_code == 200
    assert "access_token" in res.json()

def test_login_wrong_password():
    res = client.post("/api/users/login", json={
        "email": "login@example.com",
        "password": "wrongpassword"
    })
    assert res.status_code == 401

def test_get_user_not_found():
    res = client.get("/api/users/nonexistent-id")
    assert res.status_code == 404
