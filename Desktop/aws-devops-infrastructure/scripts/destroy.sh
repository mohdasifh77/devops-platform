#!/usr/bin/env bash
# ==============================================================
# destroy.sh — Safely tears down AWS infrastructure
# Usage: ./scripts/destroy.sh [dev|prod]
# ==============================================================
set -euo pipefail

ENVIRONMENT="${1:-dev}"
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TF_DIR="$PROJECT_ROOT/terraform/environments/$ENVIRONMENT"

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; NC='\033[0m'

echo -e "${YELLOW}"
echo "╔══════════════════════════════════════════════════════╗"
echo "║   ⚠️  INFRASTRUCTURE TEARDOWN                        ║"
echo "║   Environment: $ENVIRONMENT                               ║"
echo "║   This will PERMANENTLY DELETE all AWS resources!   ║"
echo "╚══════════════════════════════════════════════════════╝"
echo -e "${NC}"

if [[ "$ENVIRONMENT" == "prod" ]]; then
  echo -e "${RED}PRODUCTION ENVIRONMENT DETECTED!${NC}"
  read -rp "Type 'DESTROY-PRODUCTION' to confirm: " CONFIRM
  [[ "$CONFIRM" == "DESTROY-PRODUCTION" ]] || { echo "Cancelled."; exit 1; }
else
  read -rp "Type 'yes' to destroy $ENVIRONMENT environment: " CONFIRM
  [[ "$CONFIRM" == "yes" ]] || { echo "Cancelled."; exit 1; }
fi

echo -e "${GREEN}Starting teardown...${NC}"
cd "$TF_DIR"
terraform init
terraform destroy -auto-approve

echo -e "${GREEN}✅ Infrastructure for '$ENVIRONMENT' has been destroyed.${NC}"
