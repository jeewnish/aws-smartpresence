###############################################################################
# SmartPresence – Root Terraform Configuration
# Region : ap-southeast-1 (Singapore)
# Services: VPC · ECR · RDS · Secrets Manager · ACM · ALB · ECS · Route53 · CloudWatch
###############################################################################

terraform {
  required_version = ">= 1.6"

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

  # Uncomment after you create the S3 bucket + DynamoDB table for state locking
  # backend "s3" {
  #   bucket         = "smartpresence-tf-state"
  #   key            = "prod/terraform.tfstate"
  #   region         = "ap-southeast-1"
  #   dynamodb_table = "smartpresence-tf-locks"
  #   encrypt        = true
  # }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "SmartPresence"
      Environment = var.environment
      ManagedBy   = "Terraform"
    }
  }
}

# ── VPC ──────────────────────────────────────────────────────────────────────
module "vpc" {
  source = "./modules/vpc"

  project     = var.project
  environment = var.environment
  vpc_cidr    = var.vpc_cidr
}

# ── ECR ──────────────────────────────────────────────────────────────────────
module "ecr" {
  source = "./modules/ecr"

  project     = var.project
  environment = var.environment
}

# ── Secrets Manager ───────────────────────────────────────────────────────────
module "secrets" {
  source = "./modules/secrets"

  project          = var.project
  environment      = var.environment
  db_password      = var.db_password
  clerk_secret_key = var.clerk_secret_key
  jwt_secret       = var.jwt_secret
}

# ── RDS ──────────────────────────────────────────────────────────────────────
module "rds" {
  source = "./modules/rds"

  project             = var.project
  environment         = var.environment
  vpc_id              = module.vpc.vpc_id
  private_subnet_ids  = module.vpc.private_subnet_ids
  ecs_security_group  = module.ecs.ecs_security_group_id
  db_name             = var.db_name
  db_username         = var.db_username
  db_password         = var.db_password
  db_instance_class   = var.db_instance_class
}

# ── ACM (SSL Certificate) ─────────────────────────────────────────────────────
module "acm" {
  source = "./modules/acm"

  domain_name     = var.domain_name
  route53_zone_id = module.route53.zone_id
}

# ── ALB ──────────────────────────────────────────────────────────────────────
module "alb" {
  source = "./modules/alb"

  project            = var.project
  environment        = var.environment
  vpc_id             = module.vpc.vpc_id
  public_subnet_ids  = module.vpc.public_subnet_ids
  certificate_arn    = module.acm.certificate_arn
}

# ── ECS Fargate ───────────────────────────────────────────────────────────────
module "ecs" {
  source = "./modules/ecs"

  project             = var.project
  environment         = var.environment
  aws_region          = var.aws_region
  vpc_id              = module.vpc.vpc_id
  private_subnet_ids  = module.vpc.private_subnet_ids
  alb_target_group_arn = module.alb.target_group_arn
  alb_security_group  = module.alb.alb_security_group_id
  ecr_repository_url  = module.ecr.repository_url
  db_secret_arn       = module.secrets.db_secret_arn
  app_secret_arn      = module.secrets.app_secret_arn
  log_group_name      = module.cloudwatch.log_group_name
  task_cpu            = var.task_cpu
  task_memory         = var.task_memory
  container_port      = var.container_port
  db_host             = module.rds.db_endpoint
  db_name             = var.db_name
  db_username         = var.db_username
}

# ── Route53 ──────────────────────────────────────────────────────────────────
module "route53" {
  source = "./modules/route53"

  domain_name      = var.domain_name
  alb_dns_name     = module.alb.alb_dns_name
  alb_zone_id      = module.alb.alb_zone_id
}

# ── CloudWatch ────────────────────────────────────────────────────────────────
module "cloudwatch" {
  source = "./modules/cloudwatch"

  project     = var.project
  environment = var.environment
  log_retention_days = var.log_retention_days
}
