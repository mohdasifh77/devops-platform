# ==============================================================
# ENVIRONMENT: dev
# Wires all modules together for the development environment
# ==============================================================

terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.5"
    }
  }

  # Remote state in S3 (replace bucket name with your own)
  backend "s3" {
    bucket         = "YOUR-TERRAFORM-STATE-BUCKET"
    key            = "dev/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-state-lock"
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = "dev"
      ManagedBy   = "Terraform"
      Owner       = var.owner_email
    }
  }
}

# ── S3 Bucket for app artifacts & ALB logs ────────────────────
resource "aws_s3_bucket" "app_artifacts" {
  bucket        = "${var.project_name}-${var.environment}-artifacts-${data.aws_caller_identity.current.account_id}"
  force_destroy = true
}

resource "aws_s3_bucket_versioning" "app_artifacts" {
  bucket = aws_s3_bucket.app_artifacts.id
  versioning_configuration { status = "Enabled" }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "app_artifacts" {
  bucket = aws_s3_bucket.app_artifacts.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "app_artifacts" {
  bucket                  = aws_s3_bucket.app_artifacts.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

data "aws_caller_identity" "current" {}

# ── Networking ────────────────────────────────────────────────
module "vpc" {
  source = "../../modules/vpc"

  project_name       = var.project_name
  environment        = var.environment
  vpc_cidr           = var.vpc_cidr
  availability_zones = var.availability_zones
}

# ── Security Groups ───────────────────────────────────────────
module "security_groups" {
  source = "../../modules/security-groups"

  project_name        = var.project_name
  environment         = var.environment
  vpc_id              = module.vpc.vpc_id
  trusted_cidr_blocks = var.trusted_cidr_blocks
}

# ── Load Balancer ─────────────────────────────────────────────
module "alb" {
  source = "../../modules/alb"

  project_name       = var.project_name
  environment        = var.environment
  vpc_id             = module.vpc.vpc_id
  public_subnet_ids  = module.vpc.public_subnet_ids
  security_group_ids = [module.security_groups.alb_sg_id]
  s3_bucket_name     = aws_s3_bucket.app_artifacts.bucket
}

# ── Database ──────────────────────────────────────────────────
module "rds" {
  source = "../../modules/rds"

  project_name       = var.project_name
  environment        = var.environment
  private_subnet_ids = module.vpc.private_subnet_ids
  security_group_ids = [module.security_groups.rds_sg_id]
  db_name            = var.db_name
  db_username        = var.db_username
  db_instance_class  = var.db_instance_class
}

# ── Compute ───────────────────────────────────────────────────
module "ec2" {
  source = "../../modules/ec2"

  project_name       = var.project_name
  environment        = var.environment
  aws_region         = var.aws_region
  instance_type      = var.instance_type
  key_pair_name      = var.key_pair_name
  private_subnet_ids = module.vpc.private_subnet_ids
  security_group_ids = [module.security_groups.app_sg_id]
  target_group_arns  = [module.alb.target_group_arn]
  s3_bucket_name     = aws_s3_bucket.app_artifacts.bucket
  db_secret_name     = module.rds.db_secret_name
  asg_min_size       = 1
  asg_max_size       = 2
  asg_desired_capacity = 1
}

# ── SNS Alarm Topic ───────────────────────────────────────────
resource "aws_sns_topic" "alarms" {
  name = "${var.project_name}-${var.environment}-alarms"
}

resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.alarms.arn
  protocol  = "email"
  endpoint  = var.alarm_email
}

# ── Outputs ───────────────────────────────────────────────────
output "alb_dns_name"   { value = module.alb.alb_dns_name }
output "rds_endpoint"   { value = module.rds.db_endpoint }
output "vpc_id"         { value = module.vpc.vpc_id }
output "s3_bucket_name" { value = aws_s3_bucket.app_artifacts.bucket }
