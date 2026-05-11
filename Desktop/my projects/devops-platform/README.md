# 🚀 DevOps Microservices Platform

> **Production-grade microservices platform** with Docker, Kubernetes, Prometheus/Grafana monitoring, and GitHub Actions CI/CD. No AWS account needed — runs 100% locally with Docker Desktop.

![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![Kubernetes](https://img.shields.io/badge/Kubernetes-326CE5?style=for-the-badge&logo=kubernetes&logoColor=white)
![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Node.js](https://img.shields.io/badge/Node.js-339933?style=for-the-badge&logo=nodedotjs&logoColor=white)
![Prometheus](https://img.shields.io/badge/Prometheus-E6522C?style=for-the-badge&logo=prometheus&logoColor=white)
![Grafana](https://img.shields.io/badge/Grafana-F46800?style=for-the-badge&logo=grafana&logoColor=white)
![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-2088FF?style=for-the-badge&logo=github-actions&logoColor=white)

---

## 📌 Project Overview

A complete **microservices e-commerce backend** with full DevOps tooling:

| Service | Language | Port | Responsibility |
|---|---|---|---|
| **API Gateway** | Node.js | 3000 | Routes requests, auth, rate limiting |
| **User Service** | Python (FastAPI) | 8001 | User registration, login, JWT |
| **Product Service** | Python (FastAPI) | 8002 | Product CRUD, inventory |
| **Notification Service** | Node.js | 8003 | Email/webhook notifications |

---

## 🏗️ Architecture

```
                    ┌─────────────────┐
         Internet → │   API Gateway   │ :3000
                    │   (Node.js)     │
                    └────────┬────────┘
                             │
              ┌──────────────┼──────────────┐
              ▼              ▼              ▼
      ┌──────────────┐ ┌──────────────┐ ┌──────────────┐
      │ User Service │ │Prod. Service │ │Notif.Service │
      │  (FastAPI)   │ │  (FastAPI)   │ │  (Node.js)   │
      │   :8001      │ │   :8002      │ │   :8003      │
      └──────┬───────┘ └──────┬───────┘ └──────────────┘
             │                │
      ┌──────▼───────┐ ┌──────▼───────┐
      │  PostgreSQL  │ │    Redis     │
      │   :5432      │ │   :6379      │
      └──────────────┘ └──────────────┘
             │
      ┌──────▼───────────────────────┐
      │   Prometheus + Grafana       │
      │   Full Observability Stack   │
      └──────────────────────────────┘
```

---

## 📁 Project Structure

```
devops-platform/
├── services/
│   ├── api-gateway/        # Node.js API Gateway
│   ├── user-service/       # Python FastAPI User Service
│   ├── product-service/    # Python FastAPI Product Service
│   └── notification-service/ # Node.js Notification Service
├── kubernetes/
│   ├── base/               # Base K8s manifests
│   ├── overlays/dev/       # Dev Kustomize overlay
│   ├── overlays/prod/      # Prod Kustomize overlay
│   ├── monitoring/         # Prometheus & Grafana K8s configs
│   └── ingress/            # Nginx Ingress rules
├── monitoring/
│   ├── prometheus/         # Prometheus config & rules
│   ├── grafana/dashboards/ # Pre-built Grafana dashboards
│   └── alertmanager/       # Alert routing config
├── docker/
│   └── docker-compose.yml  # Full local stack
├── scripts/
│   ├── setup.sh            # One-click local setup
│   ├── deploy-k8s.sh       # Kubernetes deployment
│   └── health-check.sh     # Platform health check
├── .github/workflows/
│   └── ci-cd.yml           # GitHub Actions pipeline
└── docs/
    ├── SETUP.md
    ├── KUBERNETES.md
    └── MONITORING.md
```

---

## ⚡ Quick Start (Docker Compose — No K8s needed)

```bash
# 1. Clone
git clone https://github.com/YOUR_USERNAME/devops-platform.git
cd devops-platform

# 2. Start everything
docker compose -f docker/docker-compose.yml up -d

# 3. Wait ~30 seconds, then test
curl http://localhost:3000/health

# 4. Open Grafana dashboard
open http://localhost:3001   # admin / admin
```

---

## 🔧 Prerequisites

| Tool | Version | Required For |
|---|---|---|
| Docker Desktop | 24+ | Running all services |
| Python | 3.11+ | User & Product service dev |
| Node.js | 20+ | Gateway & Notification dev |
| kubectl | 1.28+ | Kubernetes deployment |
| k3d or minikube | latest | Local K8s cluster |

---

## 🎯 DevOps Skills Demonstrated

- ✅ **Microservices** — 4 independent services, different languages
- ✅ **Docker** — Multi-stage builds, Docker Compose orchestration
- ✅ **Kubernetes** — Deployments, Services, ConfigMaps, Secrets, HPA
- ✅ **Kustomize** — Environment-specific overlays (dev/prod)
- ✅ **Service Mesh** — Inter-service communication via API Gateway
- ✅ **Observability** — Prometheus metrics, Grafana dashboards, AlertManager
- ✅ **CI/CD** — GitHub Actions: test → lint → build → security scan → deploy
- ✅ **Health Checks** — Liveness and readiness probes on all services
- ✅ **Secrets Management** — K8s Secrets, env-based config
- ✅ **Rate Limiting** — API Gateway enforces per-IP rate limits

---

## 📊 Monitoring Endpoints

| URL | Description |
|---|---|
| http://localhost:3000 | API Gateway |
| http://localhost:3000/health | Gateway health |
| http://localhost:9090 | Prometheus UI |
| http://localhost:3001 | Grafana (admin/admin) |
| http://localhost:9093 | AlertManager |

---

## 📖 Documentation

- [Setup Guide](docs/SETUP.md)
- [Kubernetes Guide](docs/KUBERNETES.md)
- [Monitoring Guide](docs/MONITORING.md)
# Updated Mon May 11 02:13:11 USEDT 2026
# Updated Mon May 11 02:13:45 USEDT 2026
