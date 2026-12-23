# ==============================================================================
# Ingestion & Scheduled Ops: API Gateway, Regional Lambdas, SQS + DLQ, EventBridge
# ==============================================================================
# Planned resources:
# - aws_sqs_queue.registration_dlq & aws_sqs_queue.registrations
# - aws_apigatewayv2_api.webhooks (/webhooks/registrations/{region})
# - aws_lambda_function.regional_connector (trims/normalizes US/EU/JP/AU/CA/AP payloads -> SQS)
# - aws_cloudwatch_event_rule.crm_pull (var.eventbridge_crm_pull_schedule)
# - aws_cloudwatch_event_rule.daily_alerts (var.eventbridge_daily_alert_schedule)
