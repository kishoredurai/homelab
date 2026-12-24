# bitwarden module

Fetches Bitwarden Secrets Manager secrets by ID (`data.tf`) and fails if any secret isn't in the project named `project`. Output `values` maps secret ID -> value.

<!-- BEGIN_TF_DOCS -->
## Providers

| Name | Version |
| ---- | ------- |
| bitwarden | n/a |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| project | Name of the Bitwarden Secrets Manager project the secrets must belong to | `string` | n/a | yes |
| secret\_ids | Secrets Manager secret IDs to fetch | `set(string)` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| values | Secret values by secret ID |
<!-- END_TF_DOCS -->
