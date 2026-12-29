# qbittorrent

Torrent client (linuxserver image via the bjw-s `app-template` chart). Web UI: `https://qbittorrent.home.kshlab.xyz`.

Mounts only `/mnt/backup/movies` at `/media/movies` (the folder Jellyfin reads). In qBittorrent → Options → Downloads:

- Default Save Path: `/media/movies`
- Keep incomplete torrents in: `/media/movies/.incomplete`

First login: user `admin`, temporary password from the logs (`kubectl -n qbittorrent logs deploy/qbittorrent | grep -i password`); set a permanent one under Options → Web UI. Behind Traefik, enable Options → Web UI → reverse proxy support with trusted proxies `10.42.0.0/16`.

`PUID`/`PGID` in `values.yaml` must match the owner of `/mnt/backup` (the SSH user, uid/gid 1000). No VPN and no inbound peer port.
