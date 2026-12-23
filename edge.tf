# ==============================================================================
# Edge Layer: Amazon CloudFront + AWS WAF
# ==============================================================================
# Planned resources:
# - aws_wafv2_web_acl.edge (rate limit = var.waf_rate_limit_per_5min + managed rule sets)
# - aws_cloudfront_distribution.main (HTTPS/TLS 1.2+, routes static S3 & ALB /api/*)
