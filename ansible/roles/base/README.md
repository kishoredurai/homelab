# base

- `apt dist-upgrade`, autoremove
- automatic security updates (unattended-upgrades)
- reports pending reboot (`base_reboot_if_required: true` reboots)
- frees port 53 (systemd-resolved stub off)
- higher inotify limits
- USB quirks on the kernel command line (`base_usb_storage_quirks`, `base_usbcore_quirks`); default disables UAS and link power management for the Realtek RTL9210 NVMe enclosure (reboot to apply)
- mounts the data disk at `/mnt/backup` when `base_media_disk_uuid` is set (`nofail`), otherwise creates it as a folder; creates `photos/`, `movies/`, `files/` owned by the SSH user
- mounts `base_extra_disks` if any
