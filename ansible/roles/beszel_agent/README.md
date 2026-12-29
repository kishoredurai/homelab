# beszel_agent

Installs the [Beszel](https://github.com/henrygd/beszel) monitoring agent (pinned `.deb`) and connects it to your existing hub. The agent connects out to the hub (`HUB_URL` + `TOKEN`), so no firewall port is opened.

In the hub: **Add system** → copy the public key and token, then in `.env`:

```bash
BESZEL_HUB_URL=https://beszel.example.com
BESZEL_KEY=ssh-ed25519 AAAA...
BESZEL_TOKEN=<token>
```

```bash
make host ARGS="--tags beszel"
```

Reports disk usage for the data disk `/mnt/backup` too (`beszel_agent_extra_filesystems`, comma-separated).
