variable "bitwarden_project" {
  description = "Name of the Bitwarden Secrets Manager project holding the secrets"
  type        = string
  default     = "homelab"
}

variable "app_secrets" {
  description = "Extra Kubernetes Secrets (on top of the built-in Porkbun credentials), keyed by Secret name"
  type = map(object({
    namespace = string
    data      = map(string) # Kubernetes key => Secrets Manager secret ID
  }))
  default = {}
}

variable "bws_access_token" {
  description = "Bitwarden machine-account token for External Secrets Operator. Set via BWS_ACCESS_TOKEN in .env."
  type        = string
  sensitive   = true
}
