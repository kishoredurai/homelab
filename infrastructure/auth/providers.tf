# Outputs of the k3s stack (apply it first)
data "terraform_remote_state" "k3s" {
  backend = "gcs"
  config = {
    bucket = "kshlab-tfstate"
    prefix = "homelab/k3s"
  }
}

locals {
  k3s = data.terraform_remote_state.k3s.outputs
}

# Bitwarden Secrets Manager. The machine account's access token comes from
# the environment: BWS_ACCESS_TOKEN
provider "bitwarden" {
  server                = var.bitwarden_server
  client_implementation = "embedded"
}

# The machine account needs read/write access to this project
data "bitwarden_project" "homelab" {
  id = var.bitwarden_project_id
}

provider "kubernetes" {
  host                   = local.k3s.api_server_url
  cluster_ca_certificate = local.k3s.credentials.cluster_ca_certificate
  client_certificate     = local.k3s.credentials.client_certificate
  client_key             = local.k3s.credentials.client_key
}
