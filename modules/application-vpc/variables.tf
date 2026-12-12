variable "name" {
  description = "Name prefix applied to the VPC and its resources."
  type        = string

  validation {
    condition     = length(trimspace(var.name)) > 0
    error_message = "name must not be empty."
  }
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the VPC."
  type        = string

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
  description = "Create NAT gateways for private subnet egress. NAT gateways incur ongoing charges."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to all supported resources."
  type        = map(string)
  default     = {}
}