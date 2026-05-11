#!/usr/bin/env bash
# ==============================================================
# setup.sh — One-click local setup
# Usage: ./scripts/setup.sh
# ==============================================================
set -euo pipefail

GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; NC='\033[0m'
log()  { echo -e "${GREEN}[✅] $*${NC}"; }
info() { echo -e "${YELLOW}[ℹ️ ] $*${NC}"; }
err()  { echo -e "${RED}[❌] $*${NC}"; exit 1; }

echo ""
echo "╔══════════════════════════════════════════════════════╗"
echo "║   🚀 DevOps Microservices Platform Setup             ║"
echo "╚══════════════════════════════════════════════════════╝"
echo ""

# ── Check Docker ──────────────────────────────────────────────
command -v docker &>/dev/null || err "Docker not found. Install Docker Desktop first."
docker info &>/dev/null       || err "Docker is not running. Start Docker Desktop."
log "Docker found and running"

# ── Check Docker Compose ──────────────────────────────────────
docker compose version &>/dev/null || err "Docker Compose not found."
log "Docker Compose found"

# ── Build and start ───────────────────────────────────────────
info "Building all Docker images (this takes 2-3 minutes first time)..."
docker compose -f docker/docker-compose.yml build --parallel

info "Starting all services..."
docker compose -f docker/docker-compose.yml up -d

info "Waiting for services to become healthy (45 seconds)..."
sleep 45

# ── Health checks ─────────────────────────────────────────────
echo ""
info "Running health checks..."
services=(
  "API Gateway|http://localhost:3000/health"
  "User Service|http://localhost:8001/health"
  "Product Service|http://localhost:8002/health"
  "Notification Service|http://localhost:8003/health"
  "Prometheus|http://localhost:9090/-/healthy"
)
for entry in "${services[@]}"; do
  name="${entry%%|*}"
  url="${entry##*|}"
  if curl -sf "$url" -o /dev/null 2>/dev/null; then
    log "$name → OK"
  else
    echo -e "${YELLOW}  ⚠️  $name → not ready yet (may still be starting)${NC}"
  fi
done

echo ""
echo "╔══════════════════════════════════════════════════════╗"
echo "║   🎉 Platform is running!                            ║"
echo "╠══════════════════════════════════════════════════════╣"
echo "║   API Gateway    →  http://localhost:3000            ║"
echo "║   User Service   →  http://localhost:8001/docs       ║"
echo "║   Product Service→  http://localhost:8002/docs       ║"
echo "║   Prometheus     →  http://localhost:9090            ║"
echo "║   Grafana        →  http://localhost:3001 (admin/admin)║"
echo "║   AlertManager   →  http://localhost:9093            ║"
echo "╠══════════════════════════════════════════════════════╣"
echo "║   Stop: docker compose -f docker/docker-compose.yml down"
echo "╚══════════════════════════════════════════════════════╝"
