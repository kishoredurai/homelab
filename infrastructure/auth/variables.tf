variable "state_passphrase" {
  description = "Passphrase for state encryption (min 16 chars). Set via TF_VAR_state_passphrase."
  type        = string
  sensitive   = true
}

variable "bitwarden_server" {
  description = "Bitwarden server. Keep this outside the cluster (not the in-cluster Vaultwarden) so the cluster can be rebuilt from it."
  type        = string
  default     = "https://vault.bitwarden.com"
}

variable "gitops_repo" {
  description = "Private GitOps repo credentials for Argo CD. Leave null for a public repo."
  type = object({
    url            = string
    bitwarden_item = string # login item: username = git user, password = access token
  })
  default = null
}

variable "app_secrets" {
  description = "Kubernetes Secrets sourced from Bitwarden, keyed by Secret name"
  type = map(object({
    namespace      = string
    bitwarden_item = string
    data           = map(string) # secret key => username | password | notes | field:<name>
  }))
  default = {}
}

variable "store_cluster_credentials" {
  description = "Save the kubeconfig and Argo CD admin password into Bitwarden"
  type        = bool
  default     = true
}

variable "tailscale" {
  description = "Tailscale on the server. advertise_routes defaults to the server only (<server_ip>/32)."
  type = object({
    bitwarden_item   = optional(string, "homelab/tailscale-oauth")
    hostname         = optional(string, "homelab")
    tags             = optional(list(string), ["tag:homelab"])
    advertise_routes = optional(list(string))
  })
  default = {}
}
