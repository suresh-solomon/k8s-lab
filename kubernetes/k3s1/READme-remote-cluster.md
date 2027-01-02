# Deploying to the remote `k3s1` cluster

The k3s1 API endpoint in `cluster.libsonnet` is
`https://192.168.100.201:6443`. Confirm that this URL is reachable from the
coreplatform Argo CD application controller. Do not commit kubeconfig files or
cluster credentials.

## Register k3s1 with coreplatform Argo CD

Prerequisites:

- Argo CD is running and reachable from the machine where you run the CLI.
- `kubectl` has a kubeconfig context for k3s1.
- That context has permissions to register the cluster's Argo CD service account.

By default, `argocd cluster add` creates an `argocd-manager` service account with
broad permissions and stores its credentials in Argo CD. Review these permissions
and use a least-privilege service account if appropriate.

Check the context and connectivity:

```sh
kubectl config get-contexts
kubectl --context <K3S1_CONTEXT> get nodes
```

Log in to the Argo CD instance on coreplatform, then register k3s1:

```sh
argocd login argocd.k8s.lab --grpc-web
argocd cluster add <K3S1_CONTEXT> --name k3s1
argocd cluster list
```

Replace `argocd.k8s.lab` with the reachable Argo CD address and
`<K3S1_CONTEXT>` with the context name from `kubectl config get-contexts`.
Use the exact server URL reported by `argocd cluster list`; it should match
`https://192.168.100.201:6443`.

## Deploy cert-manager

The generated AppProjects in
`kubernetes/argocd-management/clusters/k3s1/projects.jsonnet` allow
`https://192.168.100.201:6443` as a destination. The generated `k3s1-cert-manager`
Application uses the `k3s1-platform` project, the source path
`kubernetes/k3s1/cert-manager`, and the `cert-manager` namespace on k3s1. Its
definition is in `kubernetes/argocd-management/clusters/k3s1/applications.jsonnet`.
The root Application automatically applies this Application resource. The child
Application's own sync policy controls when cert-manager workloads sync.

The root Application at `kubernetes/argocd-management/bootstrap.yaml` syncs the
AppProjects before child Applications. After registering k3s1, push the configuration
to `main`; no separate Application manifest needs to be applied. Confirm the root
Application is healthy and `k3s1-cert-manager` appears in Argo CD.

The `kubernetes/k3s1/cert-manager` directory contains the chart definition and
overrides. Argo CD must have the `jsonnet-helm-with-crds` config-management plugin
installed; its configuration is in `argocd-helm/coreplatform/values-customizations.yaml`.
