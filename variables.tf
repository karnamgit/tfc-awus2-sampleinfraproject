variable "aws_region" {
  description = "AWS region where the application VPC will be created."
  type        = string
  default     = "us-west-2"
}

variable "project_name" {
  description = "Short project and application name used in resource tags and names."
  type        = string
  default     = "sample-app"

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{1,30}$", var.project_name))
    error_message = "project_name must be 2-31 lowercase letters, numbers, or hyphens and start with a letter or number."
  }
}

variable "environment" {
  description = "Environment name applied to resource tags."
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the application VPC."
  type        = string
  default     = "10.80.0.0/16"

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "vpc_cidr must be a valid IPv4 CIDR block."
  }
}

variable "subnet_cidrs" {
  description = "Explicit public and private subnet CIDRs. Each list entry maps to a sorted available AZ."
  type = object({
    public  = list(string)
    private = list(string)
  })

  validation {
    condition = (
      length(var.subnet_cidrs.public) >= 1 &&
      length(var.subnet_cidrs.public) <= 3 &&
      length(var.subnet_cidrs.public) == length(var.subnet_cidrs.private) &&
      alltrue([for cidr in concat(var.subnet_cidrs.public, var.subnet_cidrs.private) : can(cidrhost(cidr, 0))])
    )
    error_message = "Provide one to three valid IPv4 CIDRs in each subnet list, with the same number of public and private subnets."
  }
}

variable "enable_nat_gateway" {
  description = "Create NAT gateway resources for private subnet egress. NAT gateways incur ongoing hourly and data-processing charges."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Additional tags applied to resources."
  type        = map(string)
  default     = {}
}