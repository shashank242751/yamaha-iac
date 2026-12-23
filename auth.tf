# ==============================================================================
# Auth Layer: Amazon Cognito (Admin MFA / OIDC Broker) + YMID OIDC Integration
# ==============================================================================
# Planned resources:
# - aws_cognito_user_pool.admin (mfa_configuration = var.cognito_mfa_mode)
# - aws_cognito_user_pool_client.admin_web
# - Optional Cognito OIDC Identity Provider for Yamaha Music ID (var.ymid_oidc_issuer_url)
