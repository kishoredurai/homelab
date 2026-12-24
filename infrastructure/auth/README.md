# auth

Creates Kubernetes Secrets from Bitwarden Secrets Manager (via `modules/bitwarden`, by secret ID). Each Secret waits for its namespace (created by Argo CD).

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
| bitwarden\_project | Name of the Bitwarden Secrets Manager project holding the secrets | `string` | n/a | yes |
| app\_secrets | Kubernetes Secrets, keyed by Secret name | <pre>map(object({<br/>    namespace = string<br/>    data      = map(string) # Kubernetes key => Secrets Manager secret ID<br/>  }))</pre> | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| secrets | Kubernetes Secrets created |
<!-- END_TF_DOCS -->
