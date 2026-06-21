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
  source = "${local.root.locals.repo}//sec_grp?ref=${local.root.locals.module_versions.sec_grp}"
}

dependency "vpc" {
  config_path = "../vpc"
  mock_outputs = {
    vpc_id = "vpc-mock"
  }
}

inputs = {
  environment      = local.environment
  vpc_id           = dependency.vpc.outputs.vpc_id
  common_tags      = local.common_tags
}
