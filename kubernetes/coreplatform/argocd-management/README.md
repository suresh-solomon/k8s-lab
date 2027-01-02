# Coreplatform Argo CD GitOps

`bootstrap.yaml` is the root Argo CD Application for the project and child-Application
resources generated from this directory. It tracks the `main` branch and automatically
syncs repository changes.

## Bootstrap once

Ensure the Argo CD CLI context or current `kubectl` context targets the coreplatform
cluster, then create the root Application:

```sh
kubectl apply -f kubernetes/coreplatform/argocd-management/bootstrap.yaml

```

After bootstrap, Argo CD polls the repository and syncs changes automatically. A
repository webhook can be configured for faster refreshes.

The root Application uses the built-in `default` project so it does not depend on
AppProjects that it creates. Its source path is `gitops/`, where `main.jsonnet`
combines `argocd-projects.jsonnet` and `argocd-application.jsonnet`. Project resources
use sync wave `-1`, before child Applications at wave `0`.

The directory deliberately excludes `argocd-user-bindings.jsonnet`: it emits global
RBAC policy strings, not Kubernetes resources. Merge those bindings into the Argo CD
`argocd-rbac-cm` `policy.csv` through the configuration that manages the Argo CD
installation. Local Argo CD accounts must also be configured there.

This root Application automatically reconciles the AppProject and child Application
resources. Whether each child Application automatically syncs its workload is controlled
by that Application's own `spec.syncPolicy`.
