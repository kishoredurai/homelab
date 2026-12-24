variable "server_ip" {
  description = "LAN IP of the server (SSH target)"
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

variable "hostname" {
  description = "Device name in the tailnet"
  type        = string
  default     = "homelab"
}

variable "tags" {
  description = "Tags for the device. Must be listed under tagOwners in the tailnet policy."
  type        = list(string)
  default     = ["tag:homelab"]
}

variable "advertise_routes" {
  description = "LAN routes reachable through this device, e.g. [\"192.168.1.50/32\"]"
  type        = list(string)
}
