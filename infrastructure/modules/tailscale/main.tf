locals {
  ssh_key = pathexpand(var.ssh_private_key_path)
}

# One-time key used only to join; tagged devices don't expire.
# Expired keys are not recreated: the server is already joined. To re-join
# (e.g. after reinstalling the OS): tofu apply -replace=<this resource>.
resource "tailscale_tailnet_key" "server" {
  description         = "homelab server join"
  reusable            = false
  ephemeral           = false
  preauthorized       = true
  expiry              = 3600
  tags                = var.tags
  recreate_if_invalid = "never"
}

# Install on the host (not in Kubernetes) so remote access survives a broken cluster
resource "terraform_data" "install" {
  triggers_replace = [
    var.hostname,
    join(",", sort(var.tags)),
    join(",", sort(var.advertise_routes)),
    tailscale_tailnet_key.server.id,
  ]

  connection {
    type        = "ssh"
    host        = var.server_ip
    user        = var.ssh_user
    private_key = file(local.ssh_key)
  }

  provisioner "file" {
    content     = tailscale_tailnet_key.server.key
    destination = "/tmp/tailscale-authkey"
  }

  provisioner "remote-exec" {
    inline = [
      "set -e",
      "chmod 600 /tmp/tailscale-authkey",
      "command -v tailscale >/dev/null || curl -fsSL https://tailscale.com/install.sh | sudo sh",
      # Subnet routing needs forwarding
      "printf 'net.ipv4.ip_forward = 1\\nnet.ipv6.conf.all.forwarding = 1\\n' | sudo tee /etc/sysctl.d/99-tailscale.conf >/dev/null",
      "sudo sysctl -p /etc/sysctl.d/99-tailscale.conf >/dev/null",
      # --reset makes the flags declarative; --accept-dns=false keeps the host's (and k3s's) DNS untouched
      "sudo tailscale up --reset --auth-key=file:/tmp/tailscale-authkey --hostname=${var.hostname} --advertise-tags=${join(",", var.tags)} --advertise-routes=${join(",", var.advertise_routes)} --accept-dns=false",
      "rm -f /tmp/tailscale-authkey",
    ]
  }
}

data "tailscale_device" "server" {
  hostname = var.hostname
  wait_for = "120s"

  depends_on = [terraform_data.install]
}

# Approve the advertised routes so they work without a click in the admin console
resource "tailscale_device_subnet_routes" "server" {
  device_id = data.tailscale_device.server.node_id
  routes    = var.advertise_routes
}
