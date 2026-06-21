include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  root             = read_terragrunt_config(find_in_parent_folders("root.hcl"))
  env              = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  environment      = local.env.locals.environment
  eks_cluster_name = local.env.locals.eks_cluster_name
  common_tags      = local.env.locals.common_tags
}

terraform {
  source = "${local.root.locals.repo}//rbac?ref=${local.root.locals.module_versions.rbac}"
}

dependency "eks" {
  config_path = "../eks"
  mock_outputs = {
    cluster_name           = "mock-cluster"
    cluster_endpoint       = "https://mock-endpoint.eks.us-east-1.amazonaws.com"
    cluster_ca_certificate = "bW9jaw=="
  }
}

inputs = {
  environment            = local.environment
  eks_cluster_name       = dependency.eks.outputs.cluster_name
  cluster_endpoint       = dependency.eks.outputs.cluster_endpoint
  cluster_ca_certificate = dependency.eks.outputs.cluster_ca_certificate
  namespaces             = ["default", "dev"]
  developer_role_arns    = [] # Populate with developer IAM role ARNs
  common_tags            = local.common_tags
}
