# Example Terraform Variables File
# Copy and customize for your environment

# Development environment example
# environment           = "dev"
# eks_cluster_name      = "rhino-cluster"
# region                = "us-east-1"
# availability_zones    = ["us-east-1a", "us-east-1b"]

# VPC Configuration
# vpc_cidr              = "10.0.0.0/16"
# private_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
# public_subnet_cidrs   = ["10.0.101.0/24", "10.0.102.0/24"]

# EKS Configuration
# kubernetes_version    = "1.28"

# Node Configuration
# desired_size          = 2
# min_size              = 1
# max_size              = 5

# Tags
# common_tags = {
#   Environment = "dev"
#   ManagedBy   = "Terraform"
#   Project     = "eks-infrastructure"
#   CostCenter  = "engineering"
#   Owner       = "platform-team"
# }

# Staging environment example
# environment           = "staging"
# eks_cluster_name      = "rhino-cluster"
# region                = "us-east-1"
# availability_zones    = ["us-east-1a", "us-east-1b"]

# vpc_cidr              = "10.1.0.0/16"
# private_subnet_cidrs  = ["10.1.1.0/24", "10.1.2.0/24"]
# public_subnet_cidrs   = ["10.1.101.0/24", "10.1.102.0/24"]

# kubernetes_version    = "1.28"

# desired_size          = 3
# min_size              = 2
# max_size              = 10

# common_tags = {
#   Environment = "staging"
#   ManagedBy   = "Terraform"
#   Project     = "eks-infrastructure"
#   CostCenter  = "engineering"
#   Owner       = "platform-team"
# }
