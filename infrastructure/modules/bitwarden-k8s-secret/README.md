# bitwarden-k8s-secret module

Looks up Bitwarden Secrets Manager secrets by key and creates one Kubernetes Secret. Fails if a secret isn't in `project_id`. Waits for the namespace (created by Argo CD).

`data` maps Kubernetes keys to Secrets Manager keys, e.g. `{ ADMIN_TOKEN = "vaultwarden-admin-token" }`.
