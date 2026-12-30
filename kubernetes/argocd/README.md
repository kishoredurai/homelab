# argocd

Synced by the root app (installed by `infrastructure/argocd`; auto-sync).

- `projects/platform.yaml` - project for the wrapper apps
- `repositories/` - extra chart repositories (e.g. Immich's OCI registry)
- `applicationsets/system.yaml` - per `system/<name>/`: app `system-<name>` (auto-sync)
- `applicationsets/apps.yaml` - per `apps/<name>/`: app `apps-<name>` (auto-sync)

Each wrapper app renders `charts/app`: Namespace + AppProject + Application `<name>`. The Application `<name>` (the real workload) is synced manually.
