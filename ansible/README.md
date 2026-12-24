# ansible

Configures the server's OS. Runs before the OpenTofu stacks.

| Role | Does |
|---|---|
| `access` | SSH key for automation, passwordless sudo |
| `preflight` | Checks gateway, DNS and HTTPS (read-only) |
| `base` | OS upgrade, auto security updates, sysctls, media disk |
| `firewall` | ufw: deny incoming except needed ports |

```bash
make host-bootstrap   # first run: asks for the server's SSH and sudo password
make host             # later runs: uses the SSH key
make host-check       # dry run with diff
```

Values: see [inventory/](inventory/).
