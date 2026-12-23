# ==============================================================================
# Monitoring & Notification Layer: CloudWatch, SNS, SES
# ==============================================================================
# Planned resources:
# - aws_cloudwatch_log_group.backend (retention_in_days = var.log_retention_days)
# - aws_sns_topic.alerts + email subscription (var.ops_alert_email)
# - aws_ses_email_identity.sender (var.ses_sender_email)
# - CloudWatch Alarms (5xx rate, SQS DLQ depth, RDS CPU/storage) -> SNS
