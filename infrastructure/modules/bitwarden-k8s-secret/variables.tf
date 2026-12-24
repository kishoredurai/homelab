variable "name" {
  description = "Kubernetes Secret name"
  type        = string
}

variable "namespace" {
  description = "Namespace to create the Secret in (created by Argo CD onboarding)"
  type        = string
}

variable "project_id" {
  description = "Bitwarden Secrets Manager project every secret must belong to"
  type        = string
}

variable "data" {
  description = "Kubernetes Secret key => Bitwarden Secrets Manager secret key (name)"
  type        = map(string)
}

variable "static_data" {
  description = "Non-secret keys added as-is"
  type        = map(string)
  default     = {}
}

variable "labels" {
  type    = map(string)
  default = {}
}

variable "type" {
  type    = string
  default = "Opaque"
}

variable "kubeconfig_path" {
  description = "Kubeconfig used to wait for the namespace to exist"
  type        = string
}

variable "wait_timeout" {
  description = "How long to wait for the namespace"
  type        = string
  default     = "15m"
}
