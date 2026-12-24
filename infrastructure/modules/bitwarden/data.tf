data "bitwarden_secret" "this" {
  for_each = var.secret_ids

  id = each.key
}

# The provider fetches projects by ID only, so check each secret's project name
data "bitwarden_project" "this" {
  for_each = toset([for s in data.bitwarden_secret.this : s.project_id])

  id = each.key

  lifecycle {
    postcondition {
      condition     = self.name == var.project
      error_message = "A secret comes from Bitwarden project \"${self.name}\", expected \"${var.project}\"."
    }
  }
}
