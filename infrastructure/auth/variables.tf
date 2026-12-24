variable "state_passphrase" {
  description = "Passphrase for state encryption (min 16 chars). Set via TF_VAR_state_passphrase."
  type        = string
  sensitive   = true
}

variable "bitwarden_server" {
  description = "Bitwarden server (https://vault.bitwarden.eu for EU accounts)"
  type        = string
  default     = "https://vault.bitwarden.com"
}

variable "bitwarden_project_id" {
  description = "Bitwarden Secrets Manager project holding the homelab secrets"
  type        = string
}

variable "gitops_repo" {
  description = "Private GitOps repo credentials for Argo CD. Leave null for a public repo."
  type = object({
    url          = string
    username     = string
    token_secret = string # Secrets Manager key holding the access token
  })
  default = null
}

variable "app_secrets" {
  description = "Kubernetes Secrets from Bitwarden Secrets Manager, keyed by Secret name"
  type = map(object({
    namespace = string
    data      = map(string) # Kubernetes key => Secrets Manager secret key
  }))
  default = {}
}

variable "store_cluster_credentials" {
  description = "Save the kubeconfig and Argo CD admin password into the Bitwarden project"
  type        = bool
  default     = true
}
