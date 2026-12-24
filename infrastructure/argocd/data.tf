data "terraform_remote_state" "k3s" {
  backend = "gcs"
  config = {
    bucket = "kshlab-tfstate"
    prefix = "homelab/k3s"
  }
}

data "bitwarden_project" "homelab" {
  id              = "47fb2401-f888-4e08-b542-b52a010f0897"
  organization_id = local.bitwarden_organization_id
}

# bcrypt hash of the Argo CD admin password
data "bitwarden_secret" "argocd_admin_password" {
  id              = "5a55eda2-bcd2-4d9b-a242-b52a011134c8"
  organization_id = local.bitwarden_organization_id
}
