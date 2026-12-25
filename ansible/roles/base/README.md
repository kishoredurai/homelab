# base

- `apt dist-upgrade`, autoremove
- automatic security updates (unattended-upgrades)
- reports pending reboot (`base_reboot_if_required: true` reboots)
- frees port 53 (systemd-resolved stub off)
- higher inotify limits
- mounts the media disk when `base_media_disk_uuid` is set; creates `/mnt/media` (owned by the SSH user) either way
