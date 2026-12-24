# auth

Needs the k3s stack applied (reads its outputs from remote state). Uses Bitwarden **Secrets Manager** with a machine account token (`BWS_ACCESS_TOKEN` in `.env`).

- Secrets Manager secrets -> Kubernetes Secrets (looked up by key, must be in the homelab project)
- kubeconfig and Argo CD admin password saved back to the project

`terraform.tfvars` (gitignored):

```hcl
bitwarden_project_id = "<project ID>"

app_secrets = {
  vaultwarden-admin = {
    namespace = "vaultwarden"
    data      = { ADMIN_TOKEN = "vaultwarden-admin-token" }
  }
}
```

```bash
make apply-auth
```
