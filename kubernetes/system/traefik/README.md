# traefik

DaemonSet binding ports 80/443 on the server (hostPort). HTTP redirects to HTTPS. Default IngressClass. Read timeout 600s on 443 for large uploads.

Default TLS certificate: wildcard `*.home.kshlab.xyz` from Let's Encrypt (`manifests/wildcard-certificate.yaml`), so apps need no TLS config.

Dashboard: `https://traefik.home.kshlab.xyz/dashboard/`
