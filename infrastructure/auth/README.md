# auth

Creates Kubernetes Secrets from Bitwarden Secrets Manager (via `modules/bitwarden`, by secret ID). Each Secret waits for its namespace (created by Argo CD).

Built in: `porkbun-api-credentials` in `cert-manager` (Porkbun API key + secret key, IDs in `main.tf`) and `bitwarden-access-token` in `external-secrets` (from `BWS_ACCESS_TOKEN`; the token External Secrets uses). New app secrets should use an `ExternalSecret` in the app's `manifests/` instead. Legacy extra secrets come from `app_secrets`:

```hcl
app_secrets = {
  vaultwarden-admin = {
    namespace = "vaultwarden"
    data      = { ADMIN_TOKEN = "<secret ID>" }
  }
}
```

```bash
make apply-auth
```

<!-- BEGIN_TF_DOCS -->
## Providers

| Name | Version |
| ---- | ------- |
| kubernetes | 3.6.0 |
| local | 2.9.1 |
| terraform | n/a |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| bitwarden | ../modules/bitwarden | n/a |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| app\_secrets | Extra Kubernetes Secrets (on top of the built-in Porkbun credentials), keyed by Secret name | <pre>map(object({<br/>    namespace = string<br/>    data      = map(string) # Kubernetes key => Secrets Manager secret ID<br/>  }))</pre> | `{}` | no |
| bitwarden\_project | Name of the Bitwarden Secrets Manager project holding the secrets | `string` | `"homelab"` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| secrets | Kubernetes Secrets created |
<!-- END_TF_DOCS -->
