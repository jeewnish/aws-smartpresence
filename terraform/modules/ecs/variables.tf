variable "project" {
  type = string
}
variable "environment" {
  type = string
}
variable "aws_region" {
  type = string
}
variable "vpc_id" {
  type = string
}
variable "private_subnet_ids" {
  type = list(string)
}
variable "alb_target_group_arn" {
  type = string
}
variable "alb_security_group" {
  type = string
}
variable "ecr_repository_url" {
  type = string
}
variable "db_secret_arn" {
  type = string
}
variable "app_secret_arn" {
  type = string
}
variable "log_group_name" {
  type = string
}
variable "task_cpu" {
  type = number
}
variable "task_memory" {
  type = number
}
variable "container_port" {
  type = number
}
variable "db_host" {
  type = string
}
variable "db_name" {
  type = string
}
variable "db_username" {
  type = string
}
