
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
  description = "FinSecure public subnet IDs"
  value       = module.network.public_subnet_ids
}

output "private_subnet_ids" {
  description = "FinSecure private subnet IDs"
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

output "security_kms_key_arn" {
  description = "Customer-managed KMS key ARN"
  value       = module.security.kms_key_arn
}

output "security_secret_arn" {
  description = "Development secret ARN"
  value       = module.security.secret_arn
}

output "security_application_role_arn" {
  description = "Application EC2 IAM role ARN"
  value       = module.security.application_role_arn
}

output "security_audit_bucket_name" {
  description = "Audit S3 bucket name"
  value       = module.security.audit_bucket_name
}

output "security_access_logs_bucket_name" {
  description = "S3 server access logs bucket name"
  value       = module.security.access_logs_bucket_name
}

output "security_cloudtrail_name" {
  description = "CloudTrail trail name"
  value       = module.security.cloudtrail_name
}

output "data_rds_endpoint" {
  description = "Private PostgreSQL endpoint"
  value       = module.data.rds_endpoint
}

output "data_rds_identifier" {
  description = "PostgreSQL DB instance identifier"
  value       = module.data.rds_identifier
}

output "data_rds_master_secret_arn" {
  description = "RDS-managed master credentials secret ARN"
  value       = module.data.rds_master_secret_arn
}

output "data_dynamodb_table_name" {
  description = "FinSecure DynamoDB table"
  value       = module.data.dynamodb_table_name
}

output "data_s3_bucket_name" {
  description = "Encrypted application data bucket"
  value       = module.data.data_bucket_name
}

output "eks_cluster_name" {
  description = "EKS cluster name"
  value       = module.eks.cluster_name
}

output "eks_cluster_arn" {
  description = "EKS cluster ARN"
  value       = module.eks.cluster_arn
}

output "eks_cluster_endpoint" {
  description = "EKS Kubernetes API endpoint"
  value       = module.eks.cluster_endpoint
}

output "eks_cluster_version" {
  description = "EKS Kubernetes version"
  value       = module.eks.cluster_version
}

output "eks_node_group_name" {
  description = "EKS managed node group name"
  value       = module.eks.node_group_name
}
output "eks_free_node_group_name" {
  description = "Free Tier eligible EKS worker node group name"
  value       = module.eks.free_node_group_name
}
output "day8_sqs_queue_name" {
  description = "Day 8 transaction event queue"
  value       = module.events.queue_name
}

output "day8_sqs_queue_url" {
  description = "Day 8 transaction event queue URL"
  value       = module.events.queue_url
}

output "day8_dlq_name" {
  description = "Day 8 transaction dead-letter queue"
  value       = module.events.dlq_name
}

output "day8_dlq_url" {
  description = "Day 8 transaction dead-letter queue URL"
  value       = module.events.dlq_url
}

output "day8_lambda_function_name" {
  description = "Day 8 transaction event processor"
  value       = module.events.lambda_function_name
}
