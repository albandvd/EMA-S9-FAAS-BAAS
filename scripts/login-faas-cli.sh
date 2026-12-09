#!/usr/bin/env bash
# Logs faas-cli into the gateway, reachable directly at localhost:8080
# via the NodePort mapping configured in k3d/cluster-config.yaml.
set -euo pipefail
cd "$(dirname "$0")/.."

export OPENFAAS_URL="http://127.0.0.1:8080"
cat .openfaas-password | faas-cli login --username admin --password-stdin --gateway "$OPENFAAS_URL"

echo "Logged in. OPENFAAS_URL=$OPENFAAS_URL"
echo "Try: faas-cli list --gateway $OPENFAAS_URL"
