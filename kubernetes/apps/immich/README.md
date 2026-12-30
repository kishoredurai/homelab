# immich

Photo backup from phones. `https://photos.home.kshlab.xyz`. Official chart (`ghcr.io/immich-app/immich-charts`, OCI) with server, machine learning and Valkey; database in [immich-postgres](../immich-postgres/).

- Library: `/mnt/backup/photos` on the data disk (ext4), via `manifests/library-volume.yaml` (PersistentVolume `Retain` + claim `immich-library`), mounted at `/data`
- ML model cache: 10 GiB volume on the SSD
- Database password: Secret `immich-db` (key `password`), synced by External Secrets from Bitwarden (`immich-postgres/manifests/external-secret.yaml`)

Phone app: server URL `https://photos.home.kshlab.xyz` (home Wi-Fi), then enable backup.
