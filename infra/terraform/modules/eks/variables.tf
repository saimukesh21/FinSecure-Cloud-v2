
variable "project_name" {
  description = "Project name."
  type        = string
}

variable "environment" {
  description = "Deployment environment."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID for the EKS cluster."
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for EKS."
  type        = list(string)
}

variable "public_access_cidrs" {
  description = "CIDRs allowed to access the public Kubernetes API endpoint."
  type        = list(string)
}

variable "cluster_version" {
  description = "EKS Kubernetes version."
  type        = string
  default     = "1.37"
}

variable "instance_type" {
  description = "Original EKS worker instance type. Retained to preserve the existing node group."
  type        = string
  default     = "t3.medium"
}

variable "free_instance_type" {
  description = "Free Tier eligible EKS worker instance type."
  type        = string
  default     = "t3.small"
}
