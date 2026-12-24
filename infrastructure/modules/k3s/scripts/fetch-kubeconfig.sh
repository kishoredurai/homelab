#!/usr/bin/env bash
# data "external" program: reads {host,user,key} as JSON on stdin,
# prints {"kubeconfig": "..."} with the API server address set to host.
set -euo pipefail

eval "$(jq -r '@sh "HOST=\(.host) USER=\(.user) KEY=\(.key)"')"

kubeconfig=$(ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new -i "$KEY" "$USER@$HOST" \
  sudo cat /etc/rancher/k3s/k3s.yaml)

jq -n --arg kc "${kubeconfig//127.0.0.1/$HOST}" '{kubeconfig: $kc}'
