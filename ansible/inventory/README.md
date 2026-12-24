# inventory

Values for Ansible. Both files are gitignored. The SSH (and sudo) password comes from `SSH_PASSWORD` in `.env`.

`hosts.yml`:

```yaml
all:
  children:
    homelab:
      hosts:
        homelab-server:
          ansible_host: 192.168.1.50   # DHCP reservation on the router
          ansible_user: <user>
          ansible_password: "{{ lookup('ansible.builtin.env', 'SSH_PASSWORD') }}"
          ansible_become_password: "{{ lookup('ansible.builtin.env', 'SSH_PASSWORD') }}"
```

`group_vars/homelab.yml` (all optional):

```yaml
base_reboot_if_required: false
base_media_disk_uuid: ""          # 1 TB HDD, from `lsblk -f`
firewall_extra_rules: []          # e.g. { port: "53", proto: udp, from: 192.168.1.0/24, comment: DNS }
```
