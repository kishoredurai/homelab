# external-secrets

[External Secrets Operator](https://external-secrets.io) with the Bitwarden SDK server. Syncs secrets from Bitwarden Secrets Manager (project `homelab`) into Kubernetes Secrets.

- `manifests/cluster-secret-store.yaml`: ClusterSecretStore `bitwarden` (org/project IDs)
- `manifests/sdk-server-tls.yaml`: cert-manager CA + certificate for the SDK server (HTTPS only)
- Machine-account token: Secret `bitwarden-access-token` (key `token`), created by `infrastructure/auth` from `BWS_ACCESS_TOKEN`

An app pulls a secret with an `ExternalSecret` in its `manifests/` folder:

```yaml
apiVersion: external-secrets.io/v1
kind: ExternalSecret
metadata:
  name: my-secret
  namespace: my-app
spec:
  refreshInterval: 1h
  secretStoreRef: { kind: ClusterSecretStore, name: bitwarden }
  target: { name: my-secret }
  data:
    - secretKey: password
      remoteRef: { key: my-secret-name-or-uuid }
```

`remoteRef.key` is a Bitwarden secret UUID, or a secret name that is unique in the project.
