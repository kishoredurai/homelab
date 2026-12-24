# inventory

Values for Ansible. Both files are gitignored.

`hosts.yml`:

```yaml
all:
  children:
    homelab:
      hosts:
        homelab-server:
          ansible_host: 192.168.1.50   # DHCP reservation on the router
          ansible_user: <user>
          ansible_ssh_private_key_file: ~/.ssh/homelab_ed25519
```

`group_vars/homelab.yml` (all optional):

```yaml
access_disable_password_auth: false
base_reboot_if_required: false
base_media_disk_uuid: ""          # 1 TB HDD, from `lsblk -f`
firewall_extra_rules: []          # e.g. { port: "53", proto: udp, from: 192.168.1.0/24, comment: DNS }
```
