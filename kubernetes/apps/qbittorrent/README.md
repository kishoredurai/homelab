# qbittorrent

Torrent client (linuxserver image via the bjw-s `app-template` chart). Web UI: `https://qbittorrent.home.kshlab.xyz`.

Mounts `/mnt/media` at `/media`, the same folder Jellyfin reads. In qBittorrent → Options → Downloads:

- Default Save Path: `/media/movies`
- Keep incomplete torrents in: `/media/downloads/incomplete`

First login: user `admin`, temporary password from the logs (`kubectl -n qbittorrent logs deploy/qbittorrent | grep -i password`); set a permanent one under Options → Web UI.

`PUID`/`PGID` in `values.yaml` must match the owner of `/mnt/media` (the SSH user, `id -u` / `id -g`). No VPN and no inbound peer port: downloads work, with fewer peers.
