#!/usr/bin/env bash
# ==============================================================
# health-check.sh — Checks ALB + app endpoints are responding
# Usage: ./scripts/health-check.sh http://my-alb.us-east-1.elb.amazonaws.com
# ==============================================================
set -euo pipefail

BASE_URL="${1:-http://localhost}"
MAX_RETRIES=12
RETRY_INTERVAL=10

GREEN='\033[0;32m'; RED='\033[0;31m'; YELLOW='\033[1;33m'; NC='\033[0m'
pass() { echo -e "${GREEN}  ✅ PASS${NC}: $*"; }
fail() { echo -e "${RED}  ❌ FAIL${NC}: $*"; }
info() { echo -e "${YELLOW}  ⏳ INFO${NC}: $*"; }

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Health Check: $BASE_URL"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# ── Wait for ALB to become available ──────────────────────────
ATTEMPTS=0
until curl -sf "$BASE_URL/health" -o /dev/null; do
  ATTEMPTS=$((ATTEMPTS + 1))
  if [[ $ATTEMPTS -ge $MAX_RETRIES ]]; then
    fail "Health endpoint never became available after $((MAX_RETRIES * RETRY_INTERVAL))s"
    exit 1
  fi
  info "Attempt $ATTEMPTS/$MAX_RETRIES — waiting ${RETRY_INTERVAL}s..."
  sleep $RETRY_INTERVAL
done

# ── Run checks ────────────────────────────────────────────────
FAILURES=0

check() {
  local desc="$1"
  local url="$2"
  local expected_status="${3:-200}"
  
  HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" "$url")
  if [[ "$HTTP_STATUS" == "$expected_status" ]]; then
    pass "$desc (HTTP $HTTP_STATUS)"
  else
    fail "$desc — expected $expected_status, got $HTTP_STATUS"
    FAILURES=$((FAILURES + 1))
  fi
}

check "Health endpoint"     "$BASE_URL/health"
check "API info endpoint"   "$BASE_URL/api"
check "Items list endpoint" "$BASE_URL/api/items"
check "404 returns 404"     "$BASE_URL/does-not-exist" "404"

# ── Verify JSON response body ──────────────────────────────────
HEALTH_BODY=$(curl -sf "$BASE_URL/health")
if echo "$HEALTH_BODY" | grep -q '"status":"healthy"'; then
  pass "Health response body contains status:healthy"
else
  fail "Health response body missing status:healthy — got: $HEALTH_BODY"
  FAILURES=$((FAILURES + 1))
fi

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if [[ $FAILURES -eq 0 ]]; then
  echo -e "${GREEN}  ALL CHECKS PASSED ✅${NC}"
  exit 0
else
  echo -e "${RED}  $FAILURES CHECK(S) FAILED ❌${NC}"
  exit 1
fi
