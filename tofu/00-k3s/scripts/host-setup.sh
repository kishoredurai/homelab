#!/usr/bin/env bash
# Host prep for k3s. Safe to re-run.
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y curl ca-certificates open-iscsi nfs-common jq

# Free port 53 for AdGuard Home later
mkdir -p /etc/systemd/resolved.conf.d
cat > /etc/systemd/resolved.conf.d/no-stub.conf <<'CONF'
[Resolve]
DNSStubListener=no
CONF
ln -sf /run/systemd/resolve/resolv.conf /etc/resolv.conf
systemctl restart systemd-resolved

# Higher inotify limits (Jellyfin library scans, Home Assistant)
cat > /etc/sysctl.d/90-homelab.conf <<'CONF'
fs.inotify.max_user_watches=524288
fs.inotify.max_user_instances=512
CONF
sysctl --system >/dev/null

# Media disk (enable once the 1 TB HDD is installed)
# MEDIA_UUID="xxxx-xxxx"
# mkdir -p /mnt/media
# grep -q "$MEDIA_UUID" /etc/fstab || echo "UUID=$MEDIA_UUID /mnt/media ext4 defaults,nofail 0 2" >> /etc/fstab
# mount -a
