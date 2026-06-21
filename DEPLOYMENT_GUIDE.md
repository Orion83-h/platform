# EKS Platform Deployment Guide

## Prerequisites

- Terraform >= 1.0
- Terragrunt >= 0.45
- AWS CLI >= 2.0 configured (`aws configure`)
- kubectl
- Git access to both repos:
  - `platform` (this repo)
  - `platform-infra-modules`

## AWS Account Preparation

```bash
# Verify credentials
aws sts get-caller-identity

# Create S3 state bucket
aws s3 mb s3://dev-eks-platform-state --region us-east-1
aws s3api put-bucket-versioning \
  --bucket dev-eks-platform-state \
  --versioning-configuration Status=Enabled

# Create DynamoDB lock table
aws dynamodb create-table \
  --table-name eks-platform-locks \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region us-east-1
```

## Initial Setup

### 1. Clone the repos

```bash
git clone https://github.com/Orion83-h/platform.git
git clone https://github.com/Orion83-h/platform-infra-modules.git
```

### 2. Verify module tags exist

```bash
cd platform-infra-modules
git tag --list | sort
```

All 11 module tags (`vpc-v1.0.0`, `eks-v1.0.0`, etc.) must be present before deploying.

### 3. Review environment variables

Edit `Environments/dev/env.hcl` to confirm:
- VPC CIDR doesn't conflict with existing infrastructure
- AWS region is correct
- Kubernetes version is supported in region

## Deployment

### Full Environment

```bash
cd Environments/dev
terragrunt run-all plan
terragrunt run-all apply
```

### Individual Components (in order)

```bash
# 1. VPC
cd Environments/dev/vpc && terragrunt apply

# 2. Security Groups
cd ../sec_grp && terragrunt apply

# 3. EKS (~10-15 minutes)
cd ../eks && terragrunt apply

# 4. EBS CSI
cd ../ebs-csi && terragrunt apply

# 5. Karpenter
cd ../karpenter && terragrunt apply

# 6. Bastion Host
cd ../bastion-host && terragrunt apply

# 7. Velero
cd ../velero && terragrunt apply

# 8. Cert Manager
cd ../cert-manager && terragrunt apply

# 9. AWS Load Balancer Controller
cd ../aws-load-balancer-controller && terragrunt apply

# 10. Helm
cd ../helm && terragrunt apply

# 11. RBAC
cd ../rbac && terragrunt apply
```

## Post-Deployment

### Configure kubectl

```bash
aws eks update-kubeconfig \
  --region us-east-1 \
  --name dev-rhino-cluster

kubectl cluster-info
kubectl get nodes
kubectl get pods -A
```

### Verify system pods

```bash
kubectl get pods -n kube-system
kubectl get daemonsets -n kube-system
```

## Deploying to Staging

```bash
cd Environments/staging
terragrunt run-all plan
terragrunt run-all apply
```

Staging uses the same module versions as dev by default. To run staging on a different version, update `Environments/staging/root.hcl`.

## Upgrading a Module

```bash
# 1. Make changes in platform-infra-modules and push

# 2. Tag the new version
cd /path/to/platform-infra-modules
./scripts/tag-module.sh eks 1.1.0 "Description of change"

# 3. Update root.hcl in platform repo
# Edit Environments/root.hcl:
#   eks = "eks-v1.1.0"

# 4. Plan and apply
cd /path/to/platform/Environments/dev/eks
terragrunt plan
terragrunt apply
```

## Destroy Infrastructure

```bash
# Reverse order of deployment
cd Environments/dev

cd rbac && terragrunt destroy && cd ..
cd helm && terragrunt destroy && cd ..
cd aws-load-balancer-controller && terragrunt destroy && cd ..
cd cert-manager && terragrunt destroy && cd ..
cd velero && terragrunt destroy && cd ..
cd bastion-host && terragrunt destroy && cd ..
cd karpenter && terragrunt destroy && cd ..
cd ebs-csi && terragrunt destroy && cd ..
cd eks && terragrunt destroy && cd ..
cd sec_grp && terragrunt destroy && cd ..
cd vpc && terragrunt destroy && cd ..
```

## Troubleshooting

### State lock
```bash
terraform force-unlock <lock-id>
```

### Module source not found
Verify the git tag exists in `platform-infra-modules`:
```bash
cd /path/to/platform-infra-modules
git tag --list | grep <module>
```

### EKS cluster not ready
```bash
aws eks describe-cluster \
  --name dev-rhino-cluster \
  --region us-east-1 \
  --query 'cluster.status'
```

### Nodes not joining
```bash
aws eks describe-nodegroup \
  --cluster-name dev-rhino-cluster \
  --nodegroup-name dev-rhino-cluster-node-group \
  --region us-east-1
```

### Clear Terragrunt cache
```bash
rm -rf .terragrunt-cache
```
