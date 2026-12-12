variable "project_name" {
  description = "Application name used in resource names and tags."
  type        = string
}

variable "environment" {
  description = "Environment name."
  type        = string
}

variable "aws_region" {
  description = "AWS region for this environment."
  type        = string
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for this environment's VPC."
  type        = string
}

variable "subnet_cidrs" {
  description = "Explicit public and private subnet CIDRs."
  type = object({
    public  = list(string)
    private = list(string)
  })
}

variable "enable_nat_gateway" {
  description = "Whether private subnets need paid NAT gateway egress."
  type        = bool
}

variable "tags" {
  description = "Additional resource tags."
  type        = map(string)
  default     = {}
}