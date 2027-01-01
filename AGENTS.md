# AGENTS.md

Guidance for AI coding agents working in this repo. See `README.md` for the full setup.

## What this is

GitOps repo for a single-node k3s homelab (Ubuntu, i5-9th gen, 32 GB RAM).
Ansible configures the host (updates, firewall); OpenTofu installs k3s and syncs secrets; Argo CD deploys everything under `kubernetes/`.

## Layout

- `Makefile` - single entry point (`make help`): `make apply` = Ansible -> k3s -> argocd -> auth stacks; loads env from `.env`
- `ansible/` - host config: roles `access` (passwordless sudo; the server has password-only SSH, no keys), `preflight` (read-only network checks), `base` (OS upgrade, unattended-upgrades, DNS stub, sysctls, media disk), `firewall` (ufw), `beszel_agent` (monitoring, S.M.A.R.T.), `health` (smartd self-tests; storage check timer whose failure Beszel alerts on). Values in `inventory/hosts.yml` + `inventory/group_vars/homelab.yml`. No static IP config: the server's address is a DHCP reservation on the router
- `infrastructure/k3s/` - OpenTofu stack: k3s only. State `gs://kshlab-tfstate/homelab/k3s/`
- `infrastructure/argocd/` - OpenTofu stack: module `argocd` (namespace, chart, root app). The admin password hash comes from a `bitwarden_secret` data block in `data.tf` (org/project/secret IDs hardcoded). State `homelab/argocd/`
- `infrastructure/auth/` - OpenTofu stack (minimal): Bitwarden Secrets Manager -> Kubernetes Secrets in app namespaces. Reads k3s outputs via `terraform_remote_state`. State `homelab/auth/`, values `terraform.tfvars`
- `infrastructure/modules/k3s/` - k3s install, kubeconfig fetched over SSH
- `infrastructure/modules/argocd/` - namespace + argo-cd + argocd-apps Helm releases
- `infrastructure/modules/bitwarden/` - Secrets Manager lookups by secret ID with project-name check; used by auth
- `kubernetes/argocd/` - root app-of-apps content: platform AppProject and the `system` / `apps` ApplicationSets
- `kubernetes/charts/app/` - Helm chart rendered per app: Namespace + AppProject + Application `<name>` (the real chart)
- `kubernetes/system/<app>/` - cluster tooling (traefik, cert-manager)
- `kubernetes/apps/<app>/` - user apps (vaultwarden, home-assistant, jellyfin)

Each app folder has `config.yaml` (name, namespace, chart, `clusterResources`, `extraManifests`), `values.yaml`, and optionally `manifests/`. `system` generates `system-<name>`, `apps` generates `apps-<name>`; each renders `charts/app`.

Sync policy: only `root` and the `system-*`/`apps-*` wrapper apps auto-sync. The Application `<name>` (the workload) is synced manually and has no finalizer. The ApplicationSets use `preserveResourcesOnDeletion: true`. Keep it that way: renaming or removing generated apps must never delete workloads or volumes.

## Rules

- SSH is password-only. `SSH_HOST`, `SSH_USER`, `SSH_PASSWORD` in `.env` are the single source for the server login: `ansible/inventory/hosts.yaml` reads them with env lookups, and the Makefile maps them to `TF_VAR_server_ip`, `TF_VAR_ssh_user`, `TF_VAR_ssh_password` for the k3s stack. Don't add SSH key setup or disable password login.
- **Never commit secrets.** No real passwords, tokens, kubeconfigs, `*.tfvars` or state. Secrets live in Bitwarden Secrets Manager (one project, machine account token in `BWS_ACCESS_TOKEN`). New app secrets: an `ExternalSecret` (ClusterSecretStore `bitwarden`) in the app's `manifests/`, keyed by Bitwarden secret UUID or unique name. `infrastructure/auth` only creates ESO's bootstrap token (`bitwarden-access-token`) plus older secrets (Porkbun, `app_secrets`). Use `<placeholder>` style values in docs and examples. Values files (`.env`, `*.tfvars`, `group_vars/homelab.yml`) and all `*.example` files are gitignored; document required values in the folder's README instead.
- **Don't run `make apply`/`host`/`destroy-*`, `tofu apply`, `ansible-playbook` (without `--check`), `kubectl apply/delete`, or anything that changes the server, cluster or remote state** unless the user asks. `make fmt`, `make validate`, `make plan` are fine.
- Host/OS configuration goes in Ansible roles; Kubernetes-level infrastructure in the OpenTofu stacks; workloads in `kubernetes/`.
- Data sources live in `data.tf` (stacks and modules). Bitwarden access goes through `modules/bitwarden`. Bitwarden secrets are looked up by ID; the project is checked by name (`bitwarden_project`), since the provider can only fetch projects by ID.
- After changing variables or outputs, run `make docs` (terraform-docs) to refresh the README tables.
- Run everything through the `Makefile`. Reusable OpenTofu code goes in `infrastructure/modules/`; a new stack needs its own `backend "gcs"` prefix `homelab/<stack>` and an entry in `STACKS`.
- Commit each stack's `.terraform.lock.hcl`. After changing a provider version constraint, run `make lock` (records hashes for macOS and Linux).
- Child modules declare `required_providers` without versions; pin versions only in each stack's `versions.tf`.
- Ansible: prefix role variables with the role name (`access_*`, `preflight_*`, `base_*`, `firewall_*`, `beszel_agent_*`, `health_*`); keep `ansible-lint` passing at the production profile.
- Firewall: open only what's needed. A new port goes in `firewall_rules` (role default) or `firewall_extra_rules` (group_vars), scoped to the LAN unless it must be public. Never remove the SSH rule.
- Namespaces belong to Argo CD (`charts/app`, via the `system-*`/`apps-*` wrapper apps). Don't create them in OpenTofu.
- cert-manager and apps are deployed by Argo CD from `kubernetes/`, not by OpenTofu. k3s's built-in Traefik and ServiceLB are disabled; Traefik (Argo CD, hostPort 80/443) is the only entry point. Don't add LoadBalancer Services, MetalLB or another ingress controller without asking.
- Expose apps with an Ingress (`ingressClassName: traefik`, host `<app>.<domain>`); TLS comes from Traefik's default cert (Let's Encrypt wildcard `*.home.kshlab.xyz` via cert-manager + Porkbun DNS-01), so no per-app TLS block.
- **Pin versions** (Helm charts, k3s, providers). Check the upstream source for the current version instead of guessing.
- **Verify chart values keys** against the chart's actual `values.yaml` before adding them.
- Every `config.yaml` must define all fields (`name`, `namespace`, `createNamespace`, `extraNamespaces`, `clusterResources`, `extraManifests`, `chart.repoURL`, `chart.name`, `chart.version`); the ApplicationSets use `missingkey=error`. Set `createNamespace: false` when another app owns the namespace, and list any other namespaces the chart writes to in `extraNamespaces`.
- Resources in `manifests/` that depend on CRDs from the same app need `argocd.argoproj.io/sync-options: SkipDryRunOnMissingResource=true`.
- Don't put PersistentVolumeClaims in an earlier sync wave than the pod using them: local-path binds on first consumer, so Argo CD would wait forever for the claim to become healthy.
- Don't point the Bitwarden provider at the in-cluster Vaultwarden; bootstrap secrets must live outside the cluster.
- The git repo URL `https://github.com/kishoredurai/homelab.git` is hardcoded in `kubernetes/argocd/`; update all occurrences together.

## Checks before finishing

```bash
tofu fmt -check -recursive infrastructure
make validate
ansible-lint ansible
helm template test kubernetes/charts/app --set name=x,namespace=x,path=kubernetes/apps/x,chart.repoURL=r,chart.name=c,chart.version=1.0.0
make scan
```

`make validate` doesn't touch the backend. Remove `.terraform/` afterwards; don't commit it.

## Style

- Every folder (down to each role, stack, module, chart and app) has a short `README.md`: what it does, its values, how to run it. Keep it brief and update it with the code.

- YAML: 2-space indent, comments only where intent isn't obvious.
- OpenTofu: `tofu fmt` formatting, variables with descriptions.
- Commit messages: short imperative subject, e.g. `Add jellyfin iGPU passthrough`.
