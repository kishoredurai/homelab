variable "namespace" {
  description = "Namespace for Argo CD (created by this module)"
  type        = string
  default     = "argocd"
}

variable "chart_version" {
  description = "argo-cd Helm chart version"
  type        = string
  default     = "10.20.13"
}

variable "apps_chart_version" {
  description = "argocd-apps Helm chart version (root app)"
  type        = string
  default     = "2.0.10"
}

variable "domain" {
  description = "Base domain; Argo CD is served at argocd.<domain>"
  type        = string
}

variable "admin_password_hash" {
  description = "bcrypt hash of the admin password ($2a$...)"
  type        = string
  sensitive   = true
}

variable "gitops_repo_url" {
  description = "Git repo the root app syncs"
  type        = string
}

variable "gitops_revision" {
  description = "Branch or tag the root app tracks"
  type        = string
  default     = "main"
}

variable "gitops_repo_credentials" {
  description = "Username/token for a private GitOps repo. Null for a public repo."
  type = object({
    username = string
    password = string
  })
  default   = null
  sensitive = true
}
