# inventory

`hosts.yaml` (committed) reads the server's address, user and password from `.env`:

```bash
SSH_HOST=192.168.1.50   # DHCP reservation on the router
SSH_USER=<user>
SSH_PASSWORD=<password>
```

The Makefile exports `.env`; when running `ansible-playbook` directly, export these first.

`group_vars/homelab.yml` (gitignored, all optional):

```yaml
base_reboot_if_required: false
base_media_disk_uuid: ""          # 1 TB HDD, from `lsblk -f`
firewall_extra_rules: []          # e.g. { port: "53", proto: udp, from: 192.168.1.0/24, comment: DNS }
```
