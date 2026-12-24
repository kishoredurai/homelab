# argocd module

Creates the namespace, installs Argo CD (`argo-cd` chart) with `admin_password_hash` as the admin password, and the root app (`argocd-apps` chart) that syncs `kubernetes/argocd`. Served at `argocd.<domain>` through Traefik.

<!-- BEGIN_TF_DOCS -->
## Providers

| Name | Version |
| ---- | ------- |
| helm | n/a |
| kubernetes | n/a |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| admin\_password\_hash | bcrypt hash of the admin password ($2a$...) | `string` | n/a | yes |
| domain | Base domain; Argo CD is served at argocd.<domain> | `string` | n/a | yes |
| gitops\_repo\_url | Git repo the root app syncs | `string` | n/a | yes |
| apps\_chart\_version | argocd-apps Helm chart version (root app) | `string` | `"2.0.10"` | no |
| chart\_version | argo-cd Helm chart version | `string` | `"10.20.13"` | no |
| gitops\_repo\_credentials | Username/token for a private GitOps repo. Null for a public repo. | <pre>object({<br/>    username = string<br/>    password = string<br/>  })</pre> | `null` | no |
| gitops\_revision | Branch or tag the root app tracks | `string` | `"main"` | no |
| namespace | Namespace for Argo CD (created by this module) | `string` | `"argocd"` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| url | Argo CD UI |
<!-- END_TF_DOCS -->
