provider "aws" {
  region = var.deployment_region

    default_tags {
    tags = {
      Environment = "global"
      Project     = var.project
      ManagedBy   = "terraform"
    }
  }
}