# Deployment Checklist

## Pre-Deployment

### Tools
- [ ] Terraform >= 1.0 installed
- [ ] Terragrunt >= 0.45 installed
- [ ] AWS CLI configured (`aws sts get-caller-identity` works)
- [ ] kubectl installed
- [ ] Git access to `platform` and `platform-infra-modules` repos

### AWS Account
- [ ] IAM permissions verified for: EC2, VPC, EKS, IAM, KMS, S3, DynamoDB, CloudWatch
- [ ] S3 state bucket created (`dev-eks-platform-state`)
- [ ] DynamoDB lock table created (`eks-platform-locks`)

### Repository
- [ ] `Environments/root.hcl` — module versions pinned
- [ ] `Environments/dev/env.hcl` — values reviewed
- [ ] `Environments/staging/env.hcl` — values reviewed
- [ ] All 11 module tags present in `platform-infra-modules` (`git tag --list | sort`)
- [ ] VPC CIDRs don't conflict with existing infrastructure

### Validation
- [ ] `terragrunt validate` passes in `Environments/dev`
- [ ] `terragrunt run-all plan` reviewed for expected resources

---

## Post-Deployment Validation

### VPC
- [ ] VPC created with correct CIDR
- [ ] Public and private subnets created
- [ ] NAT Gateways created (one per AZ)
- [ ] Subnets tagged with Kubernetes discovery tags:
  - [ ] `kubernetes.io/cluster/dev-rhino-cluster = owned`
  - [ ] `kubernetes.io/role/elb = 1` (public)
  - [ ] `kubernetes.io/role/internal-elb = 1` (private)

### Security Groups
- [ ] Cluster, node, and bastion security groups created
- [ ] Rules allow correct intra-cluster traffic

### EKS Cluster
- [ ] Cluster status is `ACTIVE`
- [ ] Managed add-ons installed: VPC CNI, CoreDNS, kube-proxy, Pod Identity Agent
- [ ] Node group status is `ACTIVE`
- [ ] Nodes in `Ready` state (`kubectl get nodes`)

### IAM
- [ ] Karpenter role created
- [ ] EBS CSI role created
- [ ] Velero role created
- [ ] Cert Manager role created
- [ ] ALB Controller role created

### Bastion Host
- [ ] EC2 instance running
- [ ] Reachable via SSH or SSM

### Velero
- [ ] S3 bucket created (`dev-velero-backups-<account-id>`)
- [ ] Versioning and encryption enabled

### Cluster Access
- [ ] kubeconfig updated (`aws eks update-kubeconfig ...`)
- [ ] `kubectl cluster-info` succeeds
- [ ] `kubectl get nodes` shows all nodes Ready
- [ ] `kubectl get pods -A` shows no CrashLoopBackOff

### System Health
- [ ] CoreDNS pods running
- [ ] VPC CNI pods running (one per node)
- [ ] kube-proxy pods running (one per node)
- [ ] Pod Identity Agent running

---

## Module Version Promotion Checklist

When promoting a module version from dev → staging:

- [ ] Changes tested and soaked in dev
- [ ] `terragrunt plan` run against staging with new version
- [ ] Plan reviewed — no unexpected resource replacements
- [ ] `Environments/staging/root.hcl` (or `root.hcl`) updated
- [ ] PR opened — diff in `root.hcl` is the environment delta report
- [ ] Applied to staging
- [ ] Post-deployment validation completed for staging
