# AGENTS.md — AI Agent Guide

## Project Overview

This is the **environment configuration repo** for a production-ready AWS EKS platform built with Terraform and Terragrunt.

**Two-repo architecture:**
- `platform` (this repo) — Terragrunt environment compositions
- [`platform-infra-modules`](https://github.com/Orion83-h/platform-infra-modules) — versioned Terraform modules

### Active Deployment Structure

```
Environments/
├── root.hcl        # Global config + module_versions map
├── dev/
│   ├── env.hcl
│   └── <module>/terragrunt.hcl  (×11)
└── staging/
    ├── env.hcl
    └── <module>/terragrunt.hcl  (×11)
```

---

## Critical Architecture Patterns

### Module Versioning

All module versions are pinned in `Environments/root.hcl`:

```hcl
locals {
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
```

Each `terragrunt.hcl` consumes the pinned ref:

```hcl
terraform {
  source = "${local.root.locals.repo}//<module>?ref=${local.root.locals.module_versions.<key>}"
}
```

### Bump Rules

- **PATCH** — bug fix, no interface change (`eks-v1.0.1`)
- **MINOR** — backwards-compatible new variable/output (`eks-v1.1.0`)
- **MAJOR** — breaking variable rename, resource replacement, removal (`eks-v2.0.0`)

### Promotion Workflow

```
dev (eks-v1.2.0)  →  staging (eks-v1.1.0)  →  prod (eks-v1.0.0)
```

1. Merge module change to `platform-infra-modules`
2. Tag: `./scripts/tag-module.sh eks 1.2.0 "description"`
3. Update `Environments/root.hcl` → `eks = "eks-v1.2.0"`
4. PR → CI runs `terragrunt plan`
5. Merge + apply dev → soak → bump staging

The diff between `dev` and `staging` versions of `root.hcl` is your **environment delta report**.

---

## EKS Add-on Management Strategy

### Managed EKS Add-ons (AWS lifecycle)
- VPC CNI, CoreDNS, kube-proxy, Pod Identity Agent

### Helm-managed Add-ons (independent release cycles)
- Karpenter, Velero, Cert Manager, AWS Load Balancer Controller

### Terraform-managed Infrastructure
- VPC, EKS cluster, IAM, Security Groups, Bastion Host

---

## Deployment Order

```
1.  VPC
2.  Security Groups
3.  EKS
4.  EBS CSI Driver
5.  Karpenter
6.  Bastion Host
7.  Velero
8.  Cert Manager
9.  AWS Load Balancer Controller
10. Helm Applications
11. RBAC
```

---

## Pod Identity Architecture

Standardized on EKS Pod Identity for all AWS authentication.

**Consumers:** AWS Load Balancer Controller, EBS CSI Driver, External Secrets, Velero, Karpenter

---

## AWS Load Balancer Controller

- Installed via Helm, authenticated via EKS Pod Identity
- Subnet tags required:

```hcl
# Public subnets
"kubernetes.io/role/elb" = "1"

# Private subnets
"kubernetes.io/role/internal-elb" = "1"

# Both
"kubernetes.io/cluster/${var.eks_cluster_name}" = "owned"
```

---

## Resource Naming Convention

```hcl
"${var.environment}-${var.eks_cluster_name}"
```

Examples: `dev-rhino-cluster`, `staging-rhino-cluster`

---

## Remote State

- S3 backend with DynamoDB locking
- Encryption and versioning enabled
- Bucket: `${environment}-eks-platform-state`
- DynamoDB: `eks-platform-locks`

---

## Security Considerations

- Staging uses private-only endpoint (`endpoint_public_access = false`)
- KMS encryption for EBS and Kubernetes secrets
- Bastion host restricted to private subnet access

---

## Developer Workflows

```bash
# Deploy entire environment
cd Environments/dev
terragrunt run-all plan
terragrunt run-all apply

# Deploy single component
cd Environments/dev/eks
terragrunt plan
terragrunt apply

# Access cluster
aws eks update-kubeconfig --region us-east-1 --name dev-rhino-cluster
kubectl get nodes
```

## Troubleshooting

```bash
rm -rf .terragrunt-cache        # Clear cache
terragrunt show-parsed          # Inspect generated config
terragrunt graph-dependencies   # View dependency graph
terragrunt validate             # Validate config
```

---

## Key Files

| File | Purpose |
|------|---------|
| `Environments/root.hcl` | Global config, remote state, module version pins |
| `Environments/dev/env.hcl` | Dev environment variables |
| `Environments/staging/env.hcl` | Staging environment variables |
| `README.md` | Platform documentation |
| `DEPLOYMENT_GUIDE.md` | Step-by-step deployment |
| `CHECKLIST.md` | Pre/post-deployment validation |
