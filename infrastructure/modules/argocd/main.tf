resource "kubernetes_namespace_v1" "argocd" {
  metadata {
    name = var.namespace
  }
}

resource "helm_release" "argocd" {
  name       = "argocd"
  namespace  = kubernetes_namespace_v1.argocd.metadata[0].name
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argo-cd"
  version    = var.chart_version

  values = [yamlencode({
    global = {
      domain = "argocd.${var.domain}"
    }
    configs = {
      params = {
        # TLS is terminated at Traefik
        "server.insecure" = true
      }
    }
    server = {
      ingress = {
        enabled          = true
        ingressClassName = "traefik"
      }
    }
    dex = {
      enabled = false
    }
  })]

  set_sensitive = concat(
    [{
      name  = "configs.secret.argocdServerAdminPassword"
      value = var.admin_password_hash
    }],
    var.gitops_repo_credentials == null ? [] : [
      { name = "configs.repositories.gitops.url", value = var.gitops_repo_url },
      { name = "configs.repositories.gitops.type", value = "git" },
      { name = "configs.repositories.gitops.username", value = var.gitops_repo_credentials.username },
      { name = "configs.repositories.gitops.password", value = var.gitops_repo_credentials.password },
    ],
  )
}

resource "helm_release" "root_app" {
  name       = "argocd-root"
  namespace  = kubernetes_namespace_v1.argocd.metadata[0].name
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argocd-apps"
  version    = var.apps_chart_version

  values = [yamlencode({
    applications = {
      root = {
        namespace  = var.namespace
        project    = "default"
        finalizers = ["resources-finalizer.argocd.argoproj.io"]
        source = {
          repoURL        = var.gitops_repo_url
          targetRevision = var.gitops_revision
          path           = "kubernetes/argocd"
          directory      = { recurse = true }
        }
        destination = {
          server    = "https://kubernetes.default.svc"
          namespace = var.namespace
        }
        syncPolicy = {
          automated = { prune = true, selfHeal = true }
        }
      }
    }
  })]

  depends_on = [helm_release.argocd]
}
