# Deploying to the remote `k3s1` cluster

The `k3s1` cluster API endpoint recorded in `cluster.libsonnet` is
`https://192.168.100.201:6443`. Confirm that this is the endpoint in your
kubeconfig and that it is reachable from both your workstation and the Argo CD
application controller. Do not commit kubeconfig files or cluster credentials.

## Register the cluster with Argo CD

Prerequisites:

- Argo CD is running and reachable from the machine where you run the CLI.
- `kubectl` has a kubeconfig context for `k3s1`.
- The context has administrative permissions on `k3s1`.

By default, `argocd cluster add` creates an `argocd-manager` service account
with broad permissions and stores its credentials in Argo CD. Use an
appropriately privileged context, and review the access this grants.

Check the context and its connectivity:

```sh
kubectl config get-contexts
kubectl --context <K3S1_CONTEXT> get nodes
```

Log in to Argo CD, then register that context:

```sh
argocd login argocd.k8s.lab --grpc-web
argocd cluster add <K3S1_CONTEXT> --name k3s1
argocd cluster list
```

Replace `argocd.k8s.lab` with the Argo CD server address reachable from your
machine and `<K3S1_CONTEXT>` with the context name shown by
`kubectl config get-contexts`. The `--grpc-web` option is appropriate for
this repository's HTTP ingress configuration. Log in using an Argo CD account
allowed to manage clusters. Check `argocd cluster list`; use the registered
cluster's exact server URL as the Application destination. It should match
the endpoint above if the kubeconfig uses that address.

## Allow and target the remote cluster

Registering a cluster does not deploy applications to it. Argo CD must be able
to reach its API, the AppProject must permit the destination, and each
Application must target the registered cluster.

The existing `cluster-app-of-apps` AppProject in
`kubernetes/coreplatform/app-of-apps/project.yaml` currently permits only the
in-cluster destination. Add the registered `k3s1` server to
`spec.destinations`, for example:

```yaml
destinations:
  - namespace: '*'
    server: https://kubernetes.default.svc
  - namespace: '*'
    server: https://192.168.100.201:6443
```

Use the server URL reported by `argocd cluster list` if it differs. From the
repository root, apply the updated AppProject to the Argo CD cluster:

```sh
kubectl apply -f kubernetes/coreplatform/app-of-apps/project.yaml
```

For example, to deploy the `k3s1/cert-manager` chart source, create an Argo CD
Application in the Argo CD cluster with this spec (replace the destination
server with the registered URL if needed):

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: k3s1-cert-manager
  namespace: argocd
spec:
  project: cluster-app-of-apps
  source:
    repoURL: https://github.com/suresh-solomon/k8s-lab.git
    targetRevision: main
    path: kubernetes/k3s1/cert-manager
    plugin:
      name: jsonnet-helm-with-crds-v1.0
  destination:
    server: https://192.168.100.201:6443
    namespace: cert-manager
  syncPolicy:
    syncOptions:
      - CreateNamespace=true
```

Save the Application manifest and apply it to the Argo CD cluster, for example
with `kubectl apply -f <APPLICATION_MANIFEST>`. The `k3s1/cert-manager`
directory contains the Jsonnet chart definition and overrides; Argo CD must
have the `jsonnet-helm-with-crds` config-management plugin installed. Its
configuration is in `argocd-helm/coreplatform/values-customizations.yaml`.

The existing `kubernetes/coreplatform/app-of-apps/applicationset.yaml` is not
currently configured for this use: its destination is hard-coded to
`https://kubernetes.default.svc`, and its generated Applications use the
`coreplatform` source paths. Changing that destination would send all of its
generated Applications to the new cluster. To manage `k3s1` with an
ApplicationSet, parameterize its destination and configure entries to use the
appropriate `kubernetes/k3s1/...` source paths.
