module "argocd" {
  source = "../modules/argocd"

  chart_version       = var.chart_version
  domain              = var.domain
  admin_password_hash = data.bitwarden_secret.argocd_admin_password.value
  gitops_repo_url     = var.gitops_repo_url
  gitops_revision     = var.gitops_revision
}
