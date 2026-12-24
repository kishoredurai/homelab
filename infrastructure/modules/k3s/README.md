# k3s module

- Installs k3s with `--disable traefik --disable servicelb`
- Fetches the kubeconfig over SSH on every plan
- Copies `auto_deploy_manifests` to `/var/lib/rancher/k3s/server/manifests/`

Outputs: `kubeconfig`, `credentials`, `api_server_url`, `kubeconfig_path`.
