# app

Rendered by the `system` and `apps` ApplicationSets once per app folder. Creates:

- the app's Namespace (unless `createNamespace: false`)
- its AppProject (allowed namespaces, cluster access)
- the Application `<name>`, which deploys the upstream chart with `<path>/values.yaml` (+ `<path>/manifests` when `extraManifests: true`)

The Application has no auto-sync (sync it from Argo CD) and no finalizer (removing the app from git leaves its workload and volumes).

```bash
helm template test . --set name=x,namespace=x,path=kubernetes/apps/x,chart.repoURL=r,chart.name=c,chart.version=1.0.0
```
