variable "state_passphrase" {
  description = "Passphrase for state encryption (min 16 chars). Set via TF_VAR_state_passphrase."
  type        = string
  sensitive   = true
}

variable "kubeconfig_path" {
  description = "Kubeconfig written by 00-k3s"
  type        = string
  default     = "~/.kube/homelab.yaml"
}

variable "gitops_repo_url" {
  description = "Git repo Argo CD watches"
  type        = string
}

variable "gitops_revision" {
  description = "Branch/tag Argo CD tracks"
  type        = string
  default     = "main"
}

variable "argocd_chart_version" {
  type    = string
  default = "10.20.13"
}

variable "argocd_apps_chart_version" {
  type    = string
  default = "2.0.10"
}
