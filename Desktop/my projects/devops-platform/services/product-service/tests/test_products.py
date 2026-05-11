import pytest
from fastapi.testclient import TestClient
from src.main import app

client = TestClient(app)

def test_health():
    res = client.get("/health")
    assert res.status_code == 200
    assert res.json()["status"] == "healthy"

def test_list_products():
    res = client.get("/api/products")
    assert res.status_code == 200
    assert "products" in res.json()
    assert res.json()["total"] >= 5  # seeded data

def test_filter_by_category():
    res = client.get("/api/products?category=Books")
    assert res.status_code == 200
    for p in res.json()["products"]:
        assert p["category"] == "Books"

def test_search_products():
    res = client.get("/api/products?search=Laptop")
    assert res.status_code == 200
    assert res.json()["total"] >= 1

def test_create_product():
    res = client.post("/api/products", json={
        "name": "Test Product",
        "price": 99.99,
        "category": "Test",
        "stock": 10,
        "description": "A test product"
    })
    assert res.status_code == 201
    assert res.json()["name"] == "Test Product"
    return res.json()["id"]

def test_get_product_not_found():
    res = client.get("/api/products/nonexistent")
    assert res.status_code == 404

def test_list_categories():
    res = client.get("/api/products/category/list")
    assert res.status_code == 200
    assert "categories" in res.json()
