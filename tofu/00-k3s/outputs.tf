output "kubeconfig_path" {
  value = pathexpand(var.kubeconfig_path)
}
