variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "dynamodb_table_name" {
  type = string
}

variable "dynamodb_table_arn" {
  type = string
}

variable "kms_key_arn" {
  description = "Existing application KMS key ARN used by DynamoDB"
  type        = string
}