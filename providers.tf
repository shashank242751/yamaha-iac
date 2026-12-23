terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Configure remote state (S3 + DynamoDB) before team/CI deployments
  # backend "s3" {
  #   bucket         = "mybenefits-terraform-state"
  #   key            = "env/dev/terraform.tfstate"
  #   region         = "us-east-1"
  #   encrypt        = true
  # }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = local.common_tags
  }
}

provider "aws" {
  alias  = "dr"
  region = var.secondary_dr_region

  default_tags {
    tags = local.common_tags
  }
}
