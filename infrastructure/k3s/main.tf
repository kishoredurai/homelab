module "k3s" {
  source = "../modules/k3s"

  server_ip            = var.server_ip
  ssh_user             = var.ssh_user
  ssh_private_key_path = var.ssh_private_key_path
  k3s_version          = var.k3s_version
  extra_tls_sans       = var.extra_tls_sans
  kubeconfig_path      = var.kubeconfig_path

  # Installed by k3s's helm-controller; Argo CD then takes over from kubernetes/argocd
  auto_deploy_manifests = [
    templatefile("${path.module}/manifests/argocd.yaml.tftpl", {
      chart_version = var.argocd_chart_version
      domain        = var.domain
    }),
    templatefile("${path.module}/manifests/root-app.yaml.tftpl", {
      repo_url = var.gitops_repo_url
      revision = var.gitops_revision
    }),
  ]
}
