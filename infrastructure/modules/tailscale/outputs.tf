output "addresses" {
  description = "Tailscale IPs of the server"
  value       = data.tailscale_device.server.addresses
}

output "routes" {
  value = tailscale_device_subnet_routes.server.routes
}
