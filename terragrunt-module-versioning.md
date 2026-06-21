# Terragrunt Module Versioning Guide

## Tagging Convention

Use **per-module semantic tags** rather than a single repo-wide tag.
This lets `vpc` ship a patch without forcing a `karpenter` version bump.

```
<module>-v<MAJOR>.<MINOR>.<PATCH>

vpc-v1.0.0
eks-v1.0.0
karpenter-v1.2.0       # bumped independently
ebs-csi-v1.0.1         # patch only
bastion-host-v1.0.0
cert-manager-v1.0.0
velero-v1.1.0
aws-load-balancer-controller-v1.0.0
helm-v1.0.0
sec\_grp-v1.0.0
```

Bump rules:

* **PATCH** — bug fix, no interface change (`velero-v1.0.1`)
* **MINOR** — backwards-compatible new variable/output (`eks-v1.1.0`)
* **MAJOR** — breaking variable rename, resource replacement, removal (`eks-v2.0.0`)

\---

## Updated `terragrunt.hcl` Source Blocks

### `root.hcl` — pin the repo, expose a locals block

```hcl
# Environments/root.hcl
locals {
  # Single place to update when you cut a new module version.
  # Each key matches the infra-modules/ subdirectory name.
  module\_versions = {
    vpc                          = "vpc-v1.0.0"
    sec\_grp                      = "sec\_grp-v1.0.0"
    eks                          = "eks-v1.2.0"
    karpenter                    = "karpenter-v1.2.0"
    ebs\_csi                      = "ebs-csi-v1.0.1"
    bastion\_host                 = "bastion-host-v1.0.0"
    cert\_manager                 = "cert-manager-v1.0.0"
    velero                       = "velero-v1.1.0"
    aws\_load\_balancer\_controller = "aws-load-balancer-controller-v1.0.0"
    helm                         = "helm-v1.0.0"
  }

  repo = "git::https://github.com/<your-org>/platform.git"
}
```

### Per-module `terragrunt.hcl` — consume the pinned ref

Every workspace file follows the same pattern.
The `?ref=` value comes from `root.hcl`; the `//infra-modules/<name>` path matches
the directory inside the repo.

```hcl
# Environments/dev/vpc/terragrunt.hcl
include "root" {
  path = find\_in\_parent\_folders("root.hcl")
}

locals {
  root = read\_terragrunt\_config(find\_in\_parent\_folders("root.hcl"))
  env  = read\_terragrunt\_config(find\_in\_parent\_folders("env.hcl"))
}

terraform {
  source = "${local.root.locals.repo}//infra-modules/vpc?ref=${local.root.locals.module\_versions.vpc}"
}

inputs = merge(local.env.locals, {
  # vpc-specific overrides here
})
```

```hcl
# Environments/dev/eks/terragrunt.hcl
include "root" {
  path = find\_in\_parent\_folders("root.hcl")
}

locals {
  root = read\_terragrunt\_config(find\_in\_parent\_folders("root.hcl"))
  env  = read\_terragrunt\_config(find\_in\_parent\_folders("env.hcl"))
}

terraform {
  source = "${local.root.locals.repo}//infra-modules/eks?ref=${local.root.locals.module\_versions.eks}"
}

inputs = merge(local.env.locals, {
  # eks-specific overrides here
})
```

```hcl
# Environments/dev/karpenter/terragrunt.hcl
include "root" {
  path = find\_in\_parent\_folders("root.hcl")
}

locals {
  root = read\_terragrunt\_config(find\_in\_parent\_folders("root.hcl"))
  env  = read\_terragrunt\_config(find\_in\_parent\_folders("env.hcl"))
}

terraform {
  source = "${local.root.locals.repo}//infra-modules/karpenter?ref=${local.root.locals.module\_versions.karpenter}"
}

inputs = merge(local.env.locals, {
  # karpenter-specific overrides here
})
```

> Repeat the same pattern for `ebs-csi`, `bastion-host`, `cert-manager`,
> `velero`, `aws-load-balancer-controller`, and `helm`.

### Staging diverges only in `module\_versions`

```hcl
# Environments/staging/root.hcl  (or override block)
locals {
  module\_versions = {
    vpc                          = "vpc-v1.0.0"
    sec\_grp                      = "sec\_grp-v1.0.0"
    eks                          = "eks-v1.1.0"       # staging still on v1.1
    karpenter                    = "karpenter-v1.2.0"
    ebs\_csi                      = "ebs-csi-v1.0.1"
    bastion\_host                 = "bastion-host-v1.0.0"
    cert\_manager                 = "cert-manager-v1.0.0"
    velero                       = "velero-v1.0.0"    # staging on older velero
    aws\_load\_balancer\_controller = "aws-load-balancer-controller-v1.0.0"
    helm                         = "helm-v1.0.0"
  }
}
```

This gives you an explicit diff to review when promoting staging → prod.

\---

## Tag Helper Script

```bash
#!/usr/bin/env bash
# scripts/tag-module.sh
# Usage: ./scripts/tag-module.sh eks 1.2.0 "Add IRSA support for Karpenter"

set -euo pipefail

MODULE="${1:?Usage: tag-module.sh <module> <version> <message>}"
VERSION="${2:?}"
MESSAGE="${3:?}"
TAG="${MODULE}-v${VERSION}"

echo "Tagging ${TAG}: ${MESSAGE}"
git tag -a "${TAG}" -m "${MESSAGE}"
git push origin "${TAG}"
echo "Done. Update root.hcl: ${MODULE} = \\"${TAG}\\""
```

```bash
# Cut releases
./scripts/tag-module.sh vpc        1.0.0 "Initial VPC module release"
./scripts/tag-module.sh eks        1.0.0 "Initial EKS module release"
./scripts/tag-module.sh karpenter  1.2.0 "Add spot interruption handler SQS"
./scripts/tag-module.sh velero     1.1.0 "Add S3 IRSA hardening"
```

\---

## Promotion Workflow

```
dev (eks-v1.2.0)  →  staging (eks-v1.1.0)  →  prod (eks-v1.0.0)
                                                  (when prod lands)
```

1. Merge module change to `infra-modules/eks/`
2. Run `./scripts/tag-module.sh eks 1.2.0 "..."`
3. Update `Environments/dev/root.hcl` → `eks = "eks-v1.2.0"`
4. Open PR, CI runs `terragrunt plan` against dev
5. Merge + apply dev
6. Soak period ✓ → bump staging's `root.hcl` to `eks-v1.2.0`
7. Repeat for prod

The diff between `dev/root.hcl` and `staging/root.hcl` is your
**environment delta report** — one file, reviewable in any PR.

