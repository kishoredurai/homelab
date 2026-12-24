#!/usr/bin/env bash
# data "external" program: reads {host,user,password} as JSON on stdin,
# prints {"kubeconfig": "..."} with the API server address set to host.
set -euo pipefail

eval "$(jq -r '@sh "SSH_HOST=\(.host) SSH_USER=\(.user) SSH_PASS=\(.password)"')"
export SSH_PASS

# ssh reads the password from SSH_ASKPASS, so it never appears in argv
askpass=$(mktemp)
trap 'rm -f "$askpass"' EXIT
printf '#!/bin/sh\nprintf "%%s\\n" "$SSH_PASS"\n' > "$askpass"
chmod 700 "$askpass"

kubeconfig=$(SSH_ASKPASS="$askpass" SSH_ASKPASS_REQUIRE=force \
  ssh -o StrictHostKeyChecking=accept-new -o PubkeyAuthentication=no \
    -o PreferredAuthentications=password,keyboard-interactive -o NumberOfPasswordPrompts=1 \
    "$SSH_USER@$SSH_HOST" sudo cat /etc/rancher/k3s/k3s.yaml </dev/null)

jq -n --arg kc "${kubeconfig//127.0.0.1/$SSH_HOST}" '{kubeconfig: $kc}'
