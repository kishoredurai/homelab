# tailscale module

- Creates a one-time, tagged join key
- Installs Tailscale on the host over SSH and joins
- Approves `advertise_routes`

Re-join after an OS reinstall: `tofu apply -replace=module.tailscale.tailscale_tailnet_key.server`.
