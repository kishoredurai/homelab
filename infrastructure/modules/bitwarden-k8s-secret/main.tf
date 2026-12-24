# One lookup per value, by secret key (name) in Bitwarden Secrets Manager
data "bitwarden_secret" "this" {
  for_each = var.data

  key = each.value

  lifecycle {
    postcondition {
      condition     = self.project_id == var.project_id
      error_message = "Bitwarden secret \"${each.value}\" is not in the homelab project."
    }
  }
}

# Namespaces are created by Argo CD's onboarding apps, not OpenTofu
resource "terraform_data" "namespace" {
  triggers_replace = [var.namespace]

  provisioner "local-exec" {
    command = "kubectl --kubeconfig '${var.kubeconfig_path}' wait --for=create namespace/${var.namespace} --timeout=${var.wait_timeout}"
  }
}

resource "kubernetes_secret_v1" "this" {
  metadata {
    name      = var.name
    namespace = var.namespace
    labels = merge(
      { "app.kubernetes.io/managed-by" = "opentofu" },
      var.labels,
    )
  }

  type = var.type
  data = merge(
    var.static_data,
    { for k, s in data.bitwarden_secret.this : k => s.value },
  )

  depends_on = [terraform_data.namespace]
}
