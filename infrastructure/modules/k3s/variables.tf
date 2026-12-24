variable "server_ip" {
  description = "Static LAN IP of the server"
  type        = string
}

variable "ssh_user" {
  description = "SSH user with passwordless sudo"
  type        = string
}

variable "ssh_private_key_path" {
  description = "Path to the SSH private key"
  type        = string
}

variable "k3s_version" {
  description = "k3s release, e.g. v1.37.4+k3s1"
  type        = string
}

variable "extra_tls_sans" {
  description = "Extra API server SANs, e.g. Tailscale IP / MagicDNS name"
  type        = list(string)
  default     = []
}

variable "kubeconfig_path" {
  description = "Where to write the kubeconfig on this machine"
  type        = string
}

variable "auto_deploy_manifests" {
  description = "YAML documents placed in k3s's auto-deploy directory (applied by k3s on startup and on change)"
  type        = list(string)
  default     = []
}
