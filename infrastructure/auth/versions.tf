terraform {
  required_version = ">= 1.8"

  # gs://kshlab-tfstate/homelab/auth/default.tfstate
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
    tailscale = {
      source  = "tailscale/tailscale"
      version = "~> 0.30"
    }
  }

  # State is encrypted client-side before it reaches GCS. The same key reads
  # the k3s stack's state (terraform_remote_state).
  encryption {
    key_provider "pbkdf2" "main" {
      passphrase = var.state_passphrase
    }
    method "aes_gcm" "main" {
      keys = key_provider.pbkdf2.main
    }
    state {
      method = method.aes_gcm.main
    }
    plan {
      method = method.aes_gcm.main
    }
    remote_state_data_sources {
      default {
        method = method.aes_gcm.main
      }
    }
  }
}
