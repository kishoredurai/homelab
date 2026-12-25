# jellyfin

`https://jellyfin.home.kshlab.xyz`. Media is `/mnt/media` on the server (created by Ansible), mounted read-only at `/media` in Jellyfin.

Add media from your Mac (SSH password login):

```bash
rsync -avP "Inception (2010)" <SSH_USER>@<SSH_HOST>:/mnt/media/movies/
```

Layout: `movies/<Title> (<Year>)/<Title> (<Year>).mkv`, `shows/<Show>/Season 01/<Show> S01E01.mkv`. In Jellyfin, add libraries pointing to `/media/movies` and `/media/shows`.

Pending: Intel Quick Sync (`/dev/dri`).
