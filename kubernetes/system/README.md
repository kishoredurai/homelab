# system

Cluster tooling, deployed like apps.

- [traefik](traefik/) - the only entry point (80/443)
- [cert-manager](cert-manager/) - certificates
- [cert-manager-webhook-porkbun](cert-manager-webhook-porkbun/) - Let's Encrypt DNS-01 via Porkbun, ClusterIssuers
- [external-secrets](external-secrets/) - syncs secrets from Bitwarden Secrets Manager (ClusterSecretStore `bitwarden`)
- [newt](newt/) - Pangolin site connector for remote access (outbound tunnel to Pangolin Cloud)
