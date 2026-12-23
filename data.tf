# ==============================================================================
# Data & Encryption Layer: KMS, RDS PostgreSQL (Multi-AZ), ElastiCache, S3, Secrets
# ==============================================================================
# Planned resources:
# - aws_kms_key.master & aws_kms_alias.master (RDS, S3, voucher code encryption)
# - aws_db_instance.postgres (engine = "postgres", multi_az = var.rds_multi_az)
# - aws_elasticache_cluster.redis (sessions, rate limiting, OIDC state)
# - aws_s3_bucket.assets + KMS server-side encryption
# - aws_secretsmanager_secret placeholders for Partner API & CRM credentials
