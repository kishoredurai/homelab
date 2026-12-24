# k3s

Installs k3s over SSH (Traefik and ServiceLB disabled) and writes `~/.kube/homelab.yaml`. Its outputs are read by the argocd and auth stacks.

```bash
make apply-k3s
```

<!-- BEGIN_TF_DOCS -->


## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| k3s | ../modules/k3s | n/a |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| server\_ip | LAN IP of the server. Set via SSH\_HOST in .env. | `string` | n/a | yes |
| ssh\_password | SSH password for ssh\_user. Set via SSH\_PASSWORD in .env. | `string` | n/a | yes |
| ssh\_user | SSH user (passwordless sudo). Set via SSH\_USER in .env. | `string` | n/a | yes |
| extra\_tls\_sans | Extra API server SANs (hostnames/IPs kubectl may use) | `list(string)` | `[]` | no |
| k3s\_version | k3s release, see https://github.com/k3s-io/k3s/releases | `string` | `"v1.37.4+k3s1"` | no |
| kubeconfig\_path | Where to write the kubeconfig on this machine | `string` | `"~/.kube/homelab.yaml"` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| api\_server\_url | k3s API server URL |
| credentials | Client credentials for the helm/kubernetes providers |
| kubeconfig | Admin kubeconfig |
| kubeconfig\_path | Local kubeconfig file |
<!-- END_TF_DOCS -->
