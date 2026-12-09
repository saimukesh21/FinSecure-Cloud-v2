
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "s3" {
    bucket       = "finsecure-terraform-state-615609072851-ap-south-2"
    key          = "finsecure-cloud/dev/terraform.tfstate"
    region       = "ap-south-2"
    encrypt      = true
    kms_key_id   = "arn:aws:kms:ap-south-2:615609072851:key/1ff763b7-45ab-4240-a4ac-3fa8f69bf287"
    use_lockfile = true
  }
}
