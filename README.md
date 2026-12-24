# Homelab

Single-node k3s on Ubuntu (i5-9th gen, 32 GB RAM, 256 GB SSD), provisioned with OpenTofu, secrets from Bitwarden, apps managed by Argo CD (GitOps).

## Layout

```
homelab/
├── Makefile                         # single entry point: make apply
├── .env                             # env vars the Makefile loads (gitignored)
├── ansible/                         # 1. host config
│   ├── site.yml
│   ├── inventory/                   #    values: hosts.yml + group_vars/homelab.yml
│   └── roles/
│       ├── access/                  #    SSH key for automation, passwordless sudo
│       ├── preflight/               #    gateway, DNS and HTTPS checks (read-only)
│       ├── base/                    #    OS updates, auto security updates, DNS stub off, sysctls, media disk
│       └── firewall/                #    ufw: deny incoming except required ports
├── infrastructure/
│   ├── k3s/                         # 2. OpenTofu stack: k3s + Argo CD bootstrap
│   │   ├── terraform.tfvars         #    values
│   │   ├── manifests/               #    Argo CD HelmChart + root Application
│   │   └── .terraform.lock.hcl
│   ├── auth/                        # 3. OpenTofu stack: Tailscale, Bitwarden <-> cluster secrets
│   │   ├── terraform.tfvars         #    values
│   │   └── .terraform.lock.hcl
│   └── modules/
│       ├── k3s/                     # k3s install, kubeconfig over SSH
│       ├── tailscale/               # Tailscale on the host as subnet router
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
ansible ──► SSH key + sudo, connectivity checks, OS updates, host prep, firewall

k3s stack ──► k3s ──► (k3s helm-controller) Argo CD + root app
                                                            │
                     root app (kubernetes/argocd) ◄─────────┘
                          ├── AppProject "platform"
                          ├── ApplicationSet "onboarding" ─► onboarding-<app> ─► Namespace + AppProject
                          └── ApplicationSet "apps"       ─► <app>            ─► chart + values (+ manifests)

auth stack ──► Tailscale on the host (join + approve route)
           ├─► reads Bitwarden ──► Kubernetes Secrets (argocd repo creds, app secrets)
           └─► writes kubeconfig + Argo CD admin password back to Bitwarden
```

### Who deploys what

| Component | Deployed by |
|---|---|
| OS updates, host settings, firewall | Ansible (`ansible/`) |
| k3s | OpenTofu (`infrastructure/k3s`, over SSH) |
| Argo CD + root app | k3s helm-controller, from manifests OpenTofu copies to the server |
| Traefik (ingress, the only entry point), cert-manager | Argo CD (`kubernetes/system/`) |
| Apps | Argo CD (`kubernetes/apps/`) |
| Tailscale (remote access) | OpenTofu (`infrastructure/auth` → `modules/tailscale`, on the host over SSH) |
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

**3. Firewall.** Ansible enables ufw: incoming traffic is denied except:

| Port | From | For |
|---|---|---|
| 22/tcp | any | SSH |
| 80, 443/tcp | any | Traefik |
| 6443/tcp | LAN, tailnet (100.64.0.0/10) | k3s API (`kubectl`) |
| 41641/udp | any | Tailscale direct connections |
| 5353/udp, 1900/udp | LAN | mDNS / SSDP for Home Assistant discovery |
| all | 10.42.0.0/16, 10.43.0.0/16 | k3s pods and services reaching the host |

The router doesn't forward any of these from the internet, so "any" means LAN + tailnet in practice. Add ports for later apps with `firewall_extra_rules` in `ansible/inventory/group_vars/homelab.yml`.

Adding a new app's hostname: enable the chart's Ingress with `ingressClassName: traefik` and host `<app>.home.example.com`, no TLS block needed.

### Remote access (Tailscale)

The auth stack installs Tailscale on the server over SSH (on the host, not in Kubernetes), advertises `<server_ip>/32` as a subnet route and approves it through the Tailscale API. Away from home, with Tailscale on, the same URLs work:

```
phone (mobile data, Tailscale on)
  DNS: vault.home.example.com -> 192.168.1.50   (same record as at home)
  192.168.1.50 is routed through the tailnet to the server -> Traefik -> app
```

At home nothing changes, and devices without Tailscale (TVs, guests) keep working over the LAN. `kubectl` works remotely too, since it talks to `192.168.1.50:6443`.

One-time setup in the Tailscale admin console:

1. Access controls: allow the tag to be used:
   ```json
   "tagOwners": { "tag:homelab": ["autogroup:admin"] }
   ```
2. Settings → OAuth clients → Generate, with write scopes `auth_keys`, `devices:core`, `devices:routes` and tag `tag:homelab`.
3. Save it in Bitwarden as login `homelab/tailscale-oauth` (username = client ID, password = client secret).

The join key is single-use and expires after an hour; tagged devices don't expire. To re-join after reinstalling the OS: `cd infrastructure/auth && tofu apply -replace=module.tailscale.tailscale_tailnet_key.server`.

Linux clients need `tailscale up --accept-routes`; macOS, Windows, iOS and Android accept routes automatically. If a remote network uses the same subnet as home, the `/32` route still wins for the server's IP.

### Non-HTTP services

Non-HTTP services (AdGuard DNS on 53, MQTT on 1883) need their own Traefik entrypoints with hostPort plus `IngressRouteTCP`/`IngressRouteUDP`; add them with those apps.

## Prerequisites

- Server: Ubuntu Server with SSH password login, fixed IP via a DHCP reservation on the router. The first Ansible run (`make host-bootstrap`) asks for the password, then installs an automation key (`~/.ssh/homelab_ed25519`) and passwordless sudo; password login stays enabled.
- Laptop: `brew install opentofu ansible kubectl helm k9s gitleaks jq` (kubectl ≥ 1.31)
- GCP: access to bucket `gs://kshlab-tfstate` via Application Default Credentials:
  ```bash
  gcloud auth application-default login   # sign in with the account that owns the bucket
  ```
- Bitwarden account on **bitwarden.com** (or any instance outside this cluster). The in-cluster Vaultwarden can't be the source for secrets the cluster needs to rebuild itself.
- Bitwarden personal API key: Settings → Security → Keys → API Key
- Tailscale (see [Remote access](#remote-access-tailscale)): tag owner in the tailnet policy, OAuth client stored in Bitwarden

## State

Each OpenTofu stack has its own state, with native GCS locking:

```
gs://kshlab-tfstate/homelab/k3s/default.tfstate
gs://kshlab-tfstate/homelab/auth/default.tfstate
```

`auth` reads the k3s stack's outputs (API URL, credentials) with `terraform_remote_state`. Both are encrypted client-side with `TF_VAR_state_passphrase`, so losing the passphrase means losing the state. Provider versions are pinned in each stack's `.terraform.lock.hcl`; update with `make lock` after changing a version constraint.

## Bootstrap

Values files are gitignored (including `*.example`). Each folder's README shows what goes in them:

| File | README |
|---|---|
| `.env` | below |
| `ansible/inventory/hosts.yml`, `group_vars/homelab.yml` | [ansible/inventory](ansible/inventory/) |
| `infrastructure/k3s/terraform.tfvars` | [infrastructure/k3s](infrastructure/k3s/) |
| `infrastructure/auth/terraform.tfvars` | [infrastructure/auth](infrastructure/auth/) |

`.env`:

```bash
TF_VAR_state_passphrase=<at least 16 chars>
BW_EMAIL=<you@example.com>
BW_PASSWORD=<master password>
BW_CLIENTID=<user.xxxx>
BW_CLIENTSECRET=<client secret>
```

```bash
make host-bootstrap   # first time only: server SSH + sudo password
make apply            # host (Ansible) -> k3s -> auth
```

| Step | What | Values |
|---|---|---|
| `make host-bootstrap` | First Ansible run with the server password: creates/installs the SSH key, passwordless sudo | `ansible/inventory/` |
| `make host` | Ansible: connectivity checks, OS upgrade + auto security updates, DNS stub off, sysctls, firewall | `ansible/inventory/` |
| `make apply-k3s` | k3s install, kubeconfig, Argo CD bootstrap | `infrastructure/k3s/terraform.tfvars` |
| `make apply-auth` | Tailscale, Bitwarden secrets into the cluster, credentials back to Bitwarden | `infrastructure/auth/terraform.tfvars` |

**Fixed IP:** add a DHCP reservation for the server on the router, and use that address for `ansible_host` and `server_ip`. Ansible's preflight role prints the server's current address, gateway and DNS, and fails early if the gateway, DNS or HTTPS to the package/k3s/Tailscale hosts doesn't work.

**Updates:** `make host` runs a full `apt dist-upgrade`; between runs, unattended-upgrades installs security updates. If an update needs a reboot, Ansible says so; set `base_reboot_if_required: true` to reboot automatically.

The secrets wait for their namespaces (`kubectl wait --for=create`, 15 min timeout), which Argo CD's onboarding apps create. Re-run `make apply-auth` whenever a secret changes in Bitwarden.

| Command | Does |
|---|---|
| `make plan` | plan both stacks |
| `make host-check` | Ansible dry run with diff |
| `make host ARGS="--tags firewall"` | run one Ansible role (`access`, `preflight`, `base`, `firewall`) |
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
| `homelab/tailscale-oauth` | auth stack: Tailscale provider (join key, route approval) | username = OAuth client ID, password = client secret |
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
