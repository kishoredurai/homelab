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

Reads S.M.A.R.T. for all disks and runs ICMP network monitors via a systemd drop-in (`CAP_SYS_RAWIO`/`CAP_SYS_ADMIN`/`CAP_NET_RAW`, group `disk`) and a udev rule making NVMe controllers group `disk`, including the USB NVMe (`smartctl -d sntrealtek`, auto-detected). Reports disk usage for the data disk `/mnt/backup` too (`beszel_agent_extra_filesystems`, comma-separated).
