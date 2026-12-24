# cert-manager-webhook-porkbun

Lets cert-manager solve Let's Encrypt DNS-01 challenges through the Porkbun API, so certificates are issued without exposing the server. Runs in the `cert-manager` namespace (plus one RoleBinding in `kube-system`).

- `manifests/cluster-issuers.yaml`: ClusterIssuers `letsencrypt` and `letsencrypt-staging`
- Credentials: Secret `porkbun-api-credentials` (keys `api-key`, `secret-key`), created by `infrastructure/auth` from Bitwarden

API access must be enabled for the domain in Porkbun (Domain Management → Details → API Access).
