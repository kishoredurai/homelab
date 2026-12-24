terraform {
  required_version = ">= 1.8"

  backend "gcs" {
    bucket = "kshlab-tfstate"
    prefix = "homelab/argocd"
  }

  required_providers {
    bitwarden = {
      source  = "maxlaverse/bitwarden"
      version = "~> 0.24"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 3.3"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 3.0"
    }
  }
}
