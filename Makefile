# Single entry point for the homelab.
#
#   make apply        # host (Ansible) -> k3s (OpenTofu) -> auth (OpenTofu)
#   make help
#
# Values:  infrastructure/ansible/inventory/{hosts.yml,group_vars/homelab.yml}
#          infrastructure/k3s/terraform.tfvars
#          infrastructure/auth/terraform.tfvars
# State:   gs://kshlab-tfstate/homelab/{k3s,auth}/default.tfstate
# Env:     .env (copy from .env.example)

SHELL := /bin/bash
.DEFAULT_GOAL := help

-include .env
export

TOFU        := tofu
INFRA_DIR   := infrastructure
ANSIBLE_DIR := $(INFRA_DIR)/ansible
STACKS      := k3s auth
PLATFORMS   := darwin_arm64 darwin_amd64 linux_amd64 linux_arm64
BW_SERVER   ?= https://vault.bitwarden.com

# Prints a Bitwarden CLI session key (for Ansible's bitwarden lookup)
define bw_session
{ bw login --check >/dev/null 2>&1 || { bw config server $(BW_SERVER) >/dev/null && bw login --apikey >/dev/null; }; } && bw unlock --passwordenv BW_PASSWORD --raw
endef

.PHONY: help check-env apply plan host host-check host-deps lock fmt validate scan

help: ## Show targets
	@grep -hE '^[a-zA-Z_%-]+:.*## ' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  %-14s %s\n", $$1, $$2}'

check-env:
	@test -n "$${TF_VAR_state_passphrase:-}" || { echo "TF_VAR_state_passphrase not set (see .env.example)"; exit 1; }
	@gcloud auth application-default print-access-token >/dev/null 2>&1 || test -n "$${GOOGLE_APPLICATION_CREDENTIALS:-}" \
		|| { echo "No GCP credentials: run 'gcloud auth application-default login'"; exit 1; }

apply: host apply-k3s apply-auth ## Everything, in order

plan: plan-k3s plan-auth ## Plan both OpenTofu stacks (auth needs k3s applied)

# --- Ansible: static IP, host prep, Tailscale ----------------------------------

host-deps:
	cd $(ANSIBLE_DIR) && ansible-galaxy collection install -r requirements.yml >/dev/null

host: host-deps ## Configure the server with Ansible
	cd $(ANSIBLE_DIR) && BW_SESSION=$$($(bw_session)) ansible-playbook site.yml $(ARGS)

host-check: host-deps ## Dry-run Ansible (--check --diff)
	cd $(ANSIBLE_DIR) && BW_SESSION=$$($(bw_session)) ansible-playbook site.yml --check --diff $(ARGS)

# --- OpenTofu stacks: init-/plan-/apply-/destroy-/output-<k3s|auth> ------------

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

# --- Maintenance ---------------------------------------------------------------

lock: ## Refresh provider lock files for all platforms
	@for s in $(STACKS); do \
		echo "== $$s"; \
		( cd $(INFRA_DIR)/$$s && $(TOFU) init -backend=false -upgrade >/dev/null && \
		  $(TOFU) providers lock $(addprefix -platform=,$(PLATFORMS)) | tail -1 ); \
	done

fmt: ## Format OpenTofu code
	$(TOFU) fmt -recursive $(INFRA_DIR)

validate: ## Validate stacks and playbook (no backend access)
	@for s in $(STACKS); do \
		echo "== $$s"; \
		( cd $(INFRA_DIR)/$$s && $(TOFU) init -input=false -backend=false -lockfile=readonly >/dev/null && \
		  TF_VAR_state_passphrase=$${TF_VAR_state_passphrase:-validate-only-passphrase} $(TOFU) validate ); \
	done
	@echo "== ansible"
	@cd $(ANSIBLE_DIR) && ansible-playbook site.yml --syntax-check -i localhost,

scan: ## Scan repo for secrets
	gitleaks git --config .gitleaks.toml
	gitleaks dir . --config .gitleaks.toml
