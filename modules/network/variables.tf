
variable "name" {
  description = "name of the vpc"
  type        = string
}

variable "cidr_block" {
  description = "main IP range"
  type        = string

  validation {
    condition     = can(cidrhost(var.cidr_block, 0))
    error_message = "cidr_block must be a valid CIDR, e.g. 10.10.0.0/16."
  }
}

variable "num_of_az" {
  description = "num of AZs to spread subnets"
  type        = number
  default     = 2

  validation {
    condition     = var.num_of_az >= 2 && var.num_of_az <= 3
    error_message = "az cannot be less than 2 or more than 3"
  }
}

variable "nat_mode" {
  description = "none = no private internet, single = one shared NAT, one_per_az = one NAT per AZ"
  type        = string

  validation {
    condition     = contains(["none", "single", "one_per_az"], var.nat_mode)
    error_message = "nat_mode must be either none, single or one_per_az"
  }
}

variable "tags" {
  description = "extra tags for all the resources"
  type        = map(string)
  default     = {}
}