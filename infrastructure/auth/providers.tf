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

# Credentials come from the environment:
#   BW_EMAIL, BW_PASSWORD, BW_CLIENTID, BW_CLIENTSECRET
provider "bitwarden" {
  server                = var.bitwarden_server
  client_implementation = "embedded"
}

provider "kubernetes" {
  host                   = local.k3s.api_server_url
  cluster_ca_certificate = local.k3s.credentials.cluster_ca_certificate
  client_certificate     = local.k3s.credentials.client_certificate
  client_key             = local.k3s.credentials.client_key
}

# OAuth client stored in Bitwarden: username = client ID, password = client secret.
# Scopes needed on the client: auth_keys, devices:core, devices:routes (all write).
data "bitwarden_item_login" "tailscale" {
  search = var.tailscale.bitwarden_item
}

provider "tailscale" {
  oauth_client_id     = data.bitwarden_item_login.tailscale.username
  oauth_client_secret = data.bitwarden_item_login.tailscale.password
  scopes              = ["auth_keys", "devices:core", "devices:routes"]
}
