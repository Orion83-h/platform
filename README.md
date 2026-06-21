# EKS Platform — Environment Configuration

This repository contains the Terragrunt environment compositions for a production-ready, highly available AWS EKS platform.

> **Terraform modules live in a separate repo:**
> [`platform-infra-modules`](https://github.com/Orion83-h/platform-infra-modules)

## Repository Layout

```
platform/                         # This repo — environment config only
├── Environments/
│   ├── root.hcl                  # Global Terragrunt config + module version pins
│   ├── dev/
│   │   ├── env.hcl               # Dev-specific variables
│   │   ├── vpc/
│   │   ├── sec_grp/
│   │   ├── eks/
│   │   ├── karpenter/
│   │   ├── ebs-csi/
│   │   ├── bastion-host/
│   │   ├── cert-manager/
│   │   ├── velero/
│   │   ├── aws-load-balancer-controller/
│   │   ├── helm/
│   │   └── rbac/
│   └── staging/
│       ├── env.hcl               # Staging-specific variables
│       └── [same structure as dev]
└── scripts/                      # Helper scripts (tag-module.sh lives in modules repo)
```

## Architecture

- Multi-AZ Amazon EKS Cluster
- Karpenter node autoscaling
- EBS CSI Driver
- AWS Load Balancer Controller
- EKS Pod Identity for workload authentication
- Cert Manager
- Velero backup and restore
- Bastion Host (Ubuntu 24.04 LTS)
- Secure VPC networking

## Module Versioning

Module versions are pinned in `Environments/root.hcl` under `locals.module_versions`.

Each module is versioned independently using git tags in the `platform-infra-modules` repo:

```
vpc-v1.0.0
eks-v1.0.0
karpenter-v1.0.0
...
```

To bump a module version:
1. Make changes in `platform-infra-modules`
2. Run `./scripts/tag-module.sh <module> <new-version> "<message>"`
3. Update the version in `Environments/root.hcl` (or `Environments/staging/root.hcl` for staging-only)
4. Open a PR — the diff in `root.hcl` is your environment delta report

## Deployment Order

Terragrunt respects dependencies automatically:

1. VPC
2. Security Groups
3. EKS Cluster
4. EBS CSI Driver
5. Karpenter
6. Bastion Host
7. Velero
8. Cert Manager
9. AWS Load Balancer Controller
10. Helm applications
11. RBAC

## Quick Start

### Prerequisites

- Terraform >= 1.0
- Terragrunt >= 0.45
- AWS CLI configured
- kubectl

### Deploy Development Environment

```bash
cd Environments/dev
terragrunt run-all plan
terragrunt run-all apply
```

### Deploy Individual Component

```bash
cd Environments/dev/eks
terragrunt plan
terragrunt apply
```

### Access Cluster

```bash
aws eks update-kubeconfig \
  --region us-east-1 \
  --name dev-rhino-cluster

kubectl get nodes
kubectl get pods -A
```

## Environment Variables

### Development (`dev/env.hcl`)
- VPC CIDR: `10.0.0.0/16`
- Kubernetes: `1.34`
- Desired nodes: 2 | Min: 1 | Max: 5
- Instance type: `t3.medium`

### Staging (`staging/env.hcl`)
- VPC CIDR: `10.1.0.0/16`
- Kubernetes: `1.34`
- Desired nodes: 3 | Min: 2 | Max: 10
- Instance type: `t3.large`

## Remote State

| Resource  | Name |
|-----------|------|
| S3 Bucket | `dev-eks-platform-state` |         
`staging-eks-platform-state` |
| S3 Bucket | `dev-eks-platform-state` |         `   
| DynamoDB Table | `eks-platform-locks` |

## Design Principles

- Terraform modules are environment-agnostic and live in `platform-infra-modules`
- Environment-specific values belong in `env.hcl`
- Module versions are pinned per-module, not per-repo
- Dependencies are declared explicitly through Terragrunt
- All resources use `${environment}-` prefixed names

## Key Files

| File | Purpose |
|------|---------|
| `Environments/root.hcl` | Global config, remote state, module version pins |
| `Environments/dev/env.hcl` | Dev environment variables |
| `Environments/staging/env.hcl` | Staging environment variables |
| `DEPLOYMENT_GUIDE.md` | Step-by-step deployment instructions |
| `QUICK_REFERENCE.md` | Common commands |
| `CHECKLIST.md` | Pre/post-deployment validation |
