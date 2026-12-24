# Read by the auth stack via terraform_remote_state

output "api_server_url" {
  value = module.k3s.api_server_url
}

output "kubeconfig" {
  value     = module.k3s.kubeconfig
  sensitive = true
}

output "kubeconfig_path" {
  value = module.k3s.kubeconfig_path
}

output "credentials" {
  value     = module.k3s.credentials
  sensitive = true
}

output "server_ip" {
  value = var.server_ip
}

output "ssh_user" {
  value = var.ssh_user
}

output "ssh_private_key_path" {
  value = var.ssh_private_key_path
}
