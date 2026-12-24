# argocd

Synced by the root app (installed by `infrastructure/argocd`).

- `projects/platform.yaml` - project for onboarding apps
- `applicationsets/onboarding.yaml` - per app: Namespace + AppProject
- `applicationsets/apps.yaml` - per app: Helm chart + values

Both ApplicationSets read `system/*/config.yaml` and `apps/*/config.yaml`.
