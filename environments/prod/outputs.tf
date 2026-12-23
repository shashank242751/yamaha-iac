output "environment" {
  description = "Deployed environment name"
  value       = var.env
}

output "cloudfront_domain" {
  description = "CloudFront distribution domain name (WAF-protected edge)"
  value       = module.edge.cloudfront_domain
}

output "alb_dns_name" {
  description = "Application Load Balancer DNS name"
  value       = module.compute.alb_dns_name
}

output "ecs_cluster_name" {
  description = "ECS Fargate cluster name"
  value       = module.compute.ecs_cluster_name
}

output "ecs_service_name" {
  description = "ECS Fargate backend service name"
  value       = module.compute.ecs_service_name
}

output "webhook_api_endpoint" {
  description = "API Gateway endpoint for regional CRM webhooks"
  value       = module.ingestion.webhook_api_endpoint
}

output "crm_queue_url" {
  description = "SQS queue URL for CRM batch/async ingestion"
  value       = module.ingestion.crm_queue_url
}

output "alerts_topic_arn" {
  description = "SNS topic ARN for CloudWatch and inventory alerts"
  value       = module.ingestion.alerts_topic_arn
}

output "db_endpoint" {
  description = "RDS PostgreSQL endpoint"
  value       = module.data.db_endpoint
}

output "redis_endpoint" {
  description = "ElastiCache Redis endpoint"
  value       = module.data.redis_endpoint
}

output "assets_bucket" {
  description = "KMS-encrypted S3 bucket for assets and static files"
  value       = module.data.assets_bucket
}
