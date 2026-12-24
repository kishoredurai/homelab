# Token from BWS_ACCESS_TOKEN
provider "bitwarden" {
  server                = "https://vault.bitwarden.com"
  client_implementation = "embedded"
}

provider "kubernetes" {
  host                   = local.k3s.api_server_url
  cluster_ca_certificate = local.k3s.credentials.cluster_ca_certificate
  client_certificate     = local.k3s.credentials.client_certificate
  client_key             = local.k3s.credentials.client_key
}

provider "helm" {
  kubernetes = {
    host                   = local.k3s.api_server_url
    cluster_ca_certificate = local.k3s.credentials.cluster_ca_certificate
    client_certificate     = local.k3s.credentials.client_certificate
    client_key             = local.k3s.credentials.client_key
  }
}
