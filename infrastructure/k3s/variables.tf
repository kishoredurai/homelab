variable "state_passphrase" {
  description = "Passphrase for state encryption (min 16 chars). Set via TF_VAR_state_passphrase."
  type        = string
  sensitive   = true
}

variable "server_ip" {
  description = "LAN IP of the server (fixed with a DHCP reservation)"
  type        = string
}

variable "ssh_user" {
  description = "SSH user with passwordless sudo"
  type        = string
}

variable "ssh_private_key_path" {
  description = "SSH private key (created by Ansible's access role)"
  type        = string
  default     = "~/.ssh/homelab_ed25519"
}

variable "k3s_version" {
  description = "k3s release, see https://github.com/k3s-io/k3s/releases"
  type        = string
  default     = "v1.37.4+k3s1"
}

variable "extra_tls_sans" {
  description = "Extra API server SANs, e.g. Tailscale IP / MagicDNS name"
  type        = list(string)
  default     = []
}

variable "kubeconfig_path" {
  type    = string
  default = "~/.kube/homelab.yaml"
}

variable "domain" {
  description = "Base domain for LAN hostnames, e.g. home.example.com -> argocd.home.example.com"
  type        = string
}

variable "gitops_repo_url" {
  description = "Git repo Argo CD watches"
  type        = string
}

variable "gitops_revision" {
  type    = string
  default = "main"
}

variable "argocd_chart_version" {
  type    = string
  default = "10.20.13"
}
