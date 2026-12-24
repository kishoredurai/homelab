# Kubeconfig for `kubectl wait` steps, kept inside .terraform/ (gitignored, per machine)
resource "local_sensitive_file" "kubeconfig" {
  content         = local.k3s.kubeconfig
  filename        = "${path.root}/.terraform/kubeconfig"
  file_permission = "0600"
}

# ---------------------------------------------------------------------------
# Bitwarden -> cluster
# ---------------------------------------------------------------------------

module "gitops_repo" {
  source = "../modules/bitwarden-k8s-secret"
  count  = var.gitops_repo == null ? 0 : 1

  name            = "gitops-repo"
  namespace       = "argocd"
  bitwarden_item  = var.gitops_repo.bitwarden_item
  kubeconfig_path = local_sensitive_file.kubeconfig.filename
  labels          = { "argocd.argoproj.io/secret-type" = "repository" }

  static_data = {
    type = "git"
    url  = var.gitops_repo.url
  }
  data = {
    username = "username"
    password = "password" # gitleaks:allow (Bitwarden field name, not a secret)
  }
}

module "app_secrets" {
  source   = "../modules/bitwarden-k8s-secret"
  for_each = var.app_secrets

  name            = each.key
  namespace       = each.value.namespace
  bitwarden_item  = each.value.bitwarden_item
  kubeconfig_path = local_sensitive_file.kubeconfig.filename
  data            = each.value.data
}

# ---------------------------------------------------------------------------
# Remote access
# ---------------------------------------------------------------------------

module "tailscale" {
  source = "../modules/tailscale"

  server_ip            = local.k3s.server_ip
  ssh_user             = local.k3s.ssh_user
  ssh_private_key_path = local.k3s.ssh_private_key_path
  hostname             = var.tailscale.hostname
  tags                 = var.tailscale.tags
  advertise_routes     = coalesce(var.tailscale.advertise_routes, ["${local.k3s.server_ip}/32"])
}

# ---------------------------------------------------------------------------
# Cluster -> Bitwarden (so access survives losing this laptop)
# ---------------------------------------------------------------------------

resource "bitwarden_item_secure_note" "kubeconfig" {
  count = var.store_cluster_credentials ? 1 : 0

  name  = "homelab/kubeconfig"
  notes = local.k3s.kubeconfig
}

# Argo CD is installed asynchronously by k3s's helm-controller
resource "terraform_data" "argocd_initial_admin" {
  count = var.store_cluster_credentials ? 1 : 0

  provisioner "local-exec" {
    command = "kubectl --kubeconfig '${local_sensitive_file.kubeconfig.filename}' -n argocd wait --for=create secret/argocd-initial-admin-secret --timeout=15m"
  }
}

data "kubernetes_secret_v1" "argocd_initial_admin" {
  count = var.store_cluster_credentials ? 1 : 0

  metadata {
    name      = "argocd-initial-admin-secret"
    namespace = "argocd"
  }

  depends_on = [terraform_data.argocd_initial_admin]
}

resource "bitwarden_item_login" "argocd_admin" {
  count = var.store_cluster_credentials ? 1 : 0

  name     = "homelab/argocd-admin"
  username = "admin"
  password = try(data.kubernetes_secret_v1.argocd_initial_admin[0].data["password"], null)

  lifecycle {
    # Argo CD's initial secret is meant to be deleted after first login;
    # keep whatever was saved first.
    ignore_changes = [password]
  }
}
