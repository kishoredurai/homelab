terraform {
  required_version = ">= 1.8"

  # gs://kshlab-tfstate/homelab/k3s/default.tfstate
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

  # State is encrypted client-side before it reaches GCS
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
  }
}
