# Argo CD management

This directory contains the GitOps configuration managed by Argo CD on
coreplatform. Cluster-specific project and Application definitions are separated
under `clusters/`; the `rendered/` directory combines them for the root
Application.

```text
argocd-management/
  bootstrap.yaml
  clusters/
    index.jsonnet
    coreplatform/
      applications.jsonnet
      projects.jsonnet
    k3s1/
      applications.jsonnet
      projects.jsonnet
    k3s2/
      applications.jsonnet
      projects.jsonnet
  rendered/
    main.jsonnet
  user-bindings.jsonnet
```

## Bootstrap

After confirming the current `kubectl` context targets coreplatform, apply the
root Application once:

```sh
kubectl apply -f kubernetes/argocd-management/bootstrap.yaml
```

The root Application tracks the `main` branch and automatically syncs changes.
It uses the built-in `default` project to avoid depending on an AppProject that
it creates. `rendered/main.jsonnet` combines the cluster outputs; AppProjects
sync at wave `-1`, before Applications at wave `0`.

## Cluster separation

Each `clusters/<cluster>/projects.jsonnet` defines the AppProjects for that
destination cluster, and each `applications.jsonnet` defines applications
targeting it. AppProjects are resources in the **coreplatform Argo CD control
plane** even when their destinations point to k3s1.

To add a managed cluster, add its Jsonnet files under `clusters/<cluster>/` and
register its cluster definition, applications, and projects in
`clusters/index.jsonnet`. The rendered resources and global user bindings both
consume that registry. Use the cluster's exact registered Argo CD server URL
in both its AppProject destinations and Application destinations.

## Global user bindings

`user-bindings.jsonnet` renders global RBAC `g` policy strings for all configured
cluster projects. Add each managed cluster to its `managedClusters` list. It is
intentionally not part of the Kubernetes resource bundle.
Merge its output into the Argo CD control plane's `argocd-rbac-cm` `policy.csv`
through the configuration that manages the Argo CD installation. Local users
must also be configured in Argo CD. Example identities in
`kubernetes/libs/argocd-management/policy.csv` are placeholders.

Render the managed resources or user bindings from the repository root:

```sh
jsonnet kubernetes/argocd-management/rendered/main.jsonnet
jsonnet kubernetes/argocd-management/user-bindings.jsonnet
```
