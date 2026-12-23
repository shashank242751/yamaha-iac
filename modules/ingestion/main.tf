variable "name_prefix" { type = string }
variable "alb_dns_name" { type = string }
variable "kms_key_arn" { type = string }
variable "tags" {
  type    = map(string)
  default = {}
}

resource "aws_sqs_queue" "dlq" {
  name                      = "${var.name_prefix}-crm-dlq"
  message_retention_seconds = 1209600
  kms_master_key_id         = var.kms_key_arn
  tags                      = var.tags
}

resource "aws_sqs_queue" "crm_ingest" {
  name                       = "${var.name_prefix}-crm-ingest"
  visibility_timeout_seconds = 60
  kms_master_key_id          = var.kms_key_arn
  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.dlq.arn
    maxReceiveCount     = 5
  })
  tags = var.tags
}

resource "aws_apigatewayv2_api" "webhook" {
  name          = "${var.name_prefix}-webhook-api"
  protocol_type = "HTTP"
  tags          = var.tags
}

resource "aws_apigatewayv2_integration" "alb" {
  api_id             = aws_apigatewayv2_api.webhook.id
  integration_type   = "HTTP_PROXY"
  integration_method = "POST"
  integration_uri    = "http://${var.alb_dns_name}/webhooks/registrations/{region}"
}

resource "aws_apigatewayv2_route" "webhook" {
  api_id    = aws_apigatewayv2_api.webhook.id
  route_key = "POST /webhooks/registrations/{region}"
  target    = "integrations/${aws_apigatewayv2_integration.alb.id}"
}

resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.webhook.id
  name        = "$default"
  auto_deploy = true
  tags        = var.tags
}

resource "aws_cloudwatch_event_rule" "batch_sync" {
  name                = "${var.name_prefix}-batch-sync"
  schedule_expression = "rate(15 minutes)"
  tags                = var.tags
}

resource "aws_sns_topic" "alerts" {
  name              = "${var.name_prefix}-alerts"
  kms_master_key_id = var.kms_key_arn
  tags              = var.tags
}

output "webhook_api_endpoint" { value = aws_apigatewayv2_api.webhook.api_endpoint }
output "crm_queue_url" { value = aws_sqs_queue.crm_ingest.url }
output "dlq_name" { value = aws_sqs_queue.dlq.name }
output "alerts_topic_arn" { value = aws_sns_topic.alerts.arn }
