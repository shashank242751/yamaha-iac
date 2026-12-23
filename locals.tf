locals {
  name_prefix = "${var.project_name}-${var.env_name}"

  common_tags = {
    Project     = var.project_name
    Environment = var.env_name
    ManagedBy   = "terraform"
  }
}
