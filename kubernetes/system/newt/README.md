# newt

[Pangolin](https://pangolin.net) site connector. Opens an outbound tunnel from the cluster to Pangolin Cloud (`https://app.pangolin.net`), so Pangolin clients on your phone/laptop reach the homelab from anywhere. No inbound ports.

Config: saved to `/var/lib/newt/config.json` on the `newt-config` volume (`manifests/config-volume.yaml`).

Credentials: Secret `newt-credentials` (`PANGOLIN_ENDPOINT`, `NEWT_ID`, `NEWT_SECRET`), built by `manifests/external-secret.yaml` from the Bitwarden secrets `pangolin-newt-id` and `pangolin-newt-secret`.

In Pangolin Cloud:

1. Sites → Add site → type Newt → copy the ID and secret into Bitwarden (names above)
2. Resources → add a private resource on this site: host `192.168.1.34` (or CIDR `192.168.1.34/32`), ports `443`, `80` (and `22`, `6443` if wanted)
3. Give your user/role access, install the Pangolin client, connect

`*.home.kshlab.xyz` already resolves to `192.168.1.34`, so the same URLs work remotely.
