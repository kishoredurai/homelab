locals {
  k3s = data.terraform_remote_state.k3s.outputs

  bitwarden_organization_id = "568b890c-b6fe-42f0-bf5d-b51600b116b8"
}
