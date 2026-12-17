
terraform {
  required_version = ">= 1.17.3"

  required_providers {
    //from registry.terraform.io.
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}