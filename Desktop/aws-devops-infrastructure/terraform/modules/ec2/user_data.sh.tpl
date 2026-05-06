#!/bin/bash
# ==============================================================
# EC2 User Data Bootstrap Script
# Runs on first boot of each EC2 instance
# ==============================================================
set -euo pipefail

PROJECT_NAME="${project_name}"
ENVIRONMENT="${environment}"
AWS_REGION="${aws_region}"
DB_SECRET_NAME="${db_secret_name}"
S3_BUCKET="${s3_bucket}"

# ── System update ─────────────────────────────────────────────
echo "==> Updating system packages..."
yum update -y
yum install -y docker git jq aws-cli

# ── Start Docker ──────────────────────────────────────────────
systemctl start docker
systemctl enable docker
usermod -aG docker ec2-user

# ── Install Docker Compose ────────────────────────────────────
DOCKER_COMPOSE_VERSION="2.24.0"
curl -SL "https://github.com/docker/compose/releases/download/v$DOCKER_COMPOSE_VERSION/docker-compose-linux-x86_64" \
  -o /usr/local/bin/docker-compose
chmod +x /usr/local/bin/docker-compose

# ── Install CloudWatch Agent ──────────────────────────────────
echo "==> Installing CloudWatch Agent..."
yum install -y amazon-cloudwatch-agent

cat > /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json << 'CWCONFIG'
{
  "logs": {
    "logs_collected": {
      "files": {
        "collect_list": [
          {
            "file_path": "/var/log/app/*.log",
            "log_group_name": "/aws/ec2/${project_name}-${environment}/app",
            "log_stream_name": "{instance_id}"
          },
          {
            "file_path": "/var/log/nginx/access.log",
            "log_group_name": "/aws/ec2/${project_name}-${environment}/nginx-access",
            "log_stream_name": "{instance_id}"
          }
        ]
      }
    }
  },
  "metrics": {
    "append_dimensions": {
      "AutoScalingGroupName": "$${aws:AutoScalingGroupName}",
      "InstanceId": "$${aws:InstanceId}"
    },
    "metrics_collected": {
      "mem": { "measurement": ["mem_used_percent"] },
      "disk": { "measurement": ["disk_used_percent"], "resources": ["/"] }
    }
  }
}
CWCONFIG

systemctl start amazon-cloudwatch-agent
systemctl enable amazon-cloudwatch-agent

# ── Fetch DB credentials from Secrets Manager ─────────────────
echo "==> Fetching DB credentials..."
DB_SECRET=$(aws secretsmanager get-secret-value \
  --secret-id "$DB_SECRET_NAME" \
  --region "$AWS_REGION" \
  --query SecretString \
  --output text)

DB_HOST=$(echo "$DB_SECRET" | jq -r '.host')
DB_NAME=$(echo "$DB_SECRET" | jq -r '.dbname')
DB_USER=$(echo "$DB_SECRET" | jq -r '.username')
DB_PASS=$(echo "$DB_SECRET" | jq -r '.password')

# ── Pull and run the application ──────────────────────────────
echo "==> Pulling application from S3..."
mkdir -p /opt/app /var/log/app
aws s3 cp "s3://$S3_BUCKET/releases/latest/docker-compose.yml" /opt/app/docker-compose.yml

# Write env file (never commit this to git!)
cat > /opt/app/.env << EOF
NODE_ENV=$ENVIRONMENT
DB_HOST=$DB_HOST
DB_NAME=$DB_NAME
DB_USER=$DB_USER
DB_PASSWORD=$DB_PASS
AWS_REGION=$AWS_REGION
S3_BUCKET=$S3_BUCKET
PORT=3000
EOF
chmod 600 /opt/app/.env

# ── Start app ─────────────────────────────────────────────────
cd /opt/app
docker-compose pull
docker-compose up -d

echo "==> Bootstrap complete for $PROJECT_NAME ($ENVIRONMENT)"
