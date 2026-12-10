
output "rds_endpoint" {
  description = "Private PostgreSQL endpoint"
  value       = aws_db_instance.postgres.address
}

output "rds_identifier" {
  description = "PostgreSQL DB instance identifier"
  value       = aws_db_instance.postgres.identifier
}

output "rds_master_secret_arn" {
  description = "RDS-managed master credentials secret ARN"
  value       = aws_db_instance.postgres.master_user_secret[0].secret_arn
}

output "dynamodb_table_name" {
  description = "FinSecure DynamoDB table name"
  value       = aws_dynamodb_table.records.name
}

output "data_bucket_name" {
  description = "Encrypted application data bucket name"
  value       = aws_s3_bucket.data.id
}
output "dynamodb_table_arn" {
  description = "DynamoDB records table ARN"
  value       = aws_dynamodb_table.records.arn
}