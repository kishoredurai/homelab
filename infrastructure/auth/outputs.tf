output "app_secrets" {
  description = "Secrets created from Bitwarden"
  value       = { for k, m in module.app_secrets : k => "${m.namespace}/${m.name}" }
}

output "tailscale_addresses" {
  description = "Server's Tailscale IPs"
  value       = module.tailscale.addresses
}
