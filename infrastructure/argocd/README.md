# argocd

Deploys Argo CD separately from k3s (`modules/argocd`): creates the `argocd` namespace, installs the chart with the admin password from Bitwarden, and adds the root app that syncs `kubernetes/argocd` (the initial ApplicationSets).

Admin password: the bcrypt hash is the Bitwarden secret `argocd-admin-password` (org, project and secret IDs are set in `data.tf`). Create the hash with:

```bash
htpasswd -nBC 10 "" | tr -d ':\n' | sed 's/$2y/$2a/'; echo
```

```bash
make apply-argocd
```

<!-- BEGIN_TF_DOCS -->
## Providers

| Name | Version |
| ---- | ------- |
| bitwarden | 0.24.0 |
| terraform | n/a |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| argocd | ../modules/argocd | n/a |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| chart\_version | argo-cd Helm chart version | `string` | `"10.20.13"` | no |
| domain | Base domain; Argo CD is served at argocd.<domain> | `string` | `"home.kshlab.xyz"` | no |
| gitops\_repo\_url | Git repo the root app syncs | `string` | `"https://github.com/kishoredurai/homelab.git"` | no |
| gitops\_revision | Branch or tag the root app tracks | `string` | `"main"` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| url | Argo CD UI |
<!-- END_TF_DOCS -->
