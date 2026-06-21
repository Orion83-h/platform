include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  root        = read_terragrunt_config(find_in_parent_folders("root.hcl"))
  env         = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  environment = local.env.locals.environment
  common_tags = local.env.locals.common_tags
}

terraform {
  source = "${local.root.locals.repo}//cert-manager?ref=${local.root.locals.module_versions.cert_manager}"
}

dependency "eks" {
  config_path = "../eks"
  mock_outputs = {
    cluster_name = "staging-rhino-cluster"
  }
}

inputs = {
  environment  = local.environment
  cluster_name = dependency.eks.outputs.cluster_name
  common_tags  = local.common_tags
}
