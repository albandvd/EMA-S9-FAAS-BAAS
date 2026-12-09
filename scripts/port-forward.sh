#!/usr/bin/env bash
# Optional fallback: exposes the OpenFaaS gateway on http://127.0.0.1:8080
# via kubectl, in case the NodePort mapping in k3d/cluster-config.yaml isn't
# usable. Run this in its own terminal and leave it running.
set -euo pipefail
cd "$(dirname "$0")/.."

kubectl -n openfaas port-forward svc/gateway 8080:8080
