output "vpc_id" {
  description = "ID of the VPC"
  value       = module.vpc.vpc_id
}

output "ecr_repository_url" {
  description = "ECR repository URL – use this when pushing Docker images"
  value       = module.ecr.repository_url
}

output "alb_dns_name" {
  description = "ALB DNS name (before Route53 CNAME is active)"
  value       = module.alb.alb_dns_name
}

output "api_endpoint" {
  description = "Public HTTPS endpoint for the SmartPresence API"
  value       = "https://api.${var.domain_name}"
}

output "rds_endpoint" {
  description = "RDS PostgreSQL endpoint (private – accessible from ECS only)"
  value       = module.rds.db_endpoint
  sensitive   = true
}

output "db_secret_arn" {
  description = "ARN of the database credentials secret in Secrets Manager"
  value       = module.secrets.db_secret_arn
}

output "app_secret_arn" {
  description = "ARN of the application secrets (Clerk key, JWT secret)"
  value       = module.secrets.app_secret_arn
}

output "cloudwatch_log_group" {
  description = "CloudWatch log group name for ECS container logs"
  value       = module.cloudwatch.log_group_name
}

output "ecs_cluster_name" {
  description = "ECS cluster name"
  value       = module.ecs.cluster_name
}
