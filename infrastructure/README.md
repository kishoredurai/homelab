# infrastructure

OpenTofu. Two stacks, applied in order, each with its own state in `gs://kshlab-tfstate/homelab/<stack>/`.

| Folder | Does |
|---|---|
| [k3s](k3s/) | Installs k3s and bootstraps Argo CD |
| [auth](auth/) | Bitwarden secrets into the cluster, credentials back to Bitwarden |
| [modules](modules/) | Shared modules |

Run through the Makefile: `make apply-k3s`, `make apply-auth`, `make plan`.
