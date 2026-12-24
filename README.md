# Homelab

Single-node k3s on Ubuntu (i5-9th gen, 32 GB RAM, 256 GB SSD), provisioned with OpenTofu, secrets from Bitwarden, apps managed by Argo CD (GitOps).

## Layout

```
homelab/
├── Makefile                         # single entry point: make apply
├── .env.example                     # env vars the Makefile loads from .env
├── infrastructure/
│   ├── ansible/                     # 1. host config (Ansible)
│   │   ├── site.yml
│   │   ├── inventory/               #    values: hosts.yml + group_vars/homelab.yml
│   │   └── roles/
│   │       ├── base/                #    packages, DNS stub off, sysctls, media disk
│   │       ├── network/             #    static IP (netplan)
│   │       └── tailscale/           #    Tailscale subnet router
│   ├── k3s/                         # 2. OpenTofu stack: k3s + Argo CD bootstrap
│   │   ├── terraform.tfvars         #    values
│   │   ├── manifests/               #    Argo CD HelmChart + root Application
│   │   └── .terraform.lock.hcl
│   ├── auth/                        # 3. OpenTofu stack: Bitwarden <-> cluster secrets
│   │   ├── terraform.tfvars         #    values
│   │   └── .terraform.lock.hcl
│   └── modules/
│       ├── k3s/                     # k3s install, kubeconfig over SSH
│       └── bitwarden-k8s-secret/    # Bitwarden login item -> Kubernetes Secret
└── kubernetes/                      # everything Argo CD syncs
    ├── argocd/
    │   ├── projects/                # platform AppProject
    │   └── applicationsets/
    │       ├── onboarding.yaml      # per app: Namespace + AppProject (charts/onboarding)
    │       └── apps.yaml            # per app: upstream chart + values (+ manifests)
    ├── charts/
    │   └── onboarding/              # Helm chart: Namespace + AppProject
    ├── system/                      # cluster tooling: traefik, cert-manager, ...
    └── apps/                        # user apps: vaultwarden, home-assistant, jellyfin, ...
        └── <app>/
            ├── config.yaml          # name, namespace, chart repo/version, flags
            ├── values.yaml          # Helm values
            └── manifests/           # optional extra YAML (extraManifests: true)
```

## How it fits together

```
ansible ──► static IP, host prep, Tailscale

k3s stack ──► k3s ──► (k3s helm-controller) Argo CD + root app
                                                            │
                     root app (kubernetes/argocd) ◄─────────┘
                          ├── AppProject "platform"
                          ├── ApplicationSet "onboarding" ─► onboarding-<app> ─► Namespace + AppProject
                          └── ApplicationSet "apps"       ─► <app>            ─► chart + values (+ manifests)

auth stack ──► reads Bitwarden ──► Kubernetes Secrets (argocd repo creds, app secrets)
           └─► writes kubeconfig + Argo CD admin password back to Bitwarden
```

### Who deploys what

| Component | Deployed by |
|---|---|
| Static IP, host settings, Tailscale | Ansible (`infrastructure/ansible`) |
| k3s | OpenTofu (`infrastructure/k3s`, over SSH) |
| Argo CD + root app | k3s helm-controller, from manifests OpenTofu copies to the server |
| Traefik (ingress, the only entry point), cert-manager | Argo CD (`kubernetes/system/`) |
| Apps | Argo CD (`kubernetes/apps/`) |
| Secrets | OpenTofu (`infrastructure/auth`), values from Bitwarden |

k3s's built-in Traefik and ServiceLB are disabled. Traefik is deployed by Argo CD as a DaemonSet that binds ports 80/443 directly on the server (hostPort). No LoadBalancer Services are used.

## Accessing services from your network

```
laptop/phone ──DNS──► *.home.example.com = 192.168.1.50 (server)
             ──HTTPS─► Traefik :443 on the server ──► Ingress by hostname ──► app
                       Traefik :80 redirects to :443
```

| Service | URL |
|---|---|
| Argo CD | https://argocd.home.example.com |
| Traefik dashboard | https://traefik.home.example.com/dashboard/ |
| Vaultwarden | https://vault.home.example.com |
| Home Assistant | https://ha.home.example.com |
| Jellyfin | https://jellyfin.home.example.com |

Replace `home.example.com` with your domain in `infrastructure/k3s/terraform.tfvars` (`domain`) and in the app `values.yaml` files.

**1. Make the names resolve to the server.** Pick one:

| Option | How | Notes |
|---|---|---|
| Wildcard DNS record (recommended) | At your DNS provider: `A  *.home.example.com  192.168.1.50` | Works on every device with no setup; also allows real Let's Encrypt certs. Some routers block public names that resolve to private IPs ("DNS rebinding protection"); allow-list the domain if so. |
| Router local DNS | Add host entries or a wildcard in the router's DNS settings | Depends on router support |
| `/etc/hosts` per device | `192.168.1.50 argocd.home.example.com vault.home.example.com ...` | Quick test only; no wildcards, phones are awkward |
| AdGuard Home (later) | DNS rewrite `*.home.example.com → 192.168.1.50` | Once AdGuard is the LAN DNS server |

**2. TLS.** Traefik terminates HTTPS for every app with its default certificate. Until cert-manager is set up, that's Traefik's self-signed cert and browsers will warn. Vaultwarden needs a trusted HTTPS cert to work properly. Next step: a cert-manager wildcard cert for `*.home.example.com` (Let's Encrypt DNS-01), set as Traefik's default, so every app gets a valid cert with no per-app config.

**3. Firewall.** If UFW is on: `sudo ufw allow 80,443/tcp`.

Adding a new app's hostname: enable the chart's Ingress with `ingressClassName: traefik` and host `<app>.home.example.com`, no TLS block needed.

### Remote access (Tailscale)

Ansible installs Tailscale on the server (on the host, not in Kubernetes) as a subnet router for `<server_ip>/32`; the tailnet policy auto-approves the route. Away from home, with Tailscale on, the same URLs work:

```
phone (mobile data, Tailscale on)
  DNS: vault.home.example.com -> 192.168.1.50   (same record as at home)
  192.168.1.50 is routed through the tailnet to the server -> Traefik -> app
```

At home nothing changes, and devices without Tailscale (TVs, guests) keep working over the LAN. `kubectl` works remotely too, since it talks to `192.168.1.50:6443`.

One-time setup in the Tailscale admin console:

1. Access controls: allow the tag and auto-approve the route:
   ```json
   "tagOwners": { "tag:homelab": ["autogroup:admin"] },
   "autoApprovers": { "routes": { "192.168.1.50/32": ["tag:homelab"] } }
   ```
2. Settings → OAuth clients → Generate, with write scope `auth_keys` and tag `tag:homelab`.
3. Save it in Bitwarden as login `homelab/tailscale-oauth` (username = client ID, password = client secret).

Ansible uses the client secret directly as an auth key (`tskey-client-...?ephemeral=false&preauthorized=true`) on first join only. Re-runs adjust hostname/routes with `tailscale set`; changing tags needs `sudo tailscale logout` on the server first.

Linux clients need `tailscale up --accept-routes`; macOS, Windows, iOS and Android accept routes automatically. If a remote network uses the same subnet as home, the `/32` route still wins for the server's IP.

### Non-HTTP services

Non-HTTP services (AdGuard DNS on 53, MQTT on 1883) need their own Traefik entrypoints with hostPort plus `IngressRouteTCP`/`IngressRouteUDP`; add them with those apps.

## Prerequisites

- Server: Ubuntu Server, SSH key login, passwordless sudo for the SSH user (Ansible sets the static IP)
- Laptop: `brew install opentofu ansible bitwarden-cli kubectl helm k9s gitleaks jq` (kubectl ≥ 1.31)
- GCP: access to bucket `gs://kshlab-tfstate` via Application Default Credentials:
  ```bash
  gcloud auth application-default login   # sign in with the account that owns the bucket
  ```
- Bitwarden account on **bitwarden.com** (or any instance outside this cluster). The in-cluster Vaultwarden can't be the source for secrets the cluster needs to rebuild itself.
- Bitwarden personal API key: Settings → Security → Keys → API Key
- Tailscale (see [Remote access](#remote-access-tailscale)): tag owner + route auto-approver in the tailnet policy, OAuth client stored in Bitwarden

## State

Each OpenTofu stack has its own state, with native GCS locking:

```
gs://kshlab-tfstate/homelab/k3s/default.tfstate
gs://kshlab-tfstate/homelab/auth/default.tfstate
```

`auth` reads the k3s stack's outputs (API URL, credentials) with `terraform_remote_state`. Both are encrypted client-side with `TF_VAR_state_passphrase`, so losing the passphrase means losing the state. Provider versions are pinned in each stack's `.terraform.lock.hcl`; update with `make lock` after changing a version constraint.

## Bootstrap

Values live next to the code they configure:

```bash
cp .env.example .env
cp infrastructure/ansible/inventory/hosts.yml.example infrastructure/ansible/inventory/hosts.yml
cp infrastructure/ansible/inventory/group_vars/homelab.yml.example infrastructure/ansible/inventory/group_vars/homelab.yml
cp infrastructure/k3s/terraform.tfvars.example infrastructure/k3s/terraform.tfvars
cp infrastructure/auth/terraform.tfvars.example infrastructure/auth/terraform.tfvars
# fill them in

make apply        # host (Ansible) -> k3s -> auth
```

| Step | What | Values |
|---|---|---|
| `make host` | Ansible: packages, DNS stub off, sysctls, **static IP**, **Tailscale** | `ansible/inventory/` |
| `make apply-k3s` | k3s install, kubeconfig, Argo CD bootstrap | `k3s/terraform.tfvars` |
| `make apply-auth` | Bitwarden secrets into the cluster, credentials back to Bitwarden | `auth/terraform.tfvars` |

**Static IP:** on the first run, `ansible_host` in `hosts.yml` is the server's current DHCP address. Ansible writes the netplan config, applies it in the background, and reconnects on `network_static_ip`. Then set `ansible_host` to the static IP. Pick an address outside the router's DHCP range. A DHCP reservation on the router is an alternative; then leave the network role's IP equal to the reserved one.

The secrets wait for their namespaces (`kubectl wait --for=create`, 15 min timeout), which Argo CD's onboarding apps create. Re-run `make apply-auth` whenever a secret changes in Bitwarden.

| Command | Does |
|---|---|
| `make plan` | plan both stacks |
| `make host-check` | Ansible dry run with diff |
| `make host ARGS="--tags tailscale"` | run one Ansible role |
| `make plan-k3s` / `make apply-auth` | one stack (`init-`, `plan-`, `apply-`, `destroy-`, `output-`) |
| `make lock` | refresh provider lock files for all platforms |
| `make fmt` / `make validate` | format / validate stacks + playbook syntax |
| `make scan` | gitleaks over history and working tree |

Argo CD UI: https://argocd.home.example.com (admin / Bitwarden `homelab/argocd-admin`). Before DNS and Traefik are up:

```bash
kubectl -n argocd port-forward svc/argocd-server 8080:80   # http://localhost:8080
```

## Bitwarden items

| Item (login) | Used for | Fields |
|---|---|---|
| `homelab/vaultwarden-admin` | Vaultwarden admin token | password = token (Argon2 hash recommended) |
| `homelab/github-gitops` | Argo CD repo access (private repo only) | username, password = access token |
| `homelab/tailscale-oauth` | Ansible: server joins the tailnet | username = OAuth client ID, password = client secret |
| `homelab/kubeconfig` | written by `auth` (secure note) | |
| `homelab/argocd-admin` | written by `auth` | |

Item names must match exactly one item. Map keys with `username`, `password`, `notes` or `field:<custom field>`.

## Adding an app

1. Create `kubernetes/apps/<name>/config.yaml` (or `kubernetes/system/<name>/` for cluster tooling):
   ```yaml
   name: <name>
   namespace: <name>
   clusterResources: false   # true if the chart creates CRDs/ClusterRoles
   extraManifests: false     # true to also sync ./manifests/
   chart:
     repoURL: https://example.github.io/charts
     name: <chart>
     version: 1.2.3
   ```
2. Create `values.yaml` next to it.
3. If it needs secrets, add a Bitwarden item and an entry in `infrastructure/auth/terraform.tfvars` under `app_secrets`.
4. Commit and push, then `make apply-auth` if secrets were added.

On first sync the app may briefly show "project not found" until its AppProject exists; it resolves on the next reconcile.

## Apps

| App | Group | Status |
|---|---|---|
| traefik | system | entry point on 80/443 (hostPort); dashboard at `traefik.<domain>` |
| cert-manager | system | ClusterIssuer + wildcard cert pending (needs domain + DNS provider) |
| vaultwarden | apps | admin token from Bitwarden; `vault.<domain>`, needs trusted cert |
| home-assistant | apps | `ha.<domain>`; hostNetwork on; USB dongle passthrough pending |
| jellyfin | apps | `jellyfin.<domain>`; media on PVC until the HDD is added; Quick Sync pending |
| adguard-home | apps | last |

## Secret scanning

[gitleaks](https://github.com/gitleaks/gitleaks) runs on every commit (pre-commit) and in CI (`.github/workflows/gitleaks.yml`). `.gitleaks.toml` extends the default rules with kubeconfig, Bitwarden and state-passphrase checks.

```bash
brew install gitleaks pre-commit
pre-commit install                          # scan staged changes on each commit
gitleaks git --config .gitleaks.toml        # scan full history
```

Mark a false positive with a trailing `# gitleaks:allow` comment.

## TODO

- [ ] Create the remote git repo; replace `https://github.com/KishoreD27/homelab.git` if different
- [ ] Choose a domain, replace `home.example.com`, add wildcard DNS record to the server IP
- [ ] cert-manager ClusterIssuer (DNS-01, token via Bitwarden) + wildcard cert as Traefik default
- [ ] Protect the Traefik dashboard (basic auth middleware)
- [ ] Home Assistant device integrations (Zigbee/Z-Wave/Matter)
- [ ] Mount 1 TB HDD at `/mnt/media` (`base_media_disk_uuid` in Ansible group_vars) and switch Jellyfin media to hostPath
- [ ] Jellyfin iGPU transcoding (`/dev/dri`)
- [ ] Backups for Vaultwarden and Home Assistant volumes
- [ ] AdGuard Home

## License

[MIT](LICENSE)
