variable "domain" {
  description = "Base domain; Argo CD is served at argocd.<domain>"
  type        = string
  default     = "home.kshlab.xyz"
}

variable "gitops_repo_url" {
  description = "Git repo the root app syncs"
  type        = string
  default     = "https://github.com/kishoredurai/homelab.git"
}

variable "gitops_revision" {
  description = "Branch or tag the root app tracks"
  type        = string
  default     = "main"
}

variable "chart_version" {
  description = "argo-cd Helm chart version"
  type        = string
  default     = "10.20.13"
}
