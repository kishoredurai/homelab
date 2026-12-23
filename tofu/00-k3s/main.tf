locals {
  ssh_key    = pathexpand(var.ssh_private_key_path)
  kubeconfig = pathexpand(var.kubeconfig_path)
  tls_sans   = join(" ", [for san in concat([var.server_ip], var.extra_tls_sans) : "--tls-san ${san}"])
}

resource "terraform_data" "k3s" {
  # Re-run when the k3s version, SANs or host script change
  triggers_replace = [
    var.k3s_version,
    local.tls_sans,
    filesha256("${path.module}/scripts/host-setup.sh"),
  ]

  connection {
    type        = "ssh"
    host        = var.server_ip
    user        = var.ssh_user
    private_key = file(local.ssh_key)
  }

  provisioner "file" {
    source      = "${path.module}/scripts/host-setup.sh"
    destination = "/tmp/host-setup.sh"
  }

  provisioner "remote-exec" {
    inline = [
      "sudo bash /tmp/host-setup.sh",
      # servicelb disabled: MetalLB provides LoadBalancer IPs
      "curl -sfL https://get.k3s.io | sudo INSTALL_K3S_VERSION='${var.k3s_version}' sh -s - server --disable servicelb --write-kubeconfig-mode 600 ${local.tls_sans}",
    ]
  }

  # Copy kubeconfig to this machine, pointing at the server instead of localhost
  provisioner "local-exec" {
    command = <<-EOT
      mkdir -p "$(dirname '${local.kubeconfig}')"
      ssh -o StrictHostKeyChecking=accept-new -i '${local.ssh_key}' ${var.ssh_user}@${var.server_ip} sudo cat /etc/rancher/k3s/k3s.yaml \
        | sed 's/127.0.0.1/${var.server_ip}/' > '${local.kubeconfig}'
      chmod 600 '${local.kubeconfig}'
    EOT
  }
}
