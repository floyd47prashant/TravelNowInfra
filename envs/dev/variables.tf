
variable "deployment_region" {
  description = "state bucket created in mumbai region"
  type = string
  default = "ap-south-1"
}

variable "project" {
  description = "name of the project"
  type = string
}

variable "environment" {
  description = "environment dev"
  type = string
  
  validation {
    condition = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging or prod."
  }
}
