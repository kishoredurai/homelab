variable "name" {
  description = "Kubernetes Secret name"
  type        = string
}

variable "namespace" {
  description = "Namespace to create the Secret in (must already exist)"
  type        = string
}

variable "bitwarden_item" {
  description = "Name of the Bitwarden login item to read (must match exactly one item)"
  type        = string
}

variable "data" {
  description = <<-EOT
    Secret keys mapped to where the value comes from in the Bitwarden item:
    "username", "password", "notes", or "field:<custom field name>".
  EOT
  type        = map(string)

  validation {
    condition     = alltrue([for src in values(var.data) : contains(["username", "password", "notes"], src) || startswith(src, "field:")])
    error_message = "Each value must be username, password, notes or field:<name>."
  }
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
  description = "How long to wait for the namespace (created by Argo CD onboarding)"
  type        = string
  default     = "15m"
}
