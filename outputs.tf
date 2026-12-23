# ==============================================================================
# Outputs (Uncomment once layer resources are implemented)
# ==============================================================================

output "name_prefix" {
  description = "Standard resource naming prefix"
  value       = local.name_prefix
}

output "primary_region" {
  description = "Primary AWS deployment region"
  value       = var.aws_region
}
