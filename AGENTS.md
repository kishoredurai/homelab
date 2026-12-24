# AGENTS.md

Guidance for AI coding agents working in this repo. See `README.md` for the full setup.

## What this is

GitOps repo for a single-node k3s homelab (Ubuntu, i5-9th gen, 32 GB RAM).
Ansible configures the host (static IP, Tailscale); OpenTofu installs k3s and syncs secrets; Argo CD deploys everything under `kubernetes/`.

## Layout

- `Makefile` - single entry point (`make help`): `make apply` = Ansible -> k3s stack -> auth stack; loads env from `.env`
- `infrastructure/ansible/` - host config: roles `base` (packages, DNS stub, sysctls, media disk), `network` (static IP via netplan), `tailscale` (subnet router). Values in `inventory/hosts.yml` + `inventory/group_vars/homelab.yml`
- `infrastructure/k3s/` - OpenTofu stack: k3s + Argo CD bootstrap (`manifests/`). State `gs://kshlab-tfstate/homelab/k3s/`, values `terraform.tfvars`
- `infrastructure/auth/` - OpenTofu stack: Bitwarden -> Kubernetes Secrets; kubeconfig + Argo CD admin -> Bitwarden. Reads k3s outputs via `terraform_remote_state`. State `homelab/auth/`, values `terraform.tfvars`
- `infrastructure/modules/k3s/` - k3s install, kubeconfig fetched over SSH
- `infrastructure/modules/bitwarden-k8s-secret/` - one Bitwarden item -> one Secret (waits for its namespace)
- `kubernetes/argocd/` - root app-of-apps content: AppProjects and ApplicationSets
- `kubernetes/charts/onboarding/` - Helm chart creating a Namespace + AppProject per app
- `kubernetes/system/<app>/` - cluster tooling (traefik, cert-manager)
- `kubernetes/apps/<app>/` - user apps (vaultwarden, home-assistant, jellyfin)

Each app folder has `config.yaml` (name, namespace, chart, `clusterResources`, `extraManifests`), `values.yaml`, and optionally `manifests/`. Both ApplicationSets generate from these files, so the folder is the only thing needed to add an app.

## Rules

- **Never commit secrets.** No real passwords, tokens, kubeconfigs, `*.tfvars` or state. Secrets live in Bitwarden and reach the cluster through `infrastructure/auth`. Use `<placeholder>` style values in docs and examples. Values files (`*.tfvars`, `inventory/hosts.yml`, `group_vars/homelab.yml`) are gitignored; edit their `.example` counterparts.
- **Don't run `make apply`/`host`/`destroy-*`, `tofu apply`, `ansible-playbook` (without `--check`), `kubectl apply/delete`, or anything that changes the server, cluster or remote state** unless the user asks. `make fmt`, `make validate`, `make plan` are fine.
- Host/OS configuration goes in Ansible roles; Kubernetes-level infrastructure in the OpenTofu stacks; workloads in `kubernetes/`.
- Run everything through the `Makefile`. Reusable OpenTofu code goes in `infrastructure/modules/`; a new stack needs its own `backend "gcs"` prefix `homelab/<stack>`, the shared encryption block, and an entry in `STACKS`.
- Commit each stack's `.terraform.lock.hcl`. After changing a provider version constraint, run `make lock` (records hashes for macOS and Linux).
- Child modules declare `required_providers` without versions; pin versions only in each stack's `versions.tf`.
- Ansible: prefix role variables with the role name (`network_*`, `base_*`, `tailscale_*`); keep `ansible-lint` passing at the production profile.
- Namespaces belong to Argo CD's onboarding chart. Don't create them in OpenTofu.
- cert-manager and apps are deployed by Argo CD from `kubernetes/`, not by OpenTofu. k3s's built-in Traefik and ServiceLB are disabled; Traefik (Argo CD, hostPort 80/443) is the only entry point. Don't add LoadBalancer Services, MetalLB or another ingress controller without asking.
- Expose apps with an Ingress (`ingressClassName: traefik`, host `<app>.<domain>`); TLS comes from Traefik's default cert, so no per-app TLS block.
- **Pin versions** (Helm charts, k3s, providers). Check the upstream source for the current version instead of guessing.
- **Verify chart values keys** against the chart's actual `values.yaml` before adding them.
- Every `config.yaml` must define all fields (`name`, `namespace`, `clusterResources`, `extraManifests`, `chart.repoURL`, `chart.name`, `chart.version`); the ApplicationSets use `missingkey=error`.
- Resources in `manifests/` that depend on CRDs from the same app need `argocd.argoproj.io/sync-options: SkipDryRunOnMissingResource=true`.
- Don't point the Bitwarden provider at the in-cluster Vaultwarden; bootstrap secrets must live outside the cluster.
- The git repo URL `https://github.com/KishoreD27/homelab.git` is hardcoded in `kubernetes/argocd/`; update all occurrences together.

## Checks before finishing

```bash
tofu fmt -check -recursive infrastructure
make validate
ansible-lint infrastructure/ansible
helm template test kubernetes/charts/onboarding --set name=x,namespace=x,sourceRepos[0]=r
make scan
```

`make validate` doesn't touch the backend. Remove `.terraform/` afterwards; don't commit it.

## Style

- YAML: 2-space indent, comments only where intent isn't obvious.
- OpenTofu: `tofu fmt` formatting, variables with descriptions.
- Commit messages: short imperative subject, e.g. `Add jellyfin iGPU passthrough`.
