# ==============================================================
# User Service — Python FastAPI
# Handles: registration, login, JWT auth, profile management
# ==============================================================

from fastapi import FastAPI, HTTPException, Depends, status
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, EmailStr
from prometheus_fastapi_instrumentator import Instrumentator
from datetime import datetime, timedelta
import hashlib
import jwt
import os
import time

app = FastAPI(
    title="User Service",
    description="Handles user registration, authentication and profiles",
    version="1.0.0",
)

# ── CORS ──────────────────────────────────────────────────────
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

# ── Prometheus metrics ────────────────────────────────────────
Instrumentator().instrument(app).expose(app)

# ── Config ────────────────────────────────────────────────────
JWT_SECRET     = os.getenv("JWT_SECRET", "dev-secret-change-in-production")
JWT_ALGORITHM  = "HS256"
JWT_EXPIRY_HRS = int(os.getenv("JWT_EXPIRY_HRS", "24"))

# ── In-memory store (replace with PostgreSQL in production) ───
users_db: dict = {}

# ── Models ────────────────────────────────────────────────────
class UserRegister(BaseModel):
    username: str
    email: str
    password: str
    full_name: str = ""

class UserLogin(BaseModel):
    email: str
    password: str

class UserResponse(BaseModel):
    id: str
    username: str
    email: str
    full_name: str
    created_at: str

# ── Helpers ───────────────────────────────────────────────────
def hash_password(password: str) -> str:
    return hashlib.sha256(password.encode()).hexdigest()

def create_token(user_id: str, email: str) -> str:
    payload = {
        "sub": user_id,
        "email": email,
        "iat": datetime.utcnow(),
        "exp": datetime.utcnow() + timedelta(hours=JWT_EXPIRY_HRS),
    }
    return jwt.encode(payload, JWT_SECRET, algorithm=JWT_ALGORITHM)

# ── Routes ────────────────────────────────────────────────────

@app.get("/health")
def health():
    return {
        "status": "healthy",
        "service": "user-service",
        "version": "1.0.0",
        "timestamp": datetime.utcnow().isoformat(),
        "users_count": len(users_db),
    }

@app.get("/ready")
def ready():
    return {"ready": True}

@app.post("/api/users/register", response_model=UserResponse, status_code=201)
def register(user: UserRegister):
    # Check duplicate email
    for u in users_db.values():
        if u["email"] == user.email:
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail="Email already registered"
            )
    user_id = hashlib.md5(f"{user.email}{time.time()}".encode()).hexdigest()
    new_user = {
        "id": user_id,
        "username": user.username,
        "email": user.email,
        "full_name": user.full_name,
        "password_hash": hash_password(user.password),
        "created_at": datetime.utcnow().isoformat(),
    }
    users_db[user_id] = new_user
    return UserResponse(**{k: v for k, v in new_user.items() if k != "password_hash"})

@app.post("/api/users/login")
def login(creds: UserLogin):
    user = next(
        (u for u in users_db.values() if u["email"] == creds.email),
        None
    )
    if not user or user["password_hash"] != hash_password(creds.password):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid email or password"
        )
    token = create_token(user["id"], user["email"])
    return {
        "access_token": token,
        "token_type": "bearer",
        "expires_in": JWT_EXPIRY_HRS * 3600,
        "user": {
            "id": user["id"],
            "username": user["username"],
            "email": user["email"],
        },
    }

@app.get("/api/users/{user_id}", response_model=UserResponse)
def get_user(user_id: str):
    user = users_db.get(user_id)
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
    return UserResponse(**{k: v for k, v in user.items() if k != "password_hash"})

@app.get("/api/users")
def list_users():
    users = [
        {k: v for k, v in u.items() if k != "password_hash"}
        for u in users_db.values()
    ]
    return {"users": users, "total": len(users)}

@app.delete("/api/users/{user_id}", status_code=204)
def delete_user(user_id: str):
    if user_id not in users_db:
        raise HTTPException(status_code=404, detail="User not found")
    del users_db[user_id]
