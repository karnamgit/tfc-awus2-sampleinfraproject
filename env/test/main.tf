provider "aws" {
  region = var.aws_region
}

module "application_vpc" {
  source = "../../modules/application-vpc"

  name               = "${var.project_name}-${var.environment}"
  vpc_cidr           = var.vpc_cidr
  subnet_cidrs       = var.subnet_cidrs
  enable_nat_gateway = var.enable_nat_gateway
  tags = merge(var.tags, {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terrakube"
  })
}