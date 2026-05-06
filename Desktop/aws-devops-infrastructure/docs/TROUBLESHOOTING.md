# 🔧 Troubleshooting Guide

## Terraform Issues

### Error: "NoCredentialProviders"
```
Solution: Run `aws configure` and enter your Access Key and Secret Key.
Verify with: aws sts get-caller-identity
```

### Error: "BucketAlreadyExists"
```
S3 bucket names are globally unique. Change the bucket name in main.tf.
```

### Error: "InvalidClientTokenId"
```
Your AWS credentials are invalid or expired.
Run: aws configure  → enter fresh credentials
```

### Terraform state lock error
```bash
# Force-unlock (use only if you're sure no one else is running Terraform)
terraform force-unlock LOCK_ID
```

---

## Docker Issues

### Port 80 already in use
```bash
# Find what's using port 80
lsof -i :80      # macOS/Linux
netstat -ano | findstr :80   # Windows

# Stop the conflicting service, then:
docker-compose up -d
```

### MySQL container not starting
```bash
# Check logs
docker-compose logs db

# Wipe the volume and restart
docker-compose down -v
docker-compose up -d
```

---

## GitHub Actions Issues

### "AccessDenied" in CI pipeline
Make sure your GitHub Secrets are correctly named:
- `AWS_ACCESS_KEY_ID` (not `AWS_ACCESS_KEY`)
- `AWS_SECRET_ACCESS_KEY` (not `AWS_SECRET`)

### ECR login failing
```bash
# Verify ECR repo exists
aws ecr describe-repositories --repository-names myapp

# Check region matches
aws configure get region
```

---

## RDS Issues

### Cannot connect to database
1. Check EC2 is in correct security group (app-sg)
2. Check RDS security group allows port 3306 from app-sg
3. Check you're connecting from inside the VPC (not from your laptop directly — RDS is in private subnet)

### Fetch secret from Secrets Manager
```bash
aws secretsmanager get-secret-value \
  --secret-id "myapp/dev/db-credentials" \
  --query SecretString \
  --output text | jq .
```

---

## Common Git Bash Issues (Windows)

### Line ending problems
```bash
# Set Git to use Unix line endings
git config --global core.autocrlf input
git config --global core.eol lf
```

### Permission denied on .sh scripts
```bash
chmod +x scripts/*.sh
```
