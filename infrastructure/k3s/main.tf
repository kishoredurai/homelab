module "k3s" {
  source = "../modules/k3s"

  server_ip       = var.server_ip
  ssh_user        = var.ssh_user
  ssh_password    = var.ssh_password
  k3s_version     = var.k3s_version
  extra_tls_sans  = var.extra_tls_sans
  kubeconfig_path = var.kubeconfig_path
}
