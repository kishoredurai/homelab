output "api_server_url" {
  description = "k3s API server URL"
  value       = "https://${var.server_ip}:6443"
}

output "kubeconfig" {
  description = "Admin kubeconfig pointing at the server IP"
  value       = data.external.kubeconfig.result.kubeconfig
  sensitive   = true
}

output "kubeconfig_path" {
  description = "Local kubeconfig file (depends on it being written)"
  value       = local_sensitive_file.kubeconfig.filename
}

output "credentials" {
  description = "Decoded client credentials for the kubernetes provider"
  sensitive   = true
  value = {
    cluster_ca_certificate = base64decode(yamldecode(data.external.kubeconfig.result.kubeconfig).clusters[0].cluster["certificate-authority-data"])
    client_certificate     = base64decode(yamldecode(data.external.kubeconfig.result.kubeconfig).users[0].user["client-certificate-data"])
    client_key             = base64decode(yamldecode(data.external.kubeconfig.result.kubeconfig).users[0].user["client-key-data"])
  }
}
