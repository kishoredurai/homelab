output "values" {
  description = "Secret values by secret ID"
  sensitive   = true
  value       = { for id, s in data.bitwarden_secret.this : id => s.value }
  depends_on  = [data.bitwarden_project.this]
}
