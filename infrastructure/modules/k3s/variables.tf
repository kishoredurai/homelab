variable "server_ip" {
  description = "Static LAN IP of the server"
  type        = string
}

variable "ssh_user" {
  description = "SSH user with passwordless sudo"
  type        = string
}

variable "ssh_password" {
  description = "SSH password for ssh_user"
  type        = string
  sensitive   = true
}

variable "k3s_version" {
  description = "k3s release, e.g. v1.37.4+k3s1"
  type        = string
}

variable "extra_tls_sans" {
  description = "Extra API server SANs (hostnames/IPs kubectl may use)"
  type        = list(string)
  default     = []
}

variable "kubeconfig_path" {
  description = "Where to write the kubeconfig on this machine"
  type        = string
}
