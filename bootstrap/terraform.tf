
terraform {
  required_version = ">= 1.10, < 2.0"

  required_providers {
    //from registry.terraform.io.
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}