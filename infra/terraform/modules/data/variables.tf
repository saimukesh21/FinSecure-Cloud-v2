
variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "vpc_id" {
  description = "Project VPC ID"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs across two Availability Zones"
  type        = list(string)
}

variable "application_security_group_id" {
  description = "Application security group allowed to access data services"
  type        = string
}

variable "kms_key_arn" {
  description = "Existing customer-managed KMS key ARN"
  type        = string
}
