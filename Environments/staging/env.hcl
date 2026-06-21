locals {
  environment     = "staging"
  eks_cluster_name = "rhino-cluster"
  region          = "us-east-1"
  availability_zones = ["us-east-1a", "us-east-1b"]

  instance_types   = ["t3.large"]
  instance_type    = "t3.large"
  
  # VPC Configuration
  vpc_cidr           = "10.1.0.0/16"
  private_subnet_cidrs = ["10.1.1.0/24", "10.1.2.0/24"]
  public_subnet_cidrs = ["10.1.101.0/24", "10.1.102.0/24"]
  
  # EKS Configuration
  kubernetes_version      = "1.34"
  endpoint_private_access = true
  endpoint_public_access  = false

  # Managed add-on versions (compatible with kubernetes_version 1.34)
  addon_version_pod_identity = "v1.3.4-eksbuild.1"
  addon_version_vpc_cni      = "v1.20.3-eksbuild.1"
  addon_version_coredns      = "v1.12.4-eksbuild.1"
  addon_version_kube_proxy   = "v1.34.0-eksbuild.4"
  
  # Helm chart versions
  argocd_chart_version     = "7.7.0"
  prometheus_chart_version = "51.5.3"

  # Node configuration
  desired_size = 3
  min_size     = 2
  max_size     = 10
  
  # Tags
  common_tags = {
    Environment = "staging"
    ManagedBy   = "Terraform"
    Project     = "eks-infrastructure"
  }
}
