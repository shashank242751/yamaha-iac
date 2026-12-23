# ==============================================================================
# Core Project & AWS Variables
# ==============================================================================

variable "project_name" {
  type        = string
  description = "Project prefix for all AWS resources"
  default     = "mybenefits"
}

variable "env_name" {
  type        = string
  description = "Deployment environment (dev, stage, prod)"
  default     = "dev"
}

variable "aws_region" {
  type        = string
  description = "Primary AWS region"
  default     = "us-east-1"
}

variable "secondary_dr_region" {
  type        = string
  description = "Optional secondary DR region"
  default     = "eu-west-1"
}

variable "enable_cross_region_dr" {
  type        = bool
  description = "Enable optional cross-region DR standby replica"
  default     = false
}

# ==============================================================================
# Networking (VPC)
# ==============================================================================

variable "vpc_cidr" {
  type        = string
  description = "VPC CIDR block"
  default     = "10.20.0.0/16"
}

variable "max_azs" {
  type        = number
  description = "Number of Availability Zones for Multi-AZ"
  default     = 2
}

variable "nat_gateways" {
  type        = number
  description = "Number of NAT Gateways for private subnets"
  default     = 1
}

# ==============================================================================
# Edge & Security (CloudFront + WAF + Domains)
# ==============================================================================

variable "domain_name" {
  type        = string
  description = "Customer Web UI domain"
  default     = "mybenefits.yamaha.example"
}

variable "admin_domain_name" {
  type        = string
  description = "Admin Web UI domain"
  default     = "admin.mybenefits.yamaha.example"
}

variable "acm_certificate_arn" {
  type        = string
  description = "ACM TLS certificate ARN for CloudFront (us-east-1)"
  default     = ""
}

variable "waf_rate_limit_per_5min" {
  type        = number
  description = "AWS WAF rate-based rule threshold per 5 minutes"
  default     = 2000
}

# ==============================================================================
# Compute (ALB + ECS Fargate)
# ==============================================================================

variable "ecs_backend_cpu" {
  type        = number
  description = "Fargate task CPU units"
  default     = 512
}

variable "ecs_backend_memory_mib" {
  type        = number
  description = "Fargate task memory in MiB"
  default     = 1024
}

variable "ecs_backend_desired_count" {
  type        = number
  description = "Desired number of ECS Fargate tasks"
  default     = 2
}

variable "ecs_backend_min_capacity" {
  type        = number
  description = "Auto-scaling minimum Fargate tasks"
  default     = 2
}

variable "ecs_backend_max_capacity" {
  type        = number
  description = "Auto-scaling maximum Fargate tasks"
  default     = 6
}

# ==============================================================================
# Data Layer (RDS PostgreSQL + ElastiCache Redis + S3 + KMS)
# ==============================================================================

variable "rds_instance_class" {
  type        = string
  description = "PostgreSQL RDS instance class"
  default     = "db.t4g.medium"
}

variable "rds_multi_az" {
  type        = bool
  description = "Enable Multi-AZ deployment for PostgreSQL RDS"
  default     = true
}

variable "rds_db_name" {
  type        = string
  description = "Initial PostgreSQL database name"
  default     = "my_benefits"
}

variable "rds_backup_retention_days" {
  type        = number
  description = "Automated RDS backup retention in days"
  default     = 14
}

variable "redis_node_type" {
  type        = string
  description = "ElastiCache Redis node type"
  default     = "cache.t4g.micro"
}

variable "redis_num_cache_nodes" {
  type        = number
  description = "Number of cache nodes in ElastiCache cluster"
  default     = 1
}

variable "s3_assets_bucket_name" {
  type        = string
  description = "S3 bucket for partner images, static files, and encrypted CSV archives"
  default     = "mybenefits-assets-dev"
}

# ==============================================================================
# Auth (Cognito + YMID OIDC)
# ==============================================================================

variable "cognito_mfa_mode" {
  type        = string
  description = "Admin Cognito MFA configuration (OFF, OPTIONAL, ON)"
  default     = "ON"
}

variable "ymid_oidc_issuer_url" {
  type        = string
  description = "Yamaha Music ID OIDC issuer URL"
  default     = "https://id.yamaha.com"
}

# ==============================================================================
# Ingestion & Scheduled Ops (API Gateway, Lambda, SQS, EventBridge)
# ==============================================================================

variable "sqs_visibility_timeout_sec" {
  type        = number
  description = "SQS registration queue visibility timeout in seconds"
  default     = 60
}

variable "sqs_max_receive_count" {
  type        = number
  description = "Max retries before moving failed messages to DLQ"
  default     = 3
}

variable "eventbridge_crm_pull_schedule" {
  type        = string
  description = "EventBridge schedule for non-webhook regional CRM pulls"
  default     = "rate(15 minutes)"
}

variable "eventbridge_daily_alert_schedule" {
  type        = string
  description = "EventBridge daily schedule for stock & 7-day campaign alerts"
  default     = "cron(0 3 * * ? *)"
}

# ==============================================================================
# Notifications & Monitoring (SES, SNS, CloudWatch)
# ==============================================================================

variable "ses_sender_email" {
  type        = string
  description = "Verified SES sender email address"
  default     = "no-reply@mybenefits.yamaha.example"
}

variable "ops_alert_email" {
  type        = string
  description = "Operations email subscribed to SNS alerts"
  default     = "mybenefits-ops@yamaha.example"
}

variable "log_retention_days" {
  type        = number
  description = "CloudWatch log retention in days"
  default     = 30
}
