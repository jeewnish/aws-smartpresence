# SmartPresence – AWS Infrastructure (Terraform)

> Provisions the complete AWS backend for the SmartPresence BLE attendance system.

## Architecture

```
Internet
  │
  ▼
Route53  (api.smartpresence.com)
  │
  ▼
ACM SSL Certificate
  │
  ▼
Application Load Balancer  (public subnets)
  │
  ▼
ECS Fargate – Spring Boot API  (private subnets)
  │                │
  ▼                ▼
RDS PostgreSQL   Secrets Manager
(private)        (Clerk key · JWT secret · DB password)
  │
  ▼
CloudWatch Logs
```

## Folder Structure

```
terraform/
├── main.tf                  # Root: wires all modules
├── variables.tf             # All input variables
├── outputs.tf               # Key resource identifiers
├── terraform.tfvars.example # Copy → terraform.tfvars and fill in
└── modules/
    ├── vpc/        VPC · subnets · IGW · NAT
    ├── ecr/        ECR image registry
    ├── rds/        PostgreSQL 16 RDS
    ├── secrets/    Secrets Manager (DB + app secrets)
    ├── acm/        SSL certificate (DNS-validated)
    ├── alb/        Application Load Balancer
    ├── ecs/        ECS Fargate cluster + service
    ├── route53/    DNS → ALB alias record
    └── cloudwatch/ Log group + dashboard + alarm
```

## Prerequisites

| Requirement | Notes |
|---|---|
| [Terraform ≥ 1.6](https://developer.hashicorp.com/terraform/install) | |
| AWS CLI v2 configured | `aws configure` |
| Domain registered in Route53 | Must have a hosted zone |
| Docker (local builds) | |

## First-Time Deployment

### 1. Copy and fill in variables

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your real domain + secrets
```

### 2. Initialize Terraform

```bash
terraform init
```

### 3. Preview changes

```bash
terraform plan
```

### 4. Apply (creates all AWS resources)

```bash
terraform apply
```

> ⏱ First apply takes ~10–15 min (RDS startup is the slowest step).

### 5. Note key outputs

```bash
terraform output ecr_repository_url  # needed for CI/CD secrets
terraform output ecs_cluster_name
terraform output api_endpoint
```

## CI/CD (GitHub Actions)

After `terraform apply`, add these secrets to your GitHub repository:

| Secret | Value |
|---|---|
| `AWS_ACCESS_KEY_ID` | IAM CI user key |
| `AWS_SECRET_ACCESS_KEY` | IAM CI user secret |
| `AWS_REGION` | `ap-southeast-1` |
| `ECR_REPOSITORY_URL` | from `terraform output ecr_repository_url` |
| `ECS_CLUSTER_NAME` | from `terraform output ecs_cluster_name` |
| `ECS_SERVICE_NAME` | `smartpresence-prod-service` |

Every push to `main` will:
1. Build the Spring Boot JAR
2. Build and push a Docker image to ECR
3. Force-redeploy the ECS service
4. Wait for the service to stabilize

## Destroying Resources

```bash
terraform destroy
```

> ⚠️ This will delete **all** AWS resources including the RDS database. Take a snapshot first in production.

## Cost Estimate (ap-southeast-1, monthly)

| Service | Size | ~USD/month |
|---|---|---|
| RDS PostgreSQL | db.t3.micro | ~$15 |
| ECS Fargate | 0.5 vCPU / 1 GB | ~$10 |
| ALB | 1 instance | ~$20 |
| NAT Gateway | 1 | ~$35 |
| ECR | <1 GB storage | ~$0.10 |
| Secrets Manager | 2 secrets | ~$0.80 |
| **Total** | | **~$81/month** |
