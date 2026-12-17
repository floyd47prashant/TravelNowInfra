
variable "deployment_region" {
  description = "state bucket created in mumbai region"
  type        = string
  default     = "ap-south-1"
}

variable "project" {
  description = "name of the project"
  type        = string
}

variable "environment" {
  description = "environment = production"
  type        = string
}

variable "state_bucket_name" {
  description = "globally unique s3 bucket name for terraform state"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9.-]{1,61}[a-z0-9]$", var.state_bucket_name))
    error_message = "Bucket name must be 3-63 characters: lowercase letters, numbers, dots and hyphens only, starting and ending with a letter or number."
  }
}

