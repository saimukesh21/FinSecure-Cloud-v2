
output "kms_key_arn" {
  description = "Customer-managed KMS key ARN"
  value       = aws_kms_key.finsecure.arn
}

output "kms_key_id" {
  description = "Customer-managed KMS key ID"
  value       = aws_kms_key.finsecure.key_id
}

output "secret_arn" {
  description = "Secrets Manager application secret ARN"
  value       = aws_secretsmanager_secret.application.arn
}

output "application_role_arn" {
  description = "Application EC2 IAM role ARN"
  value       = aws_iam_role.application.arn
}

output "application_boundary_arn" {
  description = "Application IAM permission boundary ARN"
  value       = aws_iam_policy.application_boundary.arn
}

output "audit_bucket_name" {
  description = "Audit S3 bucket name"
  value       = aws_s3_bucket.audit.id
}

output "access_logs_bucket_name" {
  description = "S3 server access logs bucket name"
  value       = aws_s3_bucket.access_logs.id
}

output "cloudtrail_name" {
  description = "CloudTrail management trail name"
  value       = aws_cloudtrail.management.name
}

output "config_recorder_name" {
  description = "AWS Config recorder name"
  value       = aws_config_configuration_recorder.main.name
}
