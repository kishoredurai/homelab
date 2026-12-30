locals {
  # Kubernetes Secret name => namespace + (key => Bitwarden secret ID)
  secrets = merge({
    porkbun-api-credentials = {
      namespace = "cert-manager"
      data = {
        api-key    = "1fab3bde-5240-4094-a59f-b52a013d8e40" # gitleaks:allow (Bitwarden secret ID)
        secret-key = "74fa7fa6-f2eb-4c6e-8144-b52a013dad25" # gitleaks:allow (Bitwarden secret ID)
      }
    }
  }, var.app_secrets)
}

module "bitwarden" {
  source = "../modules/bitwarden"

  project    = var.bitwarden_project
  secret_ids = toset(flatten([for s in local.secrets : values(s.data)]))
}

resource "local_sensitive_file" "kubeconfig" {
  content         = local.k3s.kubeconfig
  filename        = "${path.root}/.terraform/kubeconfig"
  file_permission = "0600"
}

# Namespaces are created by Argo CD (charts/app), not OpenTofu
resource "terraform_data" "namespace" {
  for_each = toset(concat([for s in local.secrets : s.namespace], ["external-secrets"]))

  triggers_replace = [each.key]

  provisioner "local-exec" {
    command = "kubectl --kubeconfig '${local_sensitive_file.kubeconfig.filename}' wait --for=create namespace/${each.key} --timeout=15m"
  }
}

resource "kubernetes_secret_v1" "this" {
  for_each = local.secrets

  metadata {
    name      = each.key
    namespace = each.value.namespace
    labels    = { "app.kubernetes.io/managed-by" = "opentofu" }
  }

  data = { for k, id in each.value.data : k => module.bitwarden.values[id] }

  depends_on = [terraform_data.namespace]
}

# Machine-account token for External Secrets Operator (ClusterSecretStore "bitwarden").
# The only secret ESO can't fetch itself.
resource "kubernetes_secret_v1" "bitwarden_access_token" {
  metadata {
    name      = "bitwarden-access-token"
    namespace = "external-secrets"
    labels    = { "app.kubernetes.io/managed-by" = "opentofu" }
  }

  data = { token = var.bws_access_token }

  depends_on = [terraform_data.namespace]
}
