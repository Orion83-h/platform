include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  root                    = read_terragrunt_config(find_in_parent_folders("root.hcl"))
  env                     = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  environment             = local.env.locals.environment
  eks_cluster_name        = local.env.locals.eks_cluster_name
  kubernetes_version      = local.env.locals.kubernetes_version
  desired_size            = local.env.locals.desired_size
  min_size                = local.env.locals.min_size
  max_size                = local.env.locals.max_size
  instance_types          = local.env.locals.instance_types
  endpoint_private_access    = local.env.locals.endpoint_private_access
  endpoint_public_access     = local.env.locals.endpoint_public_access
  addon_version_pod_identity = local.env.locals.addon_version_pod_identity
  addon_version_vpc_cni      = local.env.locals.addon_version_vpc_cni
  addon_version_coredns      = local.env.locals.addon_version_coredns
  addon_version_kube_proxy   = local.env.locals.addon_version_kube_proxy
  common_tags                = local.env.locals.common_tags
}

terraform {
  source = "${local.root.locals.repo}//eks?ref=${local.root.locals.module_versions.eks}"
}

dependency "vpc" {
  config_path = "../vpc"
  mock_outputs = {
    private_subnet_ids = ["subnet-mock1", "subnet-mock2"]
    vpc_id             = "vpc-mock"
  }
}

dependency "sec_grp" {
  config_path = "../sec_grp"
  mock_outputs = {
    cluster_security_group_id = "sg-mock"
  }
}

inputs = {
  environment               = local.environment
  eks_cluster_name          = local.eks_cluster_name
  kubernetes_version        = local.kubernetes_version
  subnet_ids                = dependency.vpc.outputs.private_subnet_ids
  vpc_id                    = dependency.vpc.outputs.vpc_id
  cluster_security_group_id = dependency.sec_grp.outputs.cluster_security_group_id
  desired_size              = local.desired_size
  min_size                  = local.min_size
  max_size                  = local.max_size
  instance_types            = local.instance_types
  endpoint_private_access    = local.endpoint_private_access
  endpoint_public_access     = local.endpoint_public_access
  addon_version_pod_identity = local.addon_version_pod_identity
  addon_version_vpc_cni      = local.addon_version_vpc_cni
  addon_version_coredns      = local.addon_version_coredns
  addon_version_kube_proxy   = local.addon_version_kube_proxy
  common_tags                = local.common_tags
}
