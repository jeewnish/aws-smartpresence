# ── General ──────────────────────────────────────────────────────────────────
variable "project" {
  description = "Project name used as a prefix for all resources"
  type        = string
  default     = "smartpresence"
}

variable "environment" {
  description = "Deployment environment (prod | staging | dev)"
  type        = string
  default     = "prod"
}

variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "ap-southeast-1"
}

# ── Networking ────────────────────────────────────────────────────────────────
variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

# ── Domain ────────────────────────────────────────────────────────────────────
variable "domain_name" {
  description = "Root domain registered in Route53"
  type        = string
}

# ── Database ─────────────────────────────────────────────────────────────────
variable "db_name" {
  description = "PostgreSQL database name"
  type        = string
  default     = "smartpresence"
}

variable "db_username" {
  description = "PostgreSQL master username"
  type        = string
  default     = "spuser"
}

variable "db_password" {
  description = "PostgreSQL master password (sensitive)"
  type        = string
  sensitive   = true
}

variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.micro"
}

# ── Secrets ───────────────────────────────────────────────────────────────────
variable "clerk_secret_key" {
  description = "Clerk backend secret key (sensitive)"
  type        = string
  sensitive   = true
}

variable "jwt_secret" {
  description = "JWT signing secret (sensitive)"
  type        = string
  sensitive   = true
}

# ── ECS / Container ───────────────────────────────────────────────────────────
variable "task_cpu" {
  description = "ECS task CPU units (256 | 512 | 1024)"
  type        = number
  default     = 512
}

variable "task_memory" {
  description = "ECS task memory in MiB"
  type        = number
  default     = 1024
}

variable "container_port" {
  description = "Port the Spring Boot container listens on"
  type        = number
  default     = 8080
}

# ── CloudWatch ────────────────────────────────────────────────────────────────
variable "log_retention_days" {
  description = "CloudWatch log group retention in days"
  type        = number
  default     = 30
}
