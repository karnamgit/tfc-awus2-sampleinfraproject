provider "aws" {
  region = var.aws_region
}

data "aws_availability_zones" "available" {
  state = "available"

  filter {
    name   = "zone-type"
    values = ["availability-zone"]
  }
}

locals {
  availability_zones = slice(
    sort(data.aws_availability_zones.available.names),
    0,
    length(var.subnet_cidrs.public)
  )

  public_subnet_cidrs = {
    for index, zone in local.availability_zones : zone => var.subnet_cidrs.public[index]
  }

  private_subnet_cidrs = {
    for index, zone in local.availability_zones : zone => var.subnet_cidrs.private[index]
  }

  common_tags = merge(var.tags, {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  })
}

module "vpc" {
  source  = "terrakube-reg.localhost/simple/vpc/aws"
  version = "1.0.0"

  name                 = "${var.project_name}-${var.environment}"
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = local.public_subnet_cidrs
  private_subnet_cidrs = local.private_subnet_cidrs
  enable_nat_gateway   = var.enable_nat_gateway
  single_nat_gateway   = true
  tags                 = local.common_tags
}