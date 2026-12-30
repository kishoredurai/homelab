SHELL := /bin/bash
.DEFAULT_GOAL := help

-include .env
TF_VAR_server_ip    := $(SSH_HOST)
TF_VAR_ssh_user     := $(SSH_USER)
TF_VAR_ssh_password := $(SSH_PASSWORD)
TF_VAR_bws_access_token := $(BWS_ACCESS_TOKEN)
export

TOFU        := tofu
INFRA_DIR   := infrastructure
ANSIBLE_DIR := ansible
export PYTHONWARNINGS := ignore:DSA is deprecated
STACKS      := k3s argocd auth
TF_DOCS_DIRS := $(addprefix $(INFRA_DIR)/,$(STACKS)) $(shell find $(INFRA_DIR)/modules -mindepth 1 -maxdepth 1 -type d)
PLATFORMS   := darwin_arm64 darwin_amd64 linux_amd64 linux_arm64

.PHONY: help check-env apply plan host host-check host-deps lock fmt docs validate scan

help: ## Show targets
	@grep -hE '^[a-zA-Z_%-]+:.*## ' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  %-14s %s\n", $$1, $$2}'

check-env:
	@for v in SSH_HOST SSH_USER SSH_PASSWORD; do test -n "$${!v:-}" || { echo "$$v not set in .env"; exit 1; }; done
	@gcloud auth application-default print-access-token >/dev/null 2>&1 || test -n "$${GOOGLE_APPLICATION_CREDENTIALS:-}" \
		|| { echo "No GCP credentials: run 'gcloud auth application-default login'"; exit 1; }

apply: host apply-k3s apply-argocd apply-auth ## Everything, in order

plan: plan-k3s plan-argocd plan-auth ## Plan all stacks (argocd/auth need k3s applied)

host-deps:
	cd $(ANSIBLE_DIR) && ansible-galaxy collection install -r requirements.yml >/dev/null

host: host-deps check-env ## Configure the server with Ansible (SSH password)
	cd $(ANSIBLE_DIR) && ansible-playbook site.yml $(ARGS)

host-check: host-deps check-env ## Dry-run Ansible (--check --diff)
	cd $(ANSIBLE_DIR) && ansible-playbook site.yml --check --diff $(ARGS)

init-%: check-env ## Init a stack
	cd $(INFRA_DIR)/$* && $(TOFU) init -input=false -lockfile=readonly

plan-%: init-% ## Plan a stack
	cd $(INFRA_DIR)/$* && $(TOFU) plan

apply-%: init-% ## Apply a stack
	cd $(INFRA_DIR)/$* && $(TOFU) apply

destroy-%: init-% ## Destroy a stack
	cd $(INFRA_DIR)/$* && $(TOFU) destroy

output-%: init-% ## Show a stack's outputs
	cd $(INFRA_DIR)/$* && $(TOFU) output

lock: ## Refresh provider lock files for all platforms
	@for s in $(STACKS); do \
		echo "== $$s"; \
		( cd $(INFRA_DIR)/$$s && $(TOFU) init -backend=false -upgrade >/dev/null && \
		  $(TOFU) providers lock $(addprefix -platform=,$(PLATFORMS)) | tail -1 ); \
	done

fmt: ## Format OpenTofu code
	$(TOFU) fmt -recursive $(INFRA_DIR)

docs: ## Regenerate inputs/outputs tables in OpenTofu READMEs (terraform-docs)
	@for d in $(TF_DOCS_DIRS); do terraform-docs -c .terraform-docs.yml $$d; done

validate: ## Validate stacks and playbook (no backend access)
	@for s in $(STACKS); do \
		echo "== $$s"; \
		( cd $(INFRA_DIR)/$$s && $(TOFU) init -input=false -backend=false -lockfile=readonly >/dev/null && \
		  $(TOFU) validate ); \
	done
	@echo "== ansible"
	@cd $(ANSIBLE_DIR) && ansible-playbook site.yml --syntax-check -i localhost,

scan: ## Scan repo for secrets
	gitleaks git --config .gitleaks.toml
	gitleaks dir . --config .gitleaks.toml
