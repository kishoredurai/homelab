# jellyfin

`https://jellyfin.home.kshlab.xyz`. Reads the data disk (`/mnt/backup`, ext4) read-only at `/media`; the movie library is `/media/movies`.

Add media from your Mac (SSH password login):

```bash
rsync -avP "Inception (2010)" <SSH_USER>@<SSH_HOST>:/mnt/backup/movies/
```

Layout: `movies/<Title> (<Year>)/<Title> (<Year>).mkv`.

Pending: Intel Quick Sync (`/dev/dri`).
