include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  root                 = read_terragrunt_config(find_in_parent_folders("root.hcl"))
  env                  = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  environment          = local.env.locals.environment
  vpc_cidr             = local.env.locals.vpc_cidr
  private_subnet_cidrs = local.env.locals.private_subnet_cidrs
  public_subnet_cidrs  = local.env.locals.public_subnet_cidrs
  availability_zones   = local.env.locals.availability_zones
  eks_cluster_name     = local.env.locals.eks_cluster_name
  common_tags          = local.env.locals.common_tags
}

terraform {
  source = "${local.root.locals.repo}//vpc?ref=${local.root.locals.module_versions.vpc}"
}

inputs = {
  environment          = local.environment
  vpc_cidr             = local.vpc_cidr
  private_subnet_cidrs = local.private_subnet_cidrs
  public_subnet_cidrs  = local.public_subnet_cidrs
  availability_zones   = local.availability_zones
  eks_cluster_name     = local.eks_cluster_name
  common_tags          = local.common_tags
}
