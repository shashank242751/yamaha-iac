# My Benefits — Infrastructure as Code (`Terraform`)

Terraform (`.tf`) workspace prepared for the AWS Architecture Diagram in Proposal v1.1 (Pages 7, 10, 12).

## Files
- `providers.tf` — Terraform & AWS provider configuration (primary region + optional `dr` alias)
- `variables.tf` — Typed input variables for all AWS layers
- `locals.tf` — Resource naming prefix and common tags
- `terraform.tfvars.example` — Sample variable values (copy to `terraform.tfvars`)
- `.env.example` — `TF_VAR_*` shell/CI environment variables
- Layer files (ready for resource definitions):
  - `network.tf` — VPC, subnets, security groups
  - `data.tf` — KMS, RDS PostgreSQL Multi-AZ, ElastiCache Redis, S3, Secrets Manager
  - `auth.tf` — Amazon Cognito (Admin MFA) + YMID OIDC config
  - `compute.tf` — ECR, ALB, ECS Fargate
  - `ingestion.tf` — API Gateway Webhooks, Regional Lambda connectors, SQS + DLQ, EventBridge schedules
  - `edge.tf` — CloudFront + AWS WAF
  - `monitoring.tf` — CloudWatch logs/alarms, SNS, SES
- `outputs.tf` — Stack outputs

## Usage
```bash
cp terraform.tfvars.example terraform.tfvars
terraform fmt -check
terraform init
terraform plan
```
