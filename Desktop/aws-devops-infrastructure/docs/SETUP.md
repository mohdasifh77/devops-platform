# 📋 Setup Guide

## Prerequisites

Before you begin, make sure you have:

| Tool            | Version  | Install                          |
|-----------------|----------|----------------------------------|
| AWS CLI         | v2+      | https://aws.amazon.com/cli/      |
| Terraform       | 1.6+     | https://developer.hashicorp.com/terraform/install |
| Ansible         | 2.15+    | `pip install ansible`            |
| Docker          | 24+      | https://docs.docker.com/get-docker/ |
| Docker Compose  | 2.24+    | Included with Docker Desktop     |
| Git             | 2.40+    | https://git-scm.com/             |
| Git Bash        | (Windows)| https://gitforwindows.org/       |

---

## Step 1 — AWS Account Setup

### 1.1 Create IAM User for Terraform

In AWS Console → IAM → Users → Create User:
- Username: `terraform-deployer`
- Attach policies: `AdministratorAccess` (for learning; scope down for production)
- Create Access Key → save `Access Key ID` and `Secret Access Key`

### 1.2 Configure AWS CLI

```bash
aws configure
# AWS Access Key ID: YOUR_ACCESS_KEY
# AWS Secret Access Key: YOUR_SECRET_KEY
# Default region name: us-east-1
# Default output format: json
```

Verify:
```bash
aws sts get-caller-identity
```

---

## Step 2 — Create Terraform State Backend

Terraform needs an S3 bucket to store state files:

```bash
# Create S3 bucket (replace YOUR-NAME with something unique)
aws s3 mb s3://myapp-terraform-state-YOUR-NAME --region us-east-1

# Enable versioning
aws s3api put-bucket-versioning \
  --bucket myapp-terraform-state-YOUR-NAME \
  --versioning-configuration Status=Enabled

# Create DynamoDB table for state locking
aws dynamodb create-table \
  --table-name terraform-state-lock \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region us-east-1
```

Now update `terraform/environments/dev/main.tf` — replace:
```hcl
bucket = "YOUR-TERRAFORM-STATE-BUCKET"
```
with your actual bucket name.

---

## Step 3 — Create EC2 Key Pair

```bash
# Create key pair
aws ec2 create-key-pair \
  --key-name my-dev-keypair \
  --query 'KeyMaterial' \
  --output text > ~/.ssh/my-dev-keypair.pem

# Set permissions
chmod 400 ~/.ssh/my-dev-keypair.pem
```

Update `terraform/environments/dev/terraform.tfvars`:
```
key_pair_name = "my-dev-keypair"
```

---

## Step 4 — Create ECR Repository

```bash
aws ecr create-repository \
  --repository-name myapp \
  --region us-east-1
```

---

## Step 5 — Deploy Infrastructure

```bash
cd terraform/environments/dev

# Initialize Terraform
terraform init

# Preview changes
terraform plan

# Deploy (takes ~10-15 minutes)
terraform apply

# Note the outputs:
# alb_dns_name = "myapp-dev-alb-XXXXXXXX.us-east-1.elb.amazonaws.com"
# rds_endpoint = "myapp-dev-mysql.XXXXXXXX.us-east-1.rds.amazonaws.com"
```

---

## Step 6 — Run Locally with Docker Compose

Test the app on your machine before deploying to AWS:

```bash
# From project root
docker-compose up -d

# Check status
docker-compose ps

# Test health
curl http://localhost/health

# View logs
docker-compose logs -f app
```

---

## Step 7 — Set Up GitHub Actions

In your GitHub repo: `Settings → Secrets and variables → Actions → New repository secret`

Add all of these:

| Secret Name             | Where to get it                          |
|-------------------------|------------------------------------------|
| `AWS_ACCESS_KEY_ID`     | IAM user created in Step 1              |
| `AWS_SECRET_ACCESS_KEY` | IAM user created in Step 1              |
| `AWS_REGION`            | `us-east-1`                             |
| `AWS_ACCOUNT_ID`        | `aws sts get-caller-identity --query Account` |
| `KEY_PAIR_NAME`         | `my-dev-keypair`                        |
| `SLACK_WEBHOOK_URL`     | Optional: from Slack app settings       |

Copy the CI/CD pipeline to the workflows directory:
```bash
mkdir -p .github/workflows
cp cicd/github-actions.yml .github/workflows/ci-cd.yml
```

---

## Estimated AWS Costs (Dev Environment)

| Resource          | Type        | Monthly Est. |
|-------------------|-------------|-------------|
| EC2 (1 instance)  | t3.micro    | ~$8-10      |
| RDS MySQL         | db.t3.micro | ~$13-15     |
| NAT Gateway       | per AZ      | ~$32        |
| ALB               | per hour    | ~$16        |
| S3 + CloudWatch   | usage-based | ~$2-5       |
| **Total**         |             | **~$70-80** |

> 💡 **Free Tier**: If you have a new AWS account, EC2 and RDS qualify for the 12-month free tier.
> 💡 **Cost Tip**: Use `./scripts/destroy.sh dev` when not actively testing.
