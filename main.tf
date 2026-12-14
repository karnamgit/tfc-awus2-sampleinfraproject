provider "aws" {
  region = var.aws_region
}

module "vpc" {
  source  = "terrakube-reg.localhost/simple/vpc/aws"
  version = "2.0.0"

  name              = "${var.project_name}-${var.environment}"
  vpc_cidr          = var.vpc_cidr
  subnet_cidr       = var.subnet_cidr
  availability_zone = var.availability_zone
  instance_type     = var.instance_type

  tags = merge(var.tags, {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terrakube"
  })
}
