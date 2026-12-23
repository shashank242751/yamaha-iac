terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}

variable "aws_region" { type = string }
variable "env" { type = string }
variable "vpc_cidr" { type = string }
variable "azs" { type = list(string) }
variable "single_nat_gateway" { type = bool }
variable "ecs_cpu" { type = number }
variable "ecs_memory" { type = number }
variable "ecs_desired_count" { type = number }
variable "db_instance_class" { type = string }
variable "db_multi_az" { type = bool }
variable "db_deletion_protection" { type = bool }
variable "redis_node_type" { type = string }
variable "log_retention_days" { type = number }

locals {
  name_prefix = "yamaha-mybenefits-${var.env}"
  tags = {
    Project     = "yamaha-mybenefits"
    Environment = var.env
    ManagedBy   = "terraform"
  }
}

module "network" {
  source             = "../../modules/network"
  name_prefix        = local.name_prefix
  vpc_cidr           = var.vpc_cidr
  azs                = var.azs
  single_nat_gateway = var.single_nat_gateway
  tags               = local.tags
}

module "compute" {
  source             = "../../modules/compute"
  name_prefix        = local.name_prefix
  aws_region         = var.aws_region
  vpc_id             = module.network.vpc_id
  public_subnet_ids  = module.network.public_subnet_ids
  private_subnet_ids = module.network.private_subnet_ids
  cpu                = var.ecs_cpu
  memory             = var.ecs_memory
  desired_count      = var.ecs_desired_count
  tags               = local.tags
}

module "data" {
  source                  = "../../modules/data"
  name_prefix             = local.name_prefix
  vpc_id                  = module.network.vpc_id
  app_security_group_id   = module.compute.ecs_security_group_id
  db_subnet_group_name    = module.network.db_subnet_group_name
  redis_subnet_group_name = module.network.redis_subnet_group_name
  db_instance_class       = var.db_instance_class
  db_multi_az             = var.db_multi_az
  db_deletion_protection  = var.db_deletion_protection
  redis_node_type         = var.redis_node_type
  tags                    = local.tags
}

module "edge" {
  source       = "../../modules/edge"
  providers    = { aws = aws.us_east_1 }
  name_prefix  = local.name_prefix
  alb_dns_name = module.compute.alb_dns_name
  tags         = local.tags
}

module "ingestion" {
  source       = "../../modules/ingestion"
  name_prefix  = local.name_prefix
  alb_dns_name = module.compute.alb_dns_name
  kms_key_arn  = module.data.kms_key_arn
  tags         = local.tags
}

module "monitoring" {
  source             = "../../modules/monitoring"
  name_prefix        = local.name_prefix
  ecs_cluster_name   = module.compute.ecs_cluster_name
  ecs_service_name   = module.compute.ecs_service_name
  db_identifier      = module.data.db_identifier
  alb_arn_suffix     = module.compute.alb_arn_suffix
  dlq_name           = module.ingestion.dlq_name
  alerts_topic_arn   = module.ingestion.alerts_topic_arn
  log_retention_days = var.log_retention_days
  tags               = local.tags
}
