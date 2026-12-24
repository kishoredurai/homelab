locals {
  tls_sans = join(" ", [for san in concat([var.server_ip], var.extra_tls_sans) : "--tls-san ${san}"])
}

resource "terraform_data" "k3s" {
  triggers_replace = [
    var.k3s_version,
    local.tls_sans,
  ]

  connection {
    type     = "ssh"
    host     = var.server_ip
    user     = var.ssh_user
    password = var.ssh_password
  }

  provisioner "remote-exec" {
    inline = [
      # Traefik comes from Argo CD and binds 80/443 via hostPort, so neither built-in is needed
      "curl -sfL https://get.k3s.io | sudo INSTALL_K3S_VERSION='${var.k3s_version}' sh -s - server --disable traefik --disable servicelb --write-kubeconfig-mode 600 ${local.tls_sans}",
    ]
  }
}

# depends_on defers the read until after install when k3s is being (re)created
data "external" "kubeconfig" {
  program = ["bash", "${path.module}/scripts/fetch-kubeconfig.sh"]
  query = {
    host     = var.server_ip
    user     = var.ssh_user
    password = var.ssh_password
  }

  depends_on = [terraform_data.k3s]
}

resource "local_sensitive_file" "kubeconfig" {
  content         = data.external.kubeconfig.result.kubeconfig
  filename        = pathexpand(var.kubeconfig_path)
  file_permission = "0600"
}
