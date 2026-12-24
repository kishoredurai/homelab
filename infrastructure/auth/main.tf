module "bitwarden" {
  source = "../modules/bitwarden"

  project    = var.bitwarden_project
  secret_ids = toset(flatten([for s in var.app_secrets : values(s.data)]))
}

resource "local_sensitive_file" "kubeconfig" {
  content         = local.k3s.kubeconfig
  filename        = "${path.root}/.terraform/kubeconfig"
  file_permission = "0600"
}

# Namespaces are created by Argo CD's onboarding apps, not OpenTofu
resource "terraform_data" "namespace" {
  for_each = toset([for s in var.app_secrets : s.namespace])

  triggers_replace = [each.key]

  provisioner "local-exec" {
    command = "kubectl --kubeconfig '${local_sensitive_file.kubeconfig.filename}' wait --for=create namespace/${each.key} --timeout=15m"
  }
}

resource "kubernetes_secret_v1" "this" {
  for_each = var.app_secrets

  metadata {
    name      = each.key
    namespace = each.value.namespace
    labels    = { "app.kubernetes.io/managed-by" = "opentofu" }
  }

  data = { for k, id in each.value.data : k => module.bitwarden.values[id] }

  depends_on = [terraform_data.namespace]
}
