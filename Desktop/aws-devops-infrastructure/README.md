# 🚀 AWS Multi-Tier Infrastructure Automation with Terraform & CI/CD

> **Enterprise-grade AWS infrastructure automation** using Terraform, Ansible, Docker, and GitHub Actions CI/CD pipeline. Deploys a fully automated, production-ready 3-tier web application on AWS.

![AWS](https://img.shields.io/badge/AWS-FF9900?style=for-the-badge&logo=amazonaws&logoColor=white)
![Terraform](https://img.shields.io/badge/Terraform-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![Ansible](https://img.shields.io/badge/Ansible-EE0000?style=for-the-badge&logo=ansible&logoColor=white)
![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-2088FF?style=for-the-badge&logo=github-actions&logoColor=white)

---

## 📌 Project Overview

This project provisions and manages a **complete AWS 3-tier architecture** including:

- **Web Tier** — Auto Scaling EC2 instances behind an Application Load Balancer
- **App Tier** — Dockerized Node.js application deployed via GitHub Actions
- **Data Tier** — AWS RDS MySQL with automated backups and Multi-AZ failover
- **Networking** — Custom VPC with public/private subnets across 2 AZs
- **Security** — IAM roles, Security Groups, Secrets Manager integration
- **Monitoring** — CloudWatch dashboards, alarms, SNS alerting
- **CI/CD** — GitHub Actions pipeline: lint → test → build → deploy

---

## 🏗️ Architecture Diagram

```
Internet
    │
    ▼
[Route 53]
    │
    ▼
[Application Load Balancer]  ← public subnet (AZ-1, AZ-2)
    │
    ▼
[Auto Scaling Group]
  [EC2 Web + App]            ← private subnet (AZ-1, AZ-2)
    │
    ▼
[RDS MySQL - Multi-AZ]       ← private subnet (AZ-1, AZ-2)
    │
    ▼
[S3] [CloudWatch] [Secrets Manager]
```

---

## 📁 Project Structure

```
aws-devops-infrastructure/
├── terraform/
│   ├── modules/
│   │   ├── vpc/                # VPC, Subnets, IGW, NAT Gateway
│   │   ├── ec2/                # EC2 instances, Launch Templates, ASG
│   │   ├── rds/                # RDS MySQL, parameter groups, subnet groups
│   │   ├── alb/                # Application Load Balancer, Target Groups
│   │   └── security-groups/    # All security group definitions
│   └── environments/
│       ├── dev/                # Dev environment variables & state
│       └── prod/               # Production environment variables & state
├── ansible/
│   ├── roles/
│   │   ├── webserver/          # Nginx setup, SSL, config
│   │   └── database/           # MySQL client, schema setup
│   └── playbooks/
│       └── site.yml            # Master playbook
├── docker/
│   ├── app/                    # Node.js app Dockerfile
│   └── nginx/                  # Nginx reverse proxy config
├── cicd/
│   └── github-actions.yml      # Full CI/CD pipeline definition
├── scripts/
│   ├── deploy.sh               # One-click deployment script
│   ├── destroy.sh              # Safe teardown script
│   └── health-check.sh         # Infrastructure health check
├── monitoring/
│   └── cloudwatch-dashboard.json  # CloudWatch dashboard config
└── docs/
    ├── SETUP.md                # Detailed setup instructions
    ├── ARCHITECTURE.md         # Architecture deep-dive
    └── TROUBLESHOOTING.md      # Common issues & fixes
```

---

## 🛠️ Tech Stack

| Category        | Technology                        |
|-----------------|-----------------------------------|
| Cloud           | AWS (EC2, RDS, VPC, ALB, S3, IAM) |
| IaC             | Terraform 1.6+                    |
| Config Mgmt     | Ansible 2.15+                     |
| Containerization| Docker + Docker Compose           |
| CI/CD           | GitHub Actions                    |
| App Runtime     | Node.js 20 (Express)              |
| Database        | MySQL 8.0 (AWS RDS)               |
| Web Server      | Nginx 1.25                        |
| Monitoring      | AWS CloudWatch + SNS              |
| Secrets         | AWS Secrets Manager               |

---

## ⚡ Quick Start

### Prerequisites

```bash
# Install required tools
brew install terraform ansible awscli  # macOS
# or
sudo apt install terraform ansible awscli  # Ubuntu/Debian
```

### 1. Configure AWS Credentials

```bash
aws configure
# Enter: AWS Access Key, Secret Key, Region (e.g. us-east-1), Output format (json)
```

### 2. Clone & Initialize

```bash
git clone https://github.com/YOUR_USERNAME/aws-devops-infrastructure.git
cd aws-devops-infrastructure
```

### 3. Deploy DEV Environment

```bash
cd terraform/environments/dev
terraform init
terraform plan
terraform apply -auto-approve
```

### 4. Configure Servers with Ansible

```bash
cd ansible
ansible-playbook -i inventory/dev.ini playbooks/site.yml
```

### 5. Deploy Application via CI/CD

Push to `main` branch — GitHub Actions handles the rest automatically!

---

## 🔐 Required GitHub Secrets

Add these in `Settings → Secrets → Actions`:

| Secret Name              | Description                       |
|--------------------------|-----------------------------------|
| `AWS_ACCESS_KEY_ID`      | AWS IAM user access key           |
| `AWS_SECRET_ACCESS_KEY`  | AWS IAM user secret key           |
| `AWS_REGION`             | Target AWS region                 |
| `TF_STATE_BUCKET`        | S3 bucket for Terraform state     |
| `DB_PASSWORD`            | RDS database password             |
| `EC2_SSH_PRIVATE_KEY`    | Private key for EC2 SSH access    |
| `SLACK_WEBHOOK_URL`      | Slack notifications (optional)    |

---

## 📊 What Gets Deployed

- ✅ Custom VPC (`10.0.0.0/16`) with 4 subnets across 2 AZs
- ✅ Internet Gateway + NAT Gateway for private subnet internet access
- ✅ Application Load Balancer with health checks
- ✅ Auto Scaling Group (min: 1, max: 4, desired: 2)
- ✅ EC2 t3.micro instances (free tier eligible for dev)
- ✅ RDS MySQL 8.0 db.t3.micro with automated daily backups
- ✅ Security Groups with least-privilege rules
- ✅ IAM roles with minimal necessary permissions
- ✅ S3 bucket for static assets & Terraform state
- ✅ CloudWatch alarms for CPU, memory, RDS connections
- ✅ SNS topic for email/Slack alerts

---

## 🧹 Teardown

```bash
cd scripts
chmod +x destroy.sh
./destroy.sh dev   # destroys dev environment safely
```

---

## 📖 Documentation

- [Setup Guide](docs/SETUP.md)
- [Architecture Details](docs/ARCHITECTURE.md)
- [Troubleshooting](docs/TROUBLESHOOTING.md)

---

## 🤝 Contributing

1. Fork the repo
2. Create feature branch (`git checkout -b feature/add-elasticache`)
3. Commit changes (`git commit -m 'feat: add ElastiCache Redis module'`)
4. Push branch (`git push origin feature/add-elasticache`)
5. Open a Pull Request

---

## 📜 License

MIT License — free to use for learning and production.

---

> ⭐ **Star this repo** if it helped you! Built for DevOps engineers who want real-world AWS automation experience.
# Pipeline trigger
