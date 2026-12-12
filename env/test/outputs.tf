output "vpc_id" {
  description = "ID of the test VPC."
  value       = module.application_vpc.vpc_id
}

output "public_subnet_ids" {
  value = module.application_vpc.public_subnet_ids
}

output "private_subnet_ids" {
  value = module.application_vpc.private_subnet_ids
}