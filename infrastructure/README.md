# infrastructure

OpenTofu. Three stacks, applied in order, each with its own state in `gs://kshlab-tfstate/homelab/<stack>/`.

| Folder | Does |
|---|---|
| [k3s](k3s/) | Installs k3s |
| [argocd](argocd/) | Installs Argo CD + root app (initial ApplicationSets) |
| [auth](auth/) | Bitwarden secrets -> Kubernetes Secrets |
| [modules](modules/) | k3s, argocd, bitwarden |

Run through the Makefile: `make apply-<stack>`, `make plan`. `make docs` refreshes the tables in these READMEs.
