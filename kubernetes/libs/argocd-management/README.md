# Argo CD project CSV files

`projects.csv` and `policy.csv` are inputs to [`argocd-project.libsonnet`](./argocd-project.libsonnet).
They define the standard projects and the project-role policies and assignments used when
rendering cluster-specific `AppProject` resources.

## `projects.csv`

The header is `name,description`. Add one row per standard project:

```csv
name,description
platform,Argo CD platform project
applications,Argo CD applications project
```

The cluster-level Jsonnet file prefixes each `name` with the cluster name. For example,
the `platform` project on `coreplatform` renders as `coreplatform-platform`. Descriptions
also include the cluster name.

## Source repositories and destinations

The shared repository allowlist is `StandardSourceRepos` in
[`argocd-project.libsonnet`](./argocd-project.libsonnet). The cluster-level
[`argocd-projects.jsonnet`](../../coreplatform/argocd-management/argocd-projects.jsonnet)
uses that list by default through its `clusterSettings`. A cluster can override it by
changing `clusterSettings.sourceRepos` or extend it with additional URLs.

Destinations are configured in `clusterSettings.destinations` at the cluster level.
Set the server and namespace entries appropriate for that cluster; the example includes
the in-cluster Argo CD server and the cluster's configured server.

## Selecting an AppProject

Application constructors select the cluster-prefixed standard project from the
destination namespace:

- `cert-manager` and `vault` use `<cluster>-platform`.
- `argocd` uses `<cluster>-argocd-management`.
- Other namespaces use `<cluster>-<project>`, where `project` is the default project
  name in the cluster's `cluster.libsonnet` (currently `applications` for `coreplatform`).

The selected standard project must be present in `projects.csv`. Clusters without a
`project` field continue to use Argo CD's `default` project.

## `policy.csv`

The header is `type,role,subject,resource,action`. The supported row types are:

| Type | Meaning |
| --- | --- |
| `policy` | Adds an Argo CD permission to the named role. `subject` is `-`; set `resource` and `action`. |
| `group` | Adds an OIDC group to the named role. `resource` and `action` are `-`. |
| `user` | Adds a local-user binding to the named role. `resource` and `action` are `-`. |

Example:

```csv
type,role,subject,resource,action
policy,admin,-,applications,*
policy,admin,-,logs,get
policy,viewer,-,applications,get
policy,viewer,-,logs,get
group,admin,example-admins,-,-
group,viewer,example-viewers,-,-
user,admin,example-admin-user,-,-
user,viewer,example-viewer-user,-,-
```

Each project gets `admin` and `viewer` roles, with policies scoped to applications in
that project. Group rows populate each AppProject role's `groups`. User rows produce
global RBAC `g` bindings for every generated project; render them with
[`argocd-user-bindings.jsonnet`](../../coreplatform/argocd-management/argocd-user-bindings.jsonnet).
Those bindings must be merged into Argo CD's global `argocd-rbac-cm` `policy.csv`.
Local accounts must also be configured in Argo CD. The `example-*` identities are
placeholders; replace them with actual group claims and usernames.

Render the cluster's AppProjects with
[`argocd-projects.jsonnet`](../../coreplatform/argocd-management/argocd-projects.jsonnet).
For example, from the repository root:

```sh
jsonnet kubernetes/coreplatform/argocd-management/argocd-projects.jsonnet
jsonnet kubernetes/coreplatform/argocd-management/argocd-user-bindings.jsonnet
```

To apply the generated AppProjects, make sure your current `kubectl` context is the
intended cluster, then run this from the repository root:

```sh
jsonnet --yaml-stream kubernetes/coreplatform/argocd-management/argocd-projects.jsonnet \
  | kubectl apply -f -
```

This applies the AppProjects only. The generated local-user bindings still need to be
merged into the global `argocd-rbac-cm` `policy.csv` and applied through the Argo CD
configuration workflow.

The CSV reader splits fields on literal commas and does not handle quoted commas.
Keep field values comma-free. The cluster resource whitelist still uses a wildcard
default in the Jsonnet library.
