#!/usr/bin/env bash
# Deletes the local k3d cluster and everything running in it.
set -euo pipefail
cd "$(dirname "$0")/.."

k3d cluster delete openfaas
rm -f .openfaas-password
