# kubernetes

Everything Argo CD deploys.

| Folder | Contains |
|---|---|
| [argocd](argocd/) | Root app content: platform project, `system` and `apps` ApplicationSets |
| [charts](charts/) | Local Helm charts |
| [system](system/) | Cluster tooling |
| [apps](apps/) | User apps |

```
root (auto-sync)
├── ApplicationSet system → system-<name> (auto-sync) → Namespace + AppProject + Application <name> (manual sync)
└── ApplicationSet apps   → apps-<name>   (auto-sync) → Namespace + AppProject + Application <name> (manual sync)
```

Add an app: create a folder in `system/` or `apps/` with `config.yaml` + `values.yaml`, push, then sync `<name>` in Argo CD.
