variable "server_ip" {
  description = "LAN IP of the server. Set via SSH_HOST in .env."
  type        = string
}

variable "ssh_user" {
  description = "SSH user (passwordless sudo). Set via SSH_USER in .env."
  type        = string
}

variable "ssh_password" {
  description = "SSH password for ssh_user. Set via SSH_PASSWORD in .env."
  type        = string
  sensitive   = true
}

variable "k3s_version" {
  description = "k3s release, see https://github.com/k3s-io/k3s/releases"
  type        = string
  default     = "v1.37.4+k3s1"
}

variable "extra_tls_sans" {
  description = "Extra API server SANs (hostnames/IPs kubectl may use)"
  type        = list(string)
  default     = []
}

variable "kubeconfig_path" {
  description = "Where to write the kubeconfig on this machine"
  type        = string
  default     = "~/.kube/homelab.yaml"
}
