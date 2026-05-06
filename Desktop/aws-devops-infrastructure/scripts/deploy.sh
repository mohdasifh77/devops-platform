#!/usr/bin/env bash
# ==============================================================
# deploy.sh — One-click AWS infrastructure deployment
# Usage: ./scripts/deploy.sh [dev|prod]
# ==============================================================
set -euo pipefail

ENVIRONMENT="${1:-dev}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
TF_DIR="$PROJECT_ROOT/terraform/environments/$ENVIRONMENT"
ANSIBLE_DIR="$PROJECT_ROOT/ansible"

# ── Colour output ──────────────────────────────────────────────
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; NC='\033[0m'
log()  { echo -e "${GREEN}[$(date +%T)] ✅ $*${NC}"; }
warn() { echo -e "${YELLOW}[$(date +%T)] ⚠️  $*${NC}"; }
err()  { echo -e "${RED}[$(date +%T)] ❌ $*${NC}"; exit 1; }
info() { echo -e "${BLUE}[$(date +%T)] ℹ️  $*${NC}"; }

# ── Validate environment arg ───────────────────────────────────
[[ "$ENVIRONMENT" =~ ^(dev|staging|prod)$ ]] || \
  err "Invalid environment '$ENVIRONMENT'. Use: dev | staging | prod"

# ── Check required tools ───────────────────────────────────────
info "Checking required tools..."
for tool in terraform ansible aws docker; do
  command -v "$tool" &>/dev/null || err "$tool is not installed. Please install it first."
done
log "All required tools found"

# ── Verify AWS credentials ─────────────────────────────────────
info "Verifying AWS credentials..."
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text 2>/dev/null) || \
  err "AWS credentials not configured. Run: aws configure"
log "Using AWS Account: $ACCOUNT_ID"

# ── PROD safety gate ───────────────────────────────────────────
if [[ "$ENVIRONMENT" == "prod" ]]; then
  warn "You are deploying to PRODUCTION!"
  read -rp "Type 'yes-deploy-prod' to confirm: " CONFIRM
  [[ "$CONFIRM" == "yes-deploy-prod" ]] || err "Deployment cancelled."
fi

echo ""
echo "╔══════════════════════════════════════════════════════╗"
echo "║   AWS DevOps Infrastructure Deployment               ║"
echo "║   Environment : $ENVIRONMENT                              ║"
echo "║   Account     : $ACCOUNT_ID                          ║"
echo "╚══════════════════════════════════════════════════════╝"
echo ""

# ── Step 1: Terraform init + apply ────────────────────────────
info "STEP 1/4 — Provisioning AWS infrastructure with Terraform..."
cd "$TF_DIR"
terraform init -upgrade
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
log "Infrastructure provisioned"

# ── Capture outputs ───────────────────────────────────────────
ALB_DNS=$(terraform output -raw alb_dns_name 2>/dev/null || echo "")
S3_BUCKET=$(terraform output -raw s3_bucket_name 2>/dev/null || echo "")
log "ALB DNS: $ALB_DNS"
log "S3 Bucket: $S3_BUCKET"

# ── Step 2: Build & push Docker image ─────────────────────────
info "STEP 2/4 — Building and pushing Docker image..."
cd "$PROJECT_ROOT"
ECR_ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
ECR_REGION=$(aws configure get region)
ECR_REGISTRY="$ECR_ACCOUNT.dkr.ecr.$ECR_REGION.amazonaws.com"
IMAGE_TAG=$(git rev-parse --short HEAD)
IMAGE_URI="$ECR_REGISTRY/myapp:$IMAGE_TAG"

aws ecr get-login-password --region "$ECR_REGION" | \
  docker login --username AWS --password-stdin "$ECR_REGISTRY"

docker build -t "$IMAGE_URI" docker/app/
docker push "$IMAGE_URI"
log "Image pushed: $IMAGE_URI"

# ── Step 3: Upload compose to S3 ──────────────────────────────
info "STEP 3/4 — Uploading docker-compose to S3..."
cat > /tmp/docker-compose-deploy.yml <<EOF
version: '3.8'
services:
  app:
    image: $IMAGE_URI
    ports:
      - "3000:3000"
    env_file: .env
    restart: always
EOF
aws s3 cp /tmp/docker-compose-deploy.yml "s3://$S3_BUCKET/releases/latest/docker-compose.yml"
log "docker-compose uploaded to S3"

# ── Step 4: Ansible configuration ─────────────────────────────
info "STEP 4/4 — Configuring servers with Ansible..."
cd "$ANSIBLE_DIR"
ansible-playbook -i "inventory/$ENVIRONMENT.ini" playbooks/site.yml \
  --extra-vars "environment=$ENVIRONMENT s3_bucket=$S3_BUCKET"
log "Servers configured"

# ── Health check ──────────────────────────────────────────────
info "Running health check..."
sleep 30
"$SCRIPT_DIR/health-check.sh" "http://$ALB_DNS"

echo ""
echo "╔══════════════════════════════════════════════════════╗"
echo "║   🎉 DEPLOYMENT COMPLETE                             ║"
echo "║   URL: http://$ALB_DNS"
echo "╚══════════════════════════════════════════════════════╝"
