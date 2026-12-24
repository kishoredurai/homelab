locals {
  ssh_key   = pathexpand(var.ssh_private_key_path)
  tls_sans  = join(" ", [for san in concat([var.server_ip], var.extra_tls_sans) : "--tls-san ${san}"])
  manifests = join("\n---\n", var.auto_deploy_manifests)
}

# k3s install. Host prep (packages, static IP, DNS, sysctls, Tailscale) is done by Ansible first.
resource "terraform_data" "k3s" {
  triggers_replace = [
    var.k3s_version,
    local.tls_sans,
  ]

  connection {
    type        = "ssh"
    host        = var.server_ip
    user        = var.ssh_user
    private_key = file(local.ssh_key)
  }

  provisioner "remote-exec" {
    inline = [
      # Built-in Traefik and ServiceLB disabled: Traefik is deployed by Argo CD
      # (kubernetes/system/traefik) and binds 80/443 on the node via hostPort
      "curl -sfL https://get.k3s.io | sudo INSTALL_K3S_VERSION='${var.k3s_version}' sh -s - server --disable traefik --disable servicelb --write-kubeconfig-mode 600 ${local.tls_sans}",
    ]
  }
}

# Read on every plan so the kubeconfig is always current, from any machine with SSH access.
# depends_on defers the read until after install when k3s is being (re)created.
data "external" "kubeconfig" {
  program = ["bash", "${path.module}/scripts/fetch-kubeconfig.sh"]
  query = {
    host = var.server_ip
    user = var.ssh_user
    key  = local.ssh_key
  }

  depends_on = [terraform_data.k3s]
}

resource "local_sensitive_file" "kubeconfig" {
  content         = data.external.kubeconfig.result.kubeconfig
  filename        = pathexpand(var.kubeconfig_path)
  file_permission = "0600"
}

# Manifests k3s applies itself (HelmChart CRs, etc.). Separate from the install so
# changing them doesn't re-run the k3s installer.
resource "terraform_data" "auto_deploy" {
  count = length(var.auto_deploy_manifests) > 0 ? 1 : 0

  triggers_replace = [sha256(local.manifests)]

  connection {
    type        = "ssh"
    host        = var.server_ip
    user        = var.ssh_user
    private_key = file(local.ssh_key)
  }

  provisioner "file" {
    content     = local.manifests
    destination = "/tmp/homelab-bootstrap.yaml"
  }

  provisioner "remote-exec" {
    inline = [
      "sudo install -m 600 -o root -g root /tmp/homelab-bootstrap.yaml /var/lib/rancher/k3s/server/manifests/homelab-bootstrap.yaml",
      "rm -f /tmp/homelab-bootstrap.yaml",
    ]
  }

  depends_on = [terraform_data.k3s]
}
