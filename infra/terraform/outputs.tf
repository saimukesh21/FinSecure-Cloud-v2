
output "project_name" {
  description = "FinSecure Cloud project name"
  value       = local.project_name
}

output "aws_region" {
  description = "Configured AWS region"
  value       = var.aws_region
}

output "environment" {
  description = "Deployment environment"
  value       = var.environment
}

output "vpc_id" {
  description = "FinSecure VPC ID"
  value       = module.network.vpc_id
}

output "vpc_cidr" {
  description = "FinSecure VPC CIDR"
  value       = module.network.vpc_cidr
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = module.network.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = module.network.private_subnet_ids
}

output "application_security_group_id" {
  description = "Application security group ID"
  value       = module.network.application_security_group_id
}

output "nat_gateway_id" {
  description = "NAT Gateway ID, if enabled"
  value       = module.network.nat_gateway_id
}

