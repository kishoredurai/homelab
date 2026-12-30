# immich-postgres

Postgres for Immich: `ghcr.io/immich-app/postgres:19-vectorchord1.5.0` (the image from Immich's docker-compose) via the bjw-s `app-template` chart, in the `immich` namespace. Service `immich-postgres:5432`, user and database `immich`, password from Secret `immich-db`, synced by External Secrets (`manifests/external-secret.yaml`) from the Bitwarden secret named `immich-db-password`.

Data: 10 GiB volume on the SSD at `/var/lib/postgresql` (the image's `PGDATA` is `/var/lib/postgresql/19/docker`), kept if the app is deleted.
