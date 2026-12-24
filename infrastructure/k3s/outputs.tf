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
