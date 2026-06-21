.PHONY: help init validate plan apply destroy clean graph show-parsed dev-plan dev-apply staging-plan staging-apply

ENVIRONMENT ?= dev
COMPONENT ?= ""
TERRAGRUNT := terragrunt

help:
	@echo "EKS Infrastructure Makefile"
	@echo ""
	@echo "Usage: make [target] ENVIRONMENT=<env> COMPONENT=<component>"
	@echo ""
	@echo "Environments: dev, staging"
	@echo "Components: vpc, sec_grp, eks, karpenter, ebs-csi, bastion-host, cert-manager, velero, aws-load-balancer-controller, helm, rbac"
	@echo ""
	@echo "Targets:"
	@echo "  help                  - Show this help message"
	@echo "  init                  - Initialize Terragrunt (requires ENVIRONMENT)"
	@echo "  validate              - Validate Terraform configuration"
	@echo "  plan                  - Plan infrastructure changes"
	@echo "  apply                 - Apply infrastructure changes"
	@echo "  destroy               - Destroy infrastructure"
	@echo "  clean                 - Clean Terragrunt cache"
	@echo "  graph                 - Show dependency graph"
	@echo "  show-parsed           - Show parsed Terragrunt configuration"
	@echo ""
	@echo "  dev-plan              - Plan dev environment"
	@echo "  dev-apply             - Apply dev environment"
	@echo "  staging-plan          - Plan staging environment"
	@echo "  staging-apply         - Apply staging environment"
	@echo ""
	@echo "Examples:"
	@echo "  make init ENVIRONMENT=dev"
	@echo "  make plan ENVIRONMENT=dev COMPONENT=eks"
	@echo "  make apply ENVIRONMENT=dev"
	@echo "  make destroy ENVIRONMENT=staging"

init:
	@if [ -z "$(ENVIRONMENT)" ]; then echo "ENVIRONMENT is required"; exit 1; fi
	cd Environments/$(ENVIRONMENT) && $(TERRAGRUNT) init

validate:
	@if [ -z "$(ENVIRONMENT)" ]; then echo "ENVIRONMENT is required"; exit 1; fi
	cd Environments/$(ENVIRONMENT) && $(TERRAGRUNT) validate

plan:
	@if [ -z "$(ENVIRONMENT)" ]; then echo "ENVIRONMENT is required"; exit 1; fi
	@if [ -z "$(COMPONENT)" ]; then \
		cd Environments/$(ENVIRONMENT) && $(TERRAGRUNT) run-all plan; \
	else \
		cd Environments/$(ENVIRONMENT)/$(COMPONENT) && $(TERRAGRUNT) plan; \
	fi

apply:
	@if [ -z "$(ENVIRONMENT)" ]; then echo "ENVIRONMENT is required"; exit 1; fi
	@if [ -z "$(COMPONENT)" ]; then \
		cd Environments/$(ENVIRONMENT) && $(TERRAGRUNT) run-all apply; \
	else \
		cd Environments/$(ENVIRONMENT)/$(COMPONENT) && $(TERRAGRUNT) apply; \
	fi

destroy:
	@if [ -z "$(ENVIRONMENT)" ]; then echo "ENVIRONMENT is required"; exit 1; fi
	@echo "WARNING: This will destroy infrastructure in $(ENVIRONMENT)"
	@read -p "Are you sure? [y/N] " -n 1 -r; \
	echo; \
	if [[ $$REPLY =~ ^[Yy]$$ ]]; then \
		if [ -z "$(COMPONENT)" ]; then \
			cd Environments/$(ENVIRONMENT) && $(TERRAGRUNT) run-all destroy; \
		else \
			cd Environments/$(ENVIRONMENT)/$(COMPONENT) && $(TERRAGRUNT) destroy; \
		fi \
	else \
		echo "Destroy cancelled"; \
	fi

clean:
	find Environments -type d -name ".terragrunt-cache" -exec rm -rf {} + 2>/dev/null || true
	find Environments -type f -name ".terraform.lock.hcl" -delete 2>/dev/null || true
	echo "Cleaned Terragrunt cache"

graph:
	@if [ -z "$(ENVIRONMENT)" ]; then echo "ENVIRONMENT is required"; exit 1; fi
	cd Environments/$(ENVIRONMENT) && $(TERRAGRUNT) graph-dependencies

show-parsed:
	@if [ -z "$(ENVIRONMENT)" ]; then echo "ENVIRONMENT is required"; exit 1; fi
	@if [ -z "$(COMPONENT)" ]; then \
		echo "COMPONENT is required"; exit 1; \
	else \
		cd Environments/$(ENVIRONMENT)/$(COMPONENT) && $(TERRAGRUNT) show-parsed; \
	fi

# Development environment shortcuts
dev-plan:
	$(MAKE) plan ENVIRONMENT=dev

dev-apply:
	$(MAKE) apply ENVIRONMENT=dev

# Staging environment shortcuts
staging-plan:
	$(MAKE) plan ENVIRONMENT=staging

staging-apply:
	$(MAKE) apply ENVIRONMENT=staging
