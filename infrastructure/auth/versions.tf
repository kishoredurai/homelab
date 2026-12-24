terraform {
  required_version = ">= 1.8"

  backend "gcs" {
    bucket = "kshlab-tfstate"
    prefix = "homelab/auth"
  }

  required_providers {
    bitwarden = {
      source  = "maxlaverse/bitwarden"
      version = "~> 0.24"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 3.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.9"
    }
  }
}
