#!/usr/bin/env bash
# Creates the local k3d cluster used to run OpenFaaS.
set -euo pipefail
cd "$(dirname "$0")/.."

if k3d cluster list openfaas >/dev/null 2>&1; then
  echo "k3d cluster 'openfaas' already exists."
else
  k3d cluster create --config k3d/cluster-config.yaml
fi

kubectl cluster-info
