# Homelab

Single-node k3s on Ubuntu (i5-9th gen, 32 GB RAM, 256 GB SSD), provisioned with OpenTofu and managed with Argo CD (GitOps).

## Layout

```
homelab/
├── tofu/
│   ├── 00-k3s/              # host prep + k3s install over SSH, writes ~/.kube/homelab.yaml
│   └── 10-bootstrap/        # Argo CD + root app-of-apps (Helm provider)
├── argocd/                  # synced by the root app
│   ├── projects/            # platform AppProject
│   └── applicationsets/
│       ├── onboarding.yaml  # per app: Namespace + AppProject (charts/onboarding)
│       └── apps.yaml        # per app: the app itself (upstream chart + values)
├── charts/
│   └── onboarding/          # Helm chart: Namespace + AppProject
└── apps/                    # one folder per app
    └── <app>/
        ├── config.yaml      # name, namespace, chart repo/version, flags
        ├── values.yaml      # Helm values for the upstream chart
        └── manifests/       # optional extra YAML (extraManifests: true)
```

## How it fits together

```
tofu 00-k3s ──► k3s
tofu 10-bootstrap ──► Argo CD ──► root app (argocd/)
                                   ├── AppProject "platform"
                                   ├── ApplicationSet "onboarding" ─► onboarding-<app> ─► Namespace + AppProject <app>
                                   └── ApplicationSet "apps"       ─► <app>            ─► chart + values (+ manifests)
```

Both ApplicationSets use a git files generator on `apps/*/config.yaml`, so adding a folder under `apps/` onboards and deploys an app.

## Bootstrap

Prerequisites on the server: static IP, SSH key login, passwordless sudo for the SSH user.

```bash
brew install opentofu kubectl helm k9s
export TF_VAR_state_passphrase='<at least 16 chars, keep it safe>'

cd tofu/00-k3s
cp terraform.tfvars.example terraform.tfvars   # edit
tofu init && tofu apply

cd ../10-bootstrap
cp terraform.tfvars.example terraform.tfvars   # edit
tofu init && tofu apply

export KUBECONFIG=~/.kube/homelab.yaml
kubectl get applications -n argocd
```

Argo CD admin password:

```bash
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d
kubectl -n argocd port-forward svc/argocd-server 8080:80   # http://localhost:8080
```

## Adding an app

1. Create `apps/<name>/config.yaml`:
   ```yaml
   name: <name>
   namespace: <name>
   clusterResources: false   # true if the chart creates CRDs/ClusterRoles
   extraManifests: false     # true to also sync apps/<name>/manifests/
   chart:
     repoURL: https://example.github.io/charts
     name: <chart>
     version: 1.2.3
   ```
2. Create `apps/<name>/values.yaml`.
3. Commit and push. Argo CD creates `onboarding-<name>` (Namespace + AppProject), then `<name>`.

On first sync the app may briefly show "project not found" until its AppProject exists; it resolves on the next reconcile.

## Apps

| App | Status |
|---|---|
| metallb | IP pool placeholder in `manifests/ip-pool.yaml` |
| cert-manager | ClusterIssuer pending (needs domain + DNS provider) |
| vaultwarden | ingress disabled until HTTPS is ready |
| home-assistant | hostNetwork on; USB dongle passthrough pending |
| jellyfin | media on PVC until the HDD is added; Quick Sync pending |
| adguard-home | last |

## TODO

- [ ] Create the remote git repo and replace `https://github.com/KishoreD27/homelab.git` if different
- [ ] Set MetalLB IP range outside the router's DHCP range
- [ ] Domain + cert-manager ClusterIssuer (DNS-01), then enable ingress for Vaultwarden
- [ ] Secrets management (SOPS or Sealed Secrets)
- [ ] Home Assistant device integrations (Zigbee/Z-Wave/Matter)
- [ ] Mount 1 TB HDD at `/mnt/media` (see `host-setup.sh`) and switch Jellyfin media to hostPath
- [ ] Jellyfin iGPU transcoding (`/dev/dri`)
- [ ] Backups for Vaultwarden and Home Assistant volumes
- [ ] AdGuard Home
