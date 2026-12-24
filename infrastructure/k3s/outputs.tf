output "api_server_url" {
  description = "k3s API server URL"
  value       = module.k3s.api_server_url
}

output "kubeconfig" {
  description = "Admin kubeconfig"
  value       = module.k3s.kubeconfig
  sensitive   = true
}

output "kubeconfig_path" {
  description = "Local kubeconfig file"
  value       = module.k3s.kubeconfig_path
}

output "credentials" {
  description = "Client credentials for the helm/kubernetes providers"
  value       = module.k3s.credentials
  sensitive   = true
}
