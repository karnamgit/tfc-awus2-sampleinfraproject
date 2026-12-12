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

variable "availability_zone_count" {
  description = "Number of available AZs to use for public and private subnets."
  type        = number
  default     = 2

  validation {
    condition     = var.availability_zone_count >= 1 && var.availability_zone_count <= 3 && floor(var.availability_zone_count) == var.availability_zone_count
    error_message = "availability_zone_count must be an integer from 1 through 3."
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