variable "bitwarden_project" {
  description = "Name of the Bitwarden Secrets Manager project holding the secrets"
  type        = string
}

variable "app_secrets" {
  description = "Kubernetes Secrets, keyed by Secret name"
  type = map(object({
    namespace = string
    data      = map(string) # Kubernetes key => Secrets Manager secret ID
  }))
  default = {}
}
