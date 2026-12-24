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
  project_id      = data.bitwarden_project.homelab.id
  kubeconfig_path = local_sensitive_file.kubeconfig.filename
  labels          = { "argocd.argoproj.io/secret-type" = "repository" }

  static_data = {
    type     = "git"
    url      = var.gitops_repo.url
    username = var.gitops_repo.username
  }
  data = {
    password = var.gitops_repo.token_secret # gitleaks:allow (secret name, not a secret)
  }
}

module "app_secrets" {
  source   = "../modules/bitwarden-k8s-secret"
  for_each = var.app_secrets

  name            = each.key
  namespace       = each.value.namespace
  project_id      = data.bitwarden_project.homelab.id
  kubeconfig_path = local_sensitive_file.kubeconfig.filename
  data            = each.value.data
}

# ---------------------------------------------------------------------------
# Cluster -> Bitwarden (so access survives losing this laptop)
# ---------------------------------------------------------------------------

resource "bitwarden_secret" "kubeconfig" {
  count = var.store_cluster_credentials ? 1 : 0

  project_id = data.bitwarden_project.homelab.id
  key        = "homelab-kubeconfig"
  value      = local.k3s.kubeconfig
  note       = "k3s admin kubeconfig. Managed by infrastructure/auth."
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

resource "bitwarden_secret" "argocd_admin_password" {
  count = var.store_cluster_credentials ? 1 : 0

  project_id = data.bitwarden_project.homelab.id
  key        = "homelab-argocd-admin-password"
  value      = try(data.kubernetes_secret_v1.argocd_initial_admin[0].data["password"], "")
  note       = "Argo CD 'admin' password. Managed by infrastructure/auth."

  lifecycle {
    # Argo CD's initial secret is meant to be deleted after first login;
    # keep whatever was saved first.
    ignore_changes = [value]
  }
}
