# bitwarden-k8s-secret module

Reads one Bitwarden login item and creates a Kubernetes Secret. Waits for the namespace (created by Argo CD).

`data` maps secret keys to `username`, `password`, `notes` or `field:<name>`.
