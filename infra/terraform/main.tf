
locals {
  project_name = "finsecure-cloud"
}

module "network" {
  source = "./modules/network"

  project_name         = local.project_name
  environment          = var.environment
  vpc_cidr             = var.vpc_cidr
  availability_zones   = var.availability_zones
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  enable_nat_gateway   = var.enable_nat_gateway
}

module "security" {
  source = "./modules/security"

  project_name = local.project_name
  environment  = var.environment
}

module "data" {
  source = "./modules/data"

  project_name                  = local.project_name
  environment                   = var.environment
  vpc_id                        = module.network.vpc_id
  private_subnet_ids            = module.network.private_subnet_ids
  application_security_group_id = module.network.application_security_group_id
  kms_key_arn                   = module.security.kms_key_arn
}

module "eks" {
  source = "./modules/eks"

  project_name       = local.project_name
  environment        = var.environment
  vpc_id             = module.network.vpc_id
  private_subnet_ids = module.network.private_subnet_ids

  public_access_cidrs = var.eks_public_access_cidrs
  cluster_version     = var.eks_cluster_version
  instance_type       = var.eks_instance_type
}
module "events" {
  source = "./modules/events"

  project_name        = local.project_name
  environment         = var.environment
  dynamodb_table_name = module.data.dynamodb_table_name
  dynamodb_table_arn  = module.data.dynamodb_table_arn
  kms_key_arn         = module.security.kms_key_arn
}
