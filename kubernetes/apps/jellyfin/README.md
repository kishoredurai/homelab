# jellyfin

`https://jellyfin.home.kshlab.xyz`. Mounts only `/mnt/backup/movies` (read-only) at `/media`, so Immich's `photos/` and `files/` are never scanned. The Movies library path is `/media`.

Add media from your Mac (SSH password login):

```bash
rsync -avP "Inception (2010)" <SSH_USER>@<SSH_HOST>:/mnt/backup/movies/
```

Layout: `<Title> (<Year>)/<Title> (<Year>).mkv` inside `movies/`.

Pending: Intel Quick Sync (`/dev/dri`).
