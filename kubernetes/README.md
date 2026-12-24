# kubernetes

Everything Argo CD deploys.

| Folder | Contains |
|---|---|
| [argocd](argocd/) | Root app content: AppProjects, ApplicationSets |
| [charts](charts/) | Local Helm charts |
| [system](system/) | Cluster tooling |
| [apps](apps/) | User apps |

Add an app: create a folder in `system/` or `apps/` with `config.yaml` + `values.yaml`, then push.
