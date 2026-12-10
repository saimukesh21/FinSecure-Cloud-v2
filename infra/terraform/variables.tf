
variable "aws_region" {
  description = "AWS deployment region"
  type        = string
  default     = "ap-south-2"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "FinSecure VPC CIDR"
  type        = string
  default     = "10.20.0.0/16"
}

variable "availability_zones" {
  description = "Two available Availability Zones"
  type        = list(string)
  default     = ["ap-south-2a", "ap-south-2b"]
}

variable "public_subnet_cidrs" {
  description = "Public subnet CIDRs"
  type        = list(string)
  default     = ["10.20.1.0/24", "10.20.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "Private subnet CIDRs"
  type        = list(string)
  default     = ["10.20.11.0/24", "10.20.12.0/24"]
}

variable "enable_nat_gateway" {
  description = "Enable the shared NAT Gateway required for private internet egress"
  type        = bool
  default     = true
}

variable "eks_public_access_cidrs" {
  description = "Public IP CIDRs allowed to access the EKS Kubernetes API"
  type        = list(string)
  default     = ["49.37.215.16/32"]
}

variable "eks_cluster_version" {
  description = "EKS Kubernetes version"
  type        = string
  default     = "1.37"
}

variable "eks_instance_type" {
  description = "EKS managed worker node instance type"
  type        = string
  default     = "t3.medium"
}
