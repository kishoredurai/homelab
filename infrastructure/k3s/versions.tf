terraform {
  required_version = ">= 1.8"

  backend "gcs" {
    bucket = "kshlab-tfstate"
    prefix = "homelab/k3s"
  }

  required_providers {
    external = {
      source  = "hashicorp/external"
      version = "~> 2.4"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.9"
    }
  }
}
