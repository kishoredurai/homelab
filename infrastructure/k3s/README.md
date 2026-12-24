# k3s

Installs k3s over SSH (Traefik and ServiceLB disabled), writes `~/.kube/homelab.yaml`, and drops Argo CD + the root app into k3s's auto-deploy folder (`manifests/`).

`terraform.tfvars` (gitignored):

```hcl
server_ip            = "192.168.1.50"
ssh_user             = "<user>"
ssh_private_key_path = "~/.ssh/homelab_ed25519"
domain               = "home.example.com"
gitops_repo_url      = "https://github.com/KishoreD27/homelab.git"
```

```bash
make apply-k3s
```
