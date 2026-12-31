# ansible

Configures the server's OS. Runs before the OpenTofu stacks.

| Role | Does |
|---|---|
| `access` | Passwordless sudo (for OpenTofu) |
| `preflight` | Checks gateway, DNS and HTTPS (read-only) |
| `base` | OS upgrade, auto security updates, sysctls, media disk |
| `firewall` | ufw: deny incoming except needed ports |
| `beszel_agent` | Beszel monitoring agent, connected to your hub (incl. S.M.A.R.T.) |
| `health` | smartd self-tests; data-disk check that Beszel alerts on |

```bash
make host             # SSH password from SSH_PASSWORD in .env
make host-check       # dry run with diff
```

Values: see [inventory/](inventory/).
