variable "project" {
  description = "Name of the Bitwarden Secrets Manager project the secrets must belong to"
  type        = string
}

variable "secret_ids" {
  description = "Secrets Manager secret IDs to fetch"
  type        = set(string)
}
