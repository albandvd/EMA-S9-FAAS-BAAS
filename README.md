# EMA-S9-FAAS-BAAS

Local OpenFaaS setup running on a [k3d](https://k3d.io/) Kubernetes cluster (Docker-based),
deployed with plain `kubectl apply` manifests and managed with [`faas-cli`](https://docs.openfaas.com/cli/install/).

## Layout

- `k3d/cluster-config.yaml` — k3d cluster definition (1 server, 1 agent, gateway NodePort mapped to `localhost:8080`).
- `k8s/openfaas/namespaces.yaml` — `openfaas` / `openfaas-fn` namespaces.
- `k8s/openfaas/openfaas.yaml` — OpenFaaS Community Edition, rendered once from the official
  [`openfaas/faas-netes`](https://github.com/openfaas/faas-netes) Helm chart (`chart/openfaas`, CE values) into
  static YAML, so day-to-day deploys only need `kubectl` — no Helm/arkade required at deploy time.
- `scripts/` — setup/teardown helpers (see below).
- `functions/` — your `faas-cli` function definitions (`faas-cli new`, `faas-cli build/deploy`).

## Prerequisites

- Docker Desktop (or another Docker engine) running.
- `k3d`, `kubectl`, `faas-cli` installed (e.g. `brew install k3d kubectl faas-cli`).

## Setup

```bash
./scripts/create-cluster.sh    # creates the k3d cluster
./scripts/deploy-openfaas.sh   # applies the OpenFaaS manifests + generates a fresh basic-auth secret
./scripts/login-faas-cli.sh    # logs faas-cli in via http://127.0.0.1:8080
```

The gateway is reachable directly at `http://127.0.0.1:8080` through the NodePort mapping in
`k3d/cluster-config.yaml` — no port-forward needed. If that mapping ever doesn't work for your
Docker setup, `scripts/port-forward.sh` is a `kubectl port-forward` fallback.

The admin password is generated fresh on each `deploy-openfaas.sh` run and saved to `.openfaas-password`
(gitignored — never committed).

## Using faas-cli

```bash
export OPENFAAS_URL=http://127.0.0.1:8080
faas-cli store list                  # browse the function store
faas-cli store deploy figlet         # deploy a sample function
faas-cli list                        # list deployed functions
faas-cli invoke figlet               # invoke one
faas-cli new my-fn --lang python3    # scaffold a new function in functions/
```

## Teardown

```bash
./scripts/teardown.sh   # deletes the k3d cluster and the local password file
```

## Updating the OpenFaaS manifest

`k8s/openfaas/openfaas.yaml` is a one-time render, not a live Helm release. To pick up a newer
OpenFaaS version, re-render it from an updated chart checkout:

```bash
helm template openfaas chart/openfaas --namespace openfaas --set generateBasicAuth=false \
  > k8s/openfaas/openfaas.yaml
```
