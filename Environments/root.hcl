locals {
  env_vars    = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  environment = local.env_vars.locals.environment
  region      = local.env_vars.locals.region

  repo = "git::https://github.com/Orion83-h/platform-infra-modules.git"

  module_versions = {
    vpc                          = "vpc-v1.0.0"
    sec_grp                      = "sec_grp-v1.0.0"
    eks                          = "eks-v1.0.0"
    karpenter                    = "karpenter-v1.0.0"
    ebs_csi                      = "ebs-csi-v1.0.0"
    bastion_host                 = "bastion-host-v1.0.0"
    cert_manager                 = "cert-manager-v1.0.0"
    velero                       = "velero-v1.0.0"
    aws_load_balancer_controller = "aws-load-balancer-controller-v1.0.0"
    helm                         = "helm-v1.0.0"
    rbac                         = "rbac-v1.0.0"
  }
}

generate "backend" {
  path      = "backend.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
terraform {
  backend "s3" {}
}
EOF
}

remote_state {
  backend = "s3"
  config = {
    bucket         = "${local.environment}-eks-platform-state"
    key            = "${path_relative_to_include()}/terraform.tfstate"
    region         = local.region
    encrypt        = true
    dynamodb_table = "eks-platform-locks"
  }
}