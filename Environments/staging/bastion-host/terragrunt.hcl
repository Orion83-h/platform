include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  root             = read_terragrunt_config(find_in_parent_folders("root.hcl"))
  env              = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  environment      = local.env.locals.environment
  eks_cluster_name = local.env.locals.eks_cluster_name
  common_tags      = local.env.locals.common_tags
  instance_type    = local.env.locals.instance_type
}

terraform {
  source = "${local.root.locals.repo}//bastion-host?ref=${local.root.locals.module_versions.bastion_host}"
}

dependency "vpc" {
  config_path = "../vpc"
  mock_outputs = {
    private_subnet_ids = ["subnet-mock1"]
    vpc_id             = "vpc-mock"
  }
}

dependency "sec_grp" {
  config_path = "../sec_grp"
  mock_outputs = {
    bastion_security_group_id = "sg-mock"
  }
}

dependency "eks" {
  config_path = "../eks"
  mock_outputs = {
    cluster_name        = "mock-cluster"
    cluster_arn         = "arn:aws:eks:us-east-1:123456789012:cluster/mock-cluster"
    cluster_kms_key_arn = "arn:aws:kms:us-east-1:123456789012:key/mock-key"
  }
}

inputs = {
  environment       = local.environment
  subnet_id         = dependency.vpc.outputs.private_subnet_ids[0]
  vpc_id            = dependency.vpc.outputs.vpc_id
  security_group_id = dependency.sec_grp.outputs.bastion_security_group_id
  common_tags       = local.common_tags
  instance_type     = local.instance_type
  eks_cluster_name  = dependency.eks.outputs.cluster_name
  eks_cluster_arn   = dependency.eks.outputs.cluster_arn
  kms_key_arn       = dependency.eks.outputs.cluster_kms_key_arn
}
