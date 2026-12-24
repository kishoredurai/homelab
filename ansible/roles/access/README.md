# access

First run logs in with the server password. This role then:

- creates `~/.ssh/homelab_ed25519` on your machine (if missing)
- authorizes it for the SSH user on the server
- enables passwordless sudo for that user (OpenTofu needs it)

Password login stays on. Set `access_disable_password_auth: true` to allow keys only.
