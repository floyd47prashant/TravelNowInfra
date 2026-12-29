variable "deployment_region" {
  description = "must match the load balancer's region"
  type = string
}

variable "project" {
  description = "name of the project"
  type = string
}

variable "domain_name" {
  description = "root domain delegated from .np registry i.e. prashantrawal.com.np"
  type = string
}