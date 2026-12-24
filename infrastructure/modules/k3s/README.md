# k3s module

Installs k3s with `--disable traefik --disable servicelb` and fetches the kubeconfig over SSH on every plan.

<!-- BEGIN_TF_DOCS -->
## Providers

| Name | Version |
| ---- | ------- |
| external | n/a |
| local | n/a |
| terraform | n/a |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| k3s\_version | k3s release, e.g. v1.37.4+k3s1 | `string` | n/a | yes |
| kubeconfig\_path | Where to write the kubeconfig on this machine | `string` | n/a | yes |
| server\_ip | Static LAN IP of the server | `string` | n/a | yes |
| ssh\_password | SSH password for ssh\_user | `string` | n/a | yes |
| ssh\_user | SSH user with passwordless sudo | `string` | n/a | yes |
| extra\_tls\_sans | Extra API server SANs (hostnames/IPs kubectl may use) | `list(string)` | `[]` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| api\_server\_url | k3s API server URL |
| credentials | Decoded client credentials for the kubernetes provider |
| kubeconfig | Admin kubeconfig pointing at the server IP |
| kubeconfig\_path | Local kubeconfig file (depends on it being written) |
<!-- END_TF_DOCS -->
