variable "name_prefix" { type = string }
variable "vpc_id" { type = string }
variable "app_security_group_id" { type = string }
variable "db_subnet_group_name" { type = string }
variable "redis_subnet_group_name" { type = string }
variable "db_instance_class" { type = string }
variable "db_multi_az" { type = bool }
variable "db_deletion_protection" { type = bool }
variable "redis_node_type" { type = string }
variable "tags" {
  type    = map(string)
  default = {}
}

resource "aws_kms_key" "data" {
  description             = "${var.name_prefix} data encryption key"
  deletion_window_in_days = 7
  enable_key_rotation     = true
  tags                    = var.tags
}

resource "aws_security_group" "db" {
  name   = "${var.name_prefix}-db-sg"
  vpc_id = var.vpc_id
  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [var.app_security_group_id]
  }
  tags = var.tags
}

resource "aws_security_group" "redis" {
  name   = "${var.name_prefix}-redis-sg"
  vpc_id = var.vpc_id
  ingress {
    from_port       = 6379
    to_port         = 6379
    protocol        = "tcp"
    security_groups = [var.app_security_group_id]
  }
  tags = var.tags
}

resource "aws_db_instance" "postgres" {
  identifier                  = "${var.name_prefix}-pg"
  engine                      = "postgres"
  engine_version              = "16.4"
  instance_class              = var.db_instance_class
  allocated_storage           = 20
  max_allocated_storage       = 100
  db_name                     = "mybenefits"
  username                    = "mybenefits_admin"
  manage_master_user_password = true
  db_subnet_group_name        = var.db_subnet_group_name
  vpc_security_group_ids      = [aws_security_group.db.id]
  multi_az                    = var.db_multi_az
  storage_encrypted           = true
  kms_key_id                  = aws_kms_key.data.arn
  backup_retention_period     = var.db_multi_az ? 7 : 1
  deletion_protection         = var.db_deletion_protection
  skip_final_snapshot         = !var.db_deletion_protection
  final_snapshot_identifier   = var.db_deletion_protection ? "${var.name_prefix}-pg-final-snapshot" : null
  tags                        = var.tags
}

resource "aws_elasticache_replication_group" "redis" {
  replication_group_id       = "${var.name_prefix}-redis"
  description                = "${var.name_prefix} Redis replication group"
  engine                     = "redis"
  engine_version             = "7.1"
  node_type                  = var.redis_node_type
  num_cache_clusters         = var.db_multi_az ? 2 : 1
  automatic_failover_enabled = var.db_multi_az
  at_rest_encryption_enabled = true
  transit_encryption_enabled = true
  kms_key_id                 = aws_kms_key.data.arn
  parameter_group_name       = "default.redis7"
  subnet_group_name          = var.redis_subnet_group_name
  security_group_ids         = [aws_security_group.redis.id]
  tags                       = var.tags
}

resource "aws_s3_bucket" "assets" {
  bucket = "${var.name_prefix}-assets"
  tags   = var.tags
}

resource "aws_s3_bucket_server_side_encryption_configuration" "assets" {
  bucket = aws_s3_bucket.assets.id
  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = aws_kms_key.data.arn
      sse_algorithm     = "aws:kms"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "assets" {
  bucket                  = aws_s3_bucket.assets.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

output "db_endpoint" { value = aws_db_instance.postgres.endpoint }
output "db_identifier" { value = aws_db_instance.postgres.identifier }
output "redis_endpoint" { value = aws_elasticache_replication_group.redis.primary_endpoint_address }
output "assets_bucket" { value = aws_s3_bucket.assets.id }
output "kms_key_arn" { value = aws_kms_key.data.arn }
