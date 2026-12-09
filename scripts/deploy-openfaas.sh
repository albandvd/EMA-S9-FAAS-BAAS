#!/usr/bin/env bash
# Deploys OpenFaaS onto the current kubectl context using plain kubectl apply
# (no helm/arkade needed at deploy time) and provisions a fresh basic-auth
# secret for the gateway.
set -euo pipefail
cd "$(dirname "$0")/.."

kubectl apply -f k8s/openfaas/namespaces.yaml
kubectl apply -f k8s/openfaas/openfaas.yaml

PASSWORD="$(openssl rand -base64 32)"
kubectl -n openfaas create secret generic basic-auth \
  --from-literal=basic-auth-user=admin \
  --from-literal=basic-auth-password="$PASSWORD" \
  --dry-run=client -o yaml | kubectl apply -f -

echo "$PASSWORD" > .openfaas-password
chmod 600 .openfaas-password

echo "Waiting for the gateway deployment to become ready..."
kubectl -n openfaas rollout status deploy/gateway --timeout=180s

echo
echo "OpenFaaS is up. Admin password saved to .openfaas-password (gitignored, not committed)."
echo "Next: run scripts/port-forward.sh in one terminal, then scripts/login-faas-cli.sh in another."
