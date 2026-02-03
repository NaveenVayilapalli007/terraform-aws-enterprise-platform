locals {
  project = "enterprise-app"

  tags = {
    Project     = local.project
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}
