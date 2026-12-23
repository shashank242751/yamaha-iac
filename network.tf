# ==============================================================================
# Network Layer: VPC, Public/Private Subnets, NAT Gateway, Security Groups
# ==============================================================================
# Planned resources:
# - aws_vpc.main (cidr_block = var.vpc_cidr)
# - Public subnets (ALB) & Private subnets (ECS Fargate, RDS, ElastiCache)
# - Security groups for ALB -> ECS -> RDS / Redis
