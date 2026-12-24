output "secrets" {
  description = "Kubernetes Secrets created"
  value       = { for k, s in kubernetes_secret_v1.this : k => "${s.metadata[0].namespace}/${s.metadata[0].name}" }
}
