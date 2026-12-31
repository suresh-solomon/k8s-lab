# Core platform deployment

## Prerequisites

- Argo CD and its ApplicationSet controller are installed in the target cluster.
- Argo CD has the `jsonnet-helm-with-crds` config-management plugin installed.
  Its definition and repo-server setup are in
  `argocd-helm/coreplatform/values-customizations.yaml`.
- Argo CD can read the repository configured in the ApplicationSet.

The ingress configured for Argo CD provides browser access to its UI; it is
not required for Argo CD to reconcile applications.

## Bootstrap the core platform

From the repository root, apply the AppProject and ApplicationSet:

```sh
kubectl apply -f kubernetes/coreplatform/app-of-apps/project.yaml
kubectl apply -f kubernetes/coreplatform/app-of-apps/applicationset.yaml
```

`applicationset.yaml` uses a Git files generator to read
`kubernetes/coreplatform/app-of-apps/configs/*.yaml`. Each matching YAML file
supplies values for the ApplicationSet template; it is not itself an Argo CD
Application manifest. The template creates one child Application per file.

The current config files define two child Applications: `cert-manager` and
`vault`. Both point at their respective source directories and select the
`jsonnet-helm-with-crds-v1.0` plugin. The cert-manager Application has
automated sync enabled; the vault Application does not.

## How Jsonnet is used

Each child source directory contains a `helm-chart.libsonnet` and local
overrides. The configured plugin evaluates the Jsonnet chart definition,
builds the Helm chart dependencies, and runs `helm template`; the selected
`with-crds` plugin also includes chart CRDs. The plugin implementation is
configured in `argocd-helm/coreplatform/values-customizations.yaml`.

Argo CD supports native Jsonnet sources, but these files define Helm chart
inputs rather than plain Kubernetes resources. This setup uses a custom
config-management plugin to turn those definitions into rendered Helm
manifests. The ApplicationSet Git files generator itself does not evaluate
Jsonnet: its inputs must be JSON or YAML. Jsonnet could be used to author
those inputs only if another step rendered them to JSON or YAML first.

## Destination cluster

The ApplicationSet template currently sets the destination server to
`https://kubernetes.default.svc`, which means the cluster where Argo CD is
running. `cluster.libsonnet` contains a separate cluster API address, but the
ApplicationSet does not use it as its destination.

To deploy these Applications to a remote cluster, first register that cluster
with Argo CD. Then change `spec.template.spec.destination.server` in
`applicationset.yaml` to the registered cluster's API server and allow that
server in the AppProject's `spec.destinations`. Argo CD must also have network
access and sufficient permissions on the remote cluster.
