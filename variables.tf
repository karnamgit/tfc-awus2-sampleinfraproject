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
  description = "IPv4 CIDR block for the VPC."
  type        = string
}

variable "subnet_cidr" {
  description = "IPv4 CIDR block for the subnet."
  type        = string
}

variable "availability_zone" {
  description = "Availability zone for the subnet."
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for the VM."
  type        = string
  default     = "t3.micro"
}

variable "tags" {
  description = "Additional resource tags."
  type        = map(string)
  default     = {}
}
