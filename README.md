# Homelab

Single-node k3s on Ubuntu (i5-9th gen, 32 GB RAM, 256 GB SSD), provisioned with OpenTofu, secrets from Bitwarden, apps managed by Argo CD (GitOps).

## Layout

```
homelab/
├── Makefile                         # single entry point: make apply
├── .env                             # env vars the Makefile loads (gitignored)
├── ansible/                         # 1. host config
│   ├── site.yml
│   ├── inventory/                   #    hosts.yaml (reads .env) + group_vars/homelab.yml
│   └── roles/
│       ├── access/                  #    passwordless sudo (for OpenTofu)
│       ├── preflight/               #    gateway, DNS and HTTPS checks (read-only)
│       ├── base/                    #    OS updates, auto security updates, DNS stub off, sysctls, media disk
│       └── firewall/                #    ufw: deny incoming except required ports
├── infrastructure/
│   ├── k3s/                         # 2. OpenTofu stack: k3s
│   ├── argocd/                      # 3. OpenTofu stack: Argo CD + root app (initial ApplicationSets)
│   ├── auth/                        # 4. OpenTofu stack: Bitwarden secrets -> Kubernetes Secrets
│   └── modules/
│       ├── k3s/                     # k3s install, kubeconfig over SSH
│       ├── argocd/                  # namespace, Argo CD + root app (Helm provider)
│       └── bitwarden/               # Secrets Manager lookups by ID, project name check (data.tf)
└── kubernetes/                      # everything Argo CD syncs
    ├── argocd/
    │   ├── projects/                # platform AppProject
    │   └── applicationsets/
    │       ├── system.yaml          # per system/<name>: app system-<name>
    │       └── apps.yaml            # per apps/<name>: app apps-<name>
    ├── charts/
    │   └── app/                     # Helm chart: Namespace + AppProject + Application <name>
    ├── system/                      # cluster tooling: traefik, cert-manager, ...
    └── apps/                        # user apps: vaultwarden, home-assistant, jellyfin, ...
        └── <app>/
            ├── config.yaml          # name, namespace, chart repo/version, flags
            ├── values.yaml          # Helm values
            └── manifests/           # optional extra YAML (extraManifests: true)
```

## How it fits together

```
ansible ──► passwordless sudo, connectivity checks, OS updates, host prep, firewall

k3s stack ──► k3s
argocd stack ──► namespace, Argo CD via Helm (admin password hash from Bitwarden), root app
                                                            │
                     root app (kubernetes/argocd)  [auto-sync]
                          ├── AppProject "platform"
                          ├── ApplicationSet "system" ─► system-<name> [auto-sync] ─► Namespace + AppProject + Application <name> [manual sync]
                          └── ApplicationSet "apps"   ─► apps-<name>   [auto-sync] ─► Namespace + AppProject + Application <name> [manual sync]

```

### Who deploys what

| Component | Deployed by |
|---|---|
| OS updates, host settings, firewall | Ansible (`ansible/`) |
| k3s | OpenTofu (`infrastructure/k3s`, over SSH) |
| Argo CD + root app | OpenTofu (`infrastructure/argocd` → `modules/argocd`, Helm provider) |
| Traefik (ingress, the only entry point), cert-manager | Argo CD (`kubernetes/system/`) |
| Apps | Argo CD (`kubernetes/apps/`) |
| Secrets | External Secrets Operator (`kubernetes/system/external-secrets`) from Bitwarden Secrets Manager; OpenTofu (`infrastructure/auth`) only for its bootstrap token and older secrets |

k3s's built-in Traefik and ServiceLB are disabled. Traefik is deployed by Argo CD as a DaemonSet that binds ports 80/443 directly on the server (hostPort). No LoadBalancer Services are used.

## Accessing services from your network

```
laptop/phone ──DNS──► *.home.kshlab.xyz = 192.168.1.34 (server)
             ──HTTPS─► Traefik :443 on the server ──► Ingress by hostname ──► app
                       Traefik :80 redirects to :443
```

| Service | URL |
|---|---|
| Argo CD | https://argocd.home.kshlab.xyz |
| Traefik dashboard | https://traefik.home.kshlab.xyz/dashboard/ |
| Vaultwarden | https://vault.home.kshlab.xyz |
| Home Assistant | https://ha.home.kshlab.xyz |
| Jellyfin | https://jellyfin.home.kshlab.xyz |
| qBittorrent | https://qbittorrent.home.kshlab.xyz |
| Immich (photos) | https://photos.home.kshlab.xyz |

Replace `home.kshlab.xyz` with your domain in `infrastructure/k3s/terraform.tfvars` (`domain`) and in the app `values.yaml` files.

**1. Make the names resolve to the server.** Pick one:

| Option | How | Notes |
|---|---|---|
| Wildcard DNS record (recommended) | At your DNS provider: `A  *.home.kshlab.xyz  192.168.1.50` | Works on every device with no setup; also allows real Let's Encrypt certs. Some routers block public names that resolve to private IPs ("DNS rebinding protection"); allow-list the domain if so. |
| Router local DNS | Add host entries or a wildcard in the router's DNS settings | Depends on router support |
| `/etc/hosts` per device | `192.168.1.50 argocd.home.kshlab.xyz vault.home.kshlab.xyz ...` | Quick test only; no wildcards, phones are awkward |
| AdGuard Home (later) | DNS rewrite `*.home.kshlab.xyz → 192.168.1.50` | Once AdGuard is the LAN DNS server |

**2. TLS.** Traefik serves a Let's Encrypt wildcard certificate for `*.home.kshlab.xyz` (cert-manager, DNS-01 via the Porkbun API) for every app, so no app needs its own TLS config and phones and the Bitwarden app trust it.

**3. Firewall.** Ansible enables ufw: incoming traffic is denied except:

| Port | From | For |
|---|---|---|
| 22/tcp | any | SSH |
| 80, 443/tcp | any | Traefik |
| 6443/tcp | LAN | k3s API (`kubectl`) |
| 5353/udp, 1900/udp | LAN | mDNS / SSDP for Home Assistant discovery |
| all | 10.42.0.0/16, 10.43.0.0/16 | k3s pods and services reaching the host |

The router doesn't forward any of these from the internet, so "any" means LAN in practice. Add ports for later apps with `firewall_extra_rules` in `ansible/inventory/group_vars/homelab.yml`.

Adding a new app's hostname: enable the chart's Ingress with `ingressClassName: traefik` and host `<app>.home.kshlab.xyz`, no TLS block needed.

### Remote access (Pangolin)

[Newt](kubernetes/system/newt/) runs in the cluster and keeps an outbound tunnel to **Pangolin Cloud**. Install the Pangolin client on a phone or laptop: with a private resource for `192.168.1.34`, the same `https://*.home.kshlab.xyz` URLs (and the Immich/Jellyfin apps, SSH, `kubectl`) work from anywhere, nothing exposed publicly, no router ports. Setup steps are in the [newt README](kubernetes/system/newt/).

### Non-HTTP services

Non-HTTP services (AdGuard DNS on 53, MQTT on 1883) need their own Traefik entrypoints with hostPort plus `IngressRouteTCP`/`IngressRouteUDP`; add them with those apps.

## Prerequisites

- Server: Ubuntu Server with SSH password login (no key), fixed IP via a DHCP reservation on the router. Ansible and OpenTofu both log in with `SSH_PASSWORD` from `.env`; the `access` role enables passwordless sudo for OpenTofu.
- Laptop: `brew install opentofu ansible kubectl helm k9s gitleaks jq terraform-docs` (kubectl ≥ 1.31)
- GCP: access to bucket `gs://kshlab-tfstate` via Application Default Credentials:
  ```bash
  gcloud auth application-default login   # sign in with the account that owns the bucket
  ```
- Bitwarden **Secrets Manager** (bitwarden.com; the free plan is enough): an organization with a project (e.g. `homelab`) and a machine account with **read** access to it. Put the machine account's access token in `.env` as `BWS_ACCESS_TOKEN` and the project **name** as `bitwarden_project` in the argocd and auth tfvars (default `homelab`). Secrets are referenced by **ID**. Don't use the in-cluster Vaultwarden for this: the cluster must be rebuildable from it.

## State

Each OpenTofu stack has its own state, with native GCS locking:

```
gs://kshlab-tfstate/homelab/k3s/default.tfstate
gs://kshlab-tfstate/homelab/argocd/default.tfstate
gs://kshlab-tfstate/homelab/auth/default.tfstate
```

`argocd` and `auth` read the k3s stack's outputs (API URL, credentials) with `terraform_remote_state`. State contains secrets (kubeconfig, Bitwarden values) in plain text; GCS encrypts it at rest, so keep access to the bucket limited to your account. Provider versions are pinned in each stack's `.terraform.lock.hcl`; update with `make lock` after changing a version constraint.

## Bootstrap

Values files are gitignored (including `*.example`). Each folder's README shows what goes in them:

| File | README |
|---|---|
| `.env` | below |
| `ansible/inventory/group_vars/homelab.yml` (optional) | [ansible/inventory](ansible/inventory/) |
| `infrastructure/k3s/terraform.tfvars` | [infrastructure/k3s](infrastructure/k3s/) |
| `infrastructure/argocd/terraform.tfvars` | [infrastructure/argocd](infrastructure/argocd/) |
| `infrastructure/auth/terraform.tfvars` | [infrastructure/auth](infrastructure/auth/) |

`.env`:

```bash
SSH_HOST=192.168.1.50          # server IP (DHCP reservation)
SSH_USER=<server user>
SSH_PASSWORD=<server SSH password>
BWS_ACCESS_TOKEN=<Bitwarden Secrets Manager machine account token>
BESZEL_HUB_URL=<https://your-beszel-hub>   # optional: Beszel agent
BESZEL_KEY="<hub public key>"
BESZEL_TOKEN=<token>
```

```bash
make apply            # host (Ansible) -> k3s -> argocd -> auth
```

| Step | What | Values |
|---|---|---|
| `make host` | Ansible: passwordless sudo, connectivity checks, OS upgrade + auto security updates, DNS stub off, sysctls, firewall | `ansible/inventory/` |
| `make apply-k3s` | k3s install, kubeconfig | `infrastructure/k3s/terraform.tfvars` |
| `make apply-argocd` | namespace, Argo CD with admin password from Bitwarden, root app | `infrastructure/argocd/terraform.tfvars` |
| `make apply-auth` | Bitwarden secrets into the cluster | `infrastructure/auth/terraform.tfvars` |

**Fixed IP:** add a DHCP reservation for the server on the router, and set it as `SSH_HOST` in `.env`; Ansible (`hosts.yaml`) and the k3s stack both read it. Ansible's preflight role prints the server's current address, gateway and DNS, and fails early if the gateway, DNS or HTTPS to the package/k3s hosts doesn't work.

**Updates:** `make host` runs a full `apt dist-upgrade`; between runs, unattended-upgrades installs security updates. If an update needs a reboot, Ansible says so; set `base_reboot_if_required: true` to reboot automatically.

The secrets wait for their namespaces (`kubectl wait --for=create`, 15 min timeout), which Argo CD's `system-*`/`apps-*` wrapper apps create. Re-run `make apply-auth` whenever a secret changes in Bitwarden.

| Command | Does |
|---|---|
| `make plan` | plan all stacks |
| `make host-check` | Ansible dry run with diff |
| `make host ARGS="--tags firewall"` | run one Ansible role (`access`, `preflight`, `base`, `firewall`) |
| `make plan-k3s` / `make apply-auth` | one stack (`init-`, `plan-`, `apply-`, `destroy-`, `output-`) |
| `make lock` | refresh provider lock files for all platforms |
| `make fmt` / `make validate` | format / validate stacks + playbook syntax |
| `make docs` | regenerate inputs/outputs tables in OpenTofu READMEs (terraform-docs) |
| `make scan` | gitleaks over history and working tree |

Argo CD UI: https://argocd.home.kshlab.xyz (admin / Bitwarden secret `argocd-admin-password`). Before DNS and Traefik are up:

```bash
kubectl -n argocd port-forward svc/argocd-server 8080:80   # http://localhost:8080
```

## Bitwarden secrets

All in the Secrets Manager project `homelab`, referenced by secret ID:

| Secret | Used for | tfvars |
|---|---|---|
| `argocd-admin-password`: bcrypt hash, `htpasswd -nBC 10 "" \| tr -d ':\n' \| sed 's/$2y/$2a/'` | Argo CD `admin` login | IDs in `infrastructure/argocd/data.tf` |
| Vaultwarden admin token (Argon2 hash recommended) | Vaultwarden admin page | auth: `app_secrets` |

## Adding an app

1. Create `kubernetes/apps/<name>/config.yaml` (or `kubernetes/system/<name>/` for cluster tooling):
   ```yaml
   name: <name>
   namespace: <name>
   createNamespace: true     # false if another app owns the namespace
   extraNamespaces: []       # other namespaces the chart writes to
   clusterResources: false   # true if the chart creates CRDs/ClusterRoles
   extraManifests: false     # true to also sync ./manifests/
   chart:
     repoURL: https://example.github.io/charts
     name: <chart>
     version: 1.2.3
   ```
2. Create `values.yaml` next to it.
3. If it needs secrets, add them to the Bitwarden project and an entry in `infrastructure/auth/terraform.tfvars` under `app_secrets`.
4. Commit and push, then `make apply-auth` if secrets were added.
5. In Argo CD, **Sync** the new Application `<name>` (only the root app and the `system-*`/`apps-*` wrappers auto-sync).


## Apps

| App | Group | Status |
|---|---|---|
| traefik | system | entry point on 80/443 (hostPort); dashboard at `traefik.<domain>` |
| cert-manager | system | Let's Encrypt via Porkbun DNS-01 |
| cert-manager-webhook-porkbun | system | DNS-01 solver + ClusterIssuers `letsencrypt`, `letsencrypt-staging` |
| vaultwarden | apps | admin token from Bitwarden; `vault.<domain>`, needs trusted cert |
| home-assistant | apps | `ha.<domain>`; hostNetwork on; USB dongle passthrough pending |
| jellyfin | apps | `jellyfin.<domain>`; media on PVC until the HDD is added; Quick Sync pending |
| adguard-home | apps | last |

## Secret scanning

[gitleaks](https://github.com/gitleaks/gitleaks) runs in CI on every push and pull request (`.github/workflows/gitleaks.yml`). `.gitleaks.toml` extends the default rules with kubeconfig, Bitwarden and Tailscale key checks (kept for when Tailscale is added).

```bash
make scan                                   # scan history + working tree locally
```

Mark a false positive with a trailing `# gitleaks:allow` comment.

## TODO

- [ ] Create the remote git repo; replace `https://github.com/kishoredurai/homelab.git` if different
- [ ] Protect the Traefik dashboard (basic auth middleware)
- [ ] Home Assistant device integrations (Zigbee/Z-Wave/Matter)
- [ ] Jellyfin iGPU transcoding (`/dev/dri`)
- [ ] Backups for Vaultwarden and Home Assistant volumes
- [ ] AdGuard Home

## License

[MIT](LICENSE)
