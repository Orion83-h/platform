include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  root        = read_terragrunt_config(find_in_parent_folders("root.hcl"))
  env         = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  environment = local.env.locals.environment
  region      = local.env.locals.region
  common_tags = local.env.locals.common_tags
}

terraform {
  source = "${local.root.locals.repo}//velero?ref=${local.root.locals.module_versions.velero}"
}

dependency "eks" {
  config_path = "../eks"
  mock_outputs = {
    cluster_name = "staging-rhino-cluster"
  }
}

inputs = {
  environment           = local.environment
  cluster_name          = dependency.eks.outputs.cluster_name
  region                = local.region
  common_tags           = local.common_tags
  velero_namespace      = "velero"
  velero_service_account = "velero"
}
