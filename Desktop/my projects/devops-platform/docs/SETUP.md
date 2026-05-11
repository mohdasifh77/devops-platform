# 📋 Setup Guide

## Install Required Tools

### 1. Docker Desktop (required)
Download from: https://www.docker.com/products/docker-desktop/
- Windows: install and enable WSL2 backend
- After install, open Docker Desktop and wait for it to start (green icon)

### 2. Python 3.11+
Download from: https://www.python.org/downloads/
- During install: ✅ check "Add Python to PATH"
- Verify: `python --version`

### 3. Node.js 20+
Download from: https://nodejs.org/
- Verify: `node --version`

---

## Run Locally (Docker Compose)

```bash
# Clone your repo
git clone https://github.com/YOUR_USERNAME/devops-platform.git
cd devops-platform

# Start everything
chmod +x scripts/setup.sh
./scripts/setup.sh
```

Or manually:
```bash
docker compose -f docker/docker-compose.yml up -d
```

---

## Access the Platform

| Service | URL | Notes |
|---|---|---|
| API Gateway | http://localhost:3000 | Main entry point |
| User Service Docs | http://localhost:8001/docs | FastAPI Swagger UI |
| Product Service Docs | http://localhost:8002/docs | FastAPI Swagger UI |
| Prometheus | http://localhost:9090 | Metrics UI |
| Grafana | http://localhost:3001 | admin / admin |
| AlertManager | http://localhost:9093 | Alert routing |

---

## Test the APIs

```bash
# Register a user
curl -X POST http://localhost:8001/api/users/register \
  -H "Content-Type: application/json" \
  -d '{"username":"john","email":"john@example.com","password":"pass123","full_name":"John Doe"}'

# Login
curl -X POST http://localhost:8001/api/users/login \
  -H "Content-Type: application/json" \
  -d '{"email":"john@example.com","password":"pass123"}'

# List products
curl http://localhost:8002/api/products

# Search products
curl "http://localhost:8002/api/products?search=Laptop"

# Filter by category
curl "http://localhost:8002/api/products?category=Books"

# Send a notification
curl -X POST http://localhost:8003/api/notify/send \
  -H "Content-Type: application/json" \
  -d '{"type":"email","recipient":"user@example.com","subject":"Welcome","message":"Hello!"}'
```

---

## Stop Everything

```bash
docker compose -f docker/docker-compose.yml down
# To also delete data volumes:
docker compose -f docker/docker-compose.yml down -v
```
