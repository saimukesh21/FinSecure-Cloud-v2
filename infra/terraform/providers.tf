provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "FinSecure-Cloud"
      Environment = var.environment
      ManagedBy   = "Terraform"
    }
  }
}