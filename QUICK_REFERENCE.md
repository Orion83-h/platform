# Quick Reference

## Repository Structure

```
platform/                          # This repo — environment config
├── Environments/
│   ├── root.hcl                   # Global config + module version pins
│   ├── dev/
│   │   ├── env.hcl
│   │   └── <module>/terragrunt.hcl
│   └── staging/
│       ├── env.hcl
│       └── <module>/terragrunt.hcl
└── scripts/

platform-infra-modules/            # Separate repo — versioned Terraform modules
├── vpc/
├── sec_grp/
├── eks/
├── karpenter/
├── ebs-csi/
├── bastion-host/
├── cert-manager/
├── velero/
├── aws-load-balancer-controller/
├── helm/
├── rbac/
└── scripts/tag-module.sh
```

## Common Commands

### Initialize
```bash
cd Environments/dev
terragrunt init
```

### Validate
```bash
cd Environments/dev
terragrunt validate
```

### Plan All Components
```bash
cd Environments/dev
terragrunt run-all plan
```

### Apply All Components
```bash
cd Environments/dev
terragrunt run-all apply
```

### Plan / Apply Single Component
```bash
cd Environments/dev/eks
terragrunt plan
terragrunt apply
```

### View Dependencies
```bash
cd Environments/dev
terragrunt graph-dependencies
```

### Get Component Outputs
```bash
cd Environments/dev/vpc
terragrunt output
```

### Clear Cache
```bash
rm -rf .terragrunt-cache
```

## Module Versioning

### Bump a module version (run in platform-infra-modules)
```bash
./scripts/tag-module.sh <module> <version> "<message>"

# Examples
./scripts/tag-module.sh eks 1.1.0 "Add IRSA support"
./scripts/tag-module.sh vpc 1.0.1 "Fix NAT gateway tags"
```

### Update pinned version
Edit `Environments/root.hcl` (or `Environments/staging/root.hcl` for staging-only):
```hcl
module_versions = {
  eks = "eks-v1.1.0"   # bumped
  ...
}
```

## AWS CLI

### Update kubeconfig
```bash
aws eks update-kubeconfig \
  --region us-east-1 \
  --name dev-rhino-cluster
```

### Get Cluster Info
```bash
aws eks describe-cluster \
  --name dev-rhino-cluster \
  --region us-east-1
```

### List Add-ons
```bash
aws eks list-addons \
  --cluster-name dev-rhino-cluster \
  --region us-east-1
```

## kubectl

```bash
kubectl cluster-info
kubectl get nodes
kubectl get pods -A
kubectl get pods -n kube-system
kubectl get events -n kube-system --sort-by='.lastTimestamp'
```

## Environment Values

### Development
- VPC CIDR: `10.0.0.0/16`
- Kubernetes: `1.34`
- Nodes: desired 2 | min 1 | max 5
- Instance: `t3.medium`

### Staging
- VPC CIDR: `10.1.0.0/16`
- Kubernetes: `1.34`
- Nodes: desired 3 | min 2 | max 10
- Instance: `t3.large`

## Resource Naming

```
${environment}-${resource}

dev-rhino-cluster
dev-vpc
dev-karpenter-role
dev-velero-backups-<account-id>
```

## Remote State

- S3: `${environment}-eks-platform-state`
- DynamoDB: `eks-platform-locks`

## Deployment Order

1. VPC
2. Security Groups
3. EKS
4. EBS CSI Driver
5. Karpenter
6. Bastion Host
7. Velero
8. Cert Manager
9. AWS Load Balancer Controller
10. Helm Applications
11. RBAC

## Troubleshooting

```bash
# State lock
terraform force-unlock <lock-id>

# Re-initialize
rm -rf .terraform && terragrunt init

# Inspect config
terragrunt show-parsed

# Dependency graph
terragrunt graph-dependencies
```

## References

- [Terragrunt Docs](https://terragrunt.gruntwork.io/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS EKS Docs](https://docs.aws.amazon.com/eks/)
- [EKS Best Practices](https://aws.github.io/aws-eks-best-practices/)
