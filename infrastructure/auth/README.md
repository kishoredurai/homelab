# auth

Needs the k3s stack applied (reads its outputs from remote state).

- Tailscale on the server, subnet route approved
- Bitwarden items -> Kubernetes Secrets
- kubeconfig and Argo CD admin password saved to Bitwarden

`terraform.tfvars` (gitignored):

```hcl
tailscale = {
  bitwarden_item = "homelab/tailscale-oauth"
}

app_secrets = {
  vaultwarden-admin = {
    namespace      = "vaultwarden"
    bitwarden_item = "homelab/vaultwarden-admin"
    data           = { ADMIN_TOKEN = "password" }
  }
}
```

```bash
make apply-auth
```
