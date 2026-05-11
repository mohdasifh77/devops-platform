# ==============================================================
# Product Service — Python FastAPI
# Handles: product CRUD, inventory management, search
# ==============================================================

from fastapi import FastAPI, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from prometheus_fastapi_instrumentator import Instrumentator
from datetime import datetime
from typing import Optional
import hashlib
import time

app = FastAPI(
    title="Product Service",
    description="Product catalog and inventory management",
    version="1.0.0",
)

app.add_middleware(CORSMiddleware, allow_origins=["*"], allow_methods=["*"], allow_headers=["*"])
Instrumentator().instrument(app).expose(app)

# ── In-memory store ───────────────────────────────────────────
products_db: dict = {}

# Seed data
for i, item in enumerate([
    {"name": "Laptop Pro 15", "price": 1299.99, "category": "Electronics", "stock": 50},
    {"name": "Wireless Mouse", "price": 29.99,  "category": "Electronics", "stock": 200},
    {"name": "Python Book",    "price": 49.99,  "category": "Books",       "stock": 100},
    {"name": "Docker Guide",   "price": 39.99,  "category": "Books",       "stock": 75},
    {"name": "Standing Desk",  "price": 599.99, "category": "Furniture",   "stock": 20},
]):
    pid = hashlib.md5(f"seed-{i}".encode()).hexdigest()
    products_db[pid] = {
        "id": pid, **item,
        "description": f"High quality {item['name']}",
        "created_at": datetime.utcnow().isoformat(),
    }

# ── Models ────────────────────────────────────────────────────
class ProductCreate(BaseModel):
    name: str
    price: float
    category: str
    stock: int = 0
    description: str = ""

class ProductUpdate(BaseModel):
    name: Optional[str] = None
    price: Optional[float] = None
    category: Optional[str] = None
    stock: Optional[int] = None
    description: Optional[str] = None

# ── Routes ────────────────────────────────────────────────────

@app.get("/health")
def health():
    return {
        "status": "healthy",
        "service": "product-service",
        "version": "1.0.0",
        "timestamp": datetime.utcnow().isoformat(),
        "products_count": len(products_db),
    }

@app.get("/ready")
def ready():
    return {"ready": True}

@app.get("/api/products")
def list_products(
    category: Optional[str] = Query(None),
    search: Optional[str] = Query(None),
    min_price: Optional[float] = Query(None),
    max_price: Optional[float] = Query(None),
    in_stock: Optional[bool] = Query(None),
):
    results = list(products_db.values())
    if category:
        results = [p for p in results if p["category"].lower() == category.lower()]
    if search:
        results = [p for p in results if search.lower() in p["name"].lower()]
    if min_price is not None:
        results = [p for p in results if p["price"] >= min_price]
    if max_price is not None:
        results = [p for p in results if p["price"] <= max_price]
    if in_stock is not None:
        results = [p for p in results if (p["stock"] > 0) == in_stock]
    return {"products": results, "total": len(results)}

@app.post("/api/products", status_code=201)
def create_product(product: ProductCreate):
    pid = hashlib.md5(f"{product.name}{time.time()}".encode()).hexdigest()
    new_product = {
        "id": pid,
        **product.model_dump(),
        "created_at": datetime.utcnow().isoformat(),
    }
    products_db[pid] = new_product
    return new_product

@app.get("/api/products/{product_id}")
def get_product(product_id: str):
    product = products_db.get(product_id)
    if not product:
        raise HTTPException(status_code=404, detail="Product not found")
    return product

@app.patch("/api/products/{product_id}")
def update_product(product_id: str, updates: ProductUpdate):
    if product_id not in products_db:
        raise HTTPException(status_code=404, detail="Product not found")
    for field, value in updates.model_dump(exclude_none=True).items():
        products_db[product_id][field] = value
    products_db[product_id]["updated_at"] = datetime.utcnow().isoformat()
    return products_db[product_id]

@app.delete("/api/products/{product_id}", status_code=204)
def delete_product(product_id: str):
    if product_id not in products_db:
        raise HTTPException(status_code=404, detail="Product not found")
    del products_db[product_id]

@app.get("/api/products/category/list")
def list_categories():
    categories = list(set(p["category"] for p in products_db.values()))
    return {"categories": sorted(categories)}
