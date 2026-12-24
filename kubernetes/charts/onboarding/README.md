# onboarding

Creates an app's Namespace and Argo CD AppProject. Used by the `onboarding` ApplicationSet.

Values: `name`, `namespace`, `sourceRepos`, `clusterResources`, `namespaceLabels`.

```bash
helm template test . --set name=x,namespace=x,'sourceRepos={r}'
```
