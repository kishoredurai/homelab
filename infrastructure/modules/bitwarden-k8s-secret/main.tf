data "bitwarden_item_login" "this" {
  search = var.bitwarden_item
}

locals {
  item = data.bitwarden_item_login.this

  builtin = {
    username = local.item.username
    password = local.item.password
    notes    = local.item.notes
  }

  fields = {
    for f in local.item.field : f.name => (f.hidden != null && f.hidden != "" ? f.hidden : f.text)
  }

  data = {
    for key, src in var.data : key => (
      startswith(src, "field:") ? local.fields[trimprefix(src, "field:")] : local.builtin[src]
    )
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
  data = merge(var.static_data, local.data)

  depends_on = [terraform_data.namespace]
}
