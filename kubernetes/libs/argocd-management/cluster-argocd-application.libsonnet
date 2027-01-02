// Constructor of ArgoCD manifest.
local argocd = import 'argocd.libsonnet';
local globals = import 'globals.libsonnet';
local kube = import 'kube.libsonnet';

// Constructors for cluster-level Argo CD Application and AppProject resources.
// The helpers below centralize source paths and project selection; each
// constructor returns an object that can be rendered as an Argo CD resource.

// Path to an individual app directory within the cluster configuration.
local getApplicationPath(cluster, name) = 'kubernetes/' + cluster.name + '/' + name;

// Prefer a location-based cluster path, falling back to clusters/<name> when
// the cluster definition has no region metadata.
local getBaseClusterAppPath(cluster) =
  if std.objectHas(cluster, 'environment') then
    'clusters/' + cluster.region + '/' + cluster.countryFactory + '/' + cluster.environment + '/' + cluster.name
  else if std.objectHas(cluster, 'region') then
    'clusters/' + cluster.region + '/' + cluster.countryFactory + '/' + cluster.name
  else
    'clusters/' + cluster.name;



local isPlatformApplications(name, namespace) =
  // Platform namespaces use the platform Argo CD project.
  local platformNamespaces = [
    'cert-manager',
    'vault',
  ];
  std.member(platformNamespaces, namespace);

{
  // Human-readable reference for the constructors exported below.
  ConstructorCatalog: [
    {
      name: 'ClusterApp',
      kind: 'Application',
      arguments: ['cluster'],
      description: 'Creates the root Application for a cluster app-of-apps configuration.',
    },
    {
      name: 'ClusterAppWithAutoSync',
      kind: 'Application',
      arguments: ['cluster'],
      description: 'Creates the root cluster Application with automated sync enabled.',
    },
    {
      name: 'BaseClusterApp',
      kind: 'Application',
      arguments: ['cluster'],
      description: 'Creates a cluster configuration Application using the infrastructure repository.',
    },
    {
      name: 'ClusterAppProject',
      kind: 'AppProject',
      arguments: ['cluster'],
      description: 'Creates an AppProject for the cluster configuration repository and destinations.',
    },
    {
      name: 'App',
      kind: 'Application',
      arguments: ['cluster', 'name', 'namespace'],
      description: 'Creates a regular app Application, selecting the platform project for platform namespaces.',
    },
    {
      name: 'AppWithAutoSync',
      kind: 'Application',
      arguments: ['cluster', 'name', 'namespace'],
      description: 'Creates a regular app Application with automated sync, pruning, and self-healing.',
    },
    {
      name: 'JsonnetHelmApplication',
      kind: 'Application',
      arguments: ['cluster', 'name', 'namespace'],
      description: 'Creates an app using the jsonnet-helm Config Management Plugin.',
    },
    {
      name: 'JsonnetHelmApplicationWithCrds',
      kind: 'Application',
      arguments: ['cluster', 'name', 'namespace'],
      description: 'Creates an app using the jsonnet-helm-with-crds plugin.',
    },
    {
      name: 'JsonnetHelmApplicationWithCrdsAutosync',
      kind: 'Application',
      arguments: ['cluster', 'name', 'namespace'],
      description: 'Creates an app using the CRD-aware Jsonnet Helm plugin with automated sync.',
    },
    {
      name: 'JsonnetHelmApplicationCustomProj',
      kind: 'Application',
      arguments: ['cluster', 'name', 'namespace', 'project'],
      description: 'Creates a Jsonnet Helm app using the supplied Argo CD project.',
    },
  ],

  // Root Application for a cluster's argocd-management configuration.
  //Designed for use in the cluster app
  //ArgoCD Application meant to hold other applications for each individual app. One per destination cluster.

  ClusterApp(cluster):: argocd.Application(cluster.name) {
    metadata+: {
      namespace: 'argocd',
    },
    spec+: {
      destination+: {
        server: cluster.server, //'https://kubernetes.default.svc',
        namespace: 'argocd',
      },
      project: 'default',  //cluster.name,
      source: {
        path: 'kubernetes/' + cluster.name + '/argocd-management/configs/' ,
        repoURL: globals.gitrepossshkey.kubeApplicationsState,
        targetRevision: 'HEAD',
      },
      // syncPolicy: {
      //   automated: {},
      // },
    },
  },

  // ClusterApp with automatic synchronization enabled.
  ClusterAppWithAutoSync(cluster):: $.ClusterApp(cluster) {
    spec+: {
      syncPolicy: {
        automated: {},
      },
    },
  },

  // Application that points to the cluster definition in the infrastructure
  // repository. Its path adapts to the location fields present on the cluster.
  BaseClusterApp(cluster):: argocd.Application(cluster.name + '-cluster-app') {
    metadata+: {
      namespace: 'argocd',
    },
    spec+: {
      destination+: {
        name: 'in-cluster',
        namespace: 'argocd',
      },
      project: 'default',  //cluster.name,
      source: {
        path: 'kubernetes' +'/' + cluster.name + '/argocd-management/configs/', //getBaseClusterAppPath(cluster),
        repoURL: 'git@ssh.dev.azure.com:v3/skf-digital-manufacturing/SKF-DP-WCM%20Infrastructure/k8s-cluster-configuration',
        targetRevision: 'HEAD',
      },
      syncPolicy: {
        automated: {},
      },
    },
  },

  // Project allowing the cluster configuration repository to deploy into
  // Argo CD's namespace and the configured namespaces on the target cluster.
  ClusterAppProject(cluster):: argocd.AppProject(cluster.name, cluster.server) {
    metadata+: {
      namespace: 'argocd',
    },
    spec+: {
      sourceRepos: [
        globals.gitrepossshkey.kubeApplicationsState,
      ],
      destinations: std.flattenArrays(
        [
          [
            {
              server: cluster.server, //'https://kubernetes.default.svc',
              namespace: 'argocd',
            },
          ],
          [
            {
              server: cluster.server,
              namespace: ns,
            }
            for ns in globals.clusterAppNamespaces
          ],
        ],
      ),
    },
  },

  // Application for a regular YAML/Jsonnet app directory. Platform namespaces
  // use the platform project; other apps use the default project.
  App(cluster, name, namespace):: argocd.Application(cluster.name + '-' + name) {
    spec+: {
      destination+: {
        name: cluster.nickname,
        server: cluster.server,
        namespace: namespace,
      },
      project: if isPlatformApplications(name, namespace) then 'platform' else 'default',
      source: {
        path: getApplicationPath(cluster, name),
        repoURL: globals.gitrepossshkey.kubeApplicationsState,
        targetRevision: 'HEAD',
      },
      syncPolicy: {
        syncOptions: [
          'CreateNamespace=true',
        ],
      },
    },
  },

  // App with automatic sync, pruning, and self-healing enabled.
  AppWithAutoSync(cluster, name, namespace):: argocd.Application(cluster.name + '-' + name) {
    spec+: {
      destination+: {
        name: cluster.nickname,
        //server: cluster.server,
        namespace: namespace,
      },
      project: if isPlatformApplications(name, namespace) then 'platform' else 'default',
      source: {
        path: getApplicationPath(cluster, name),
        repoURL: globals.gitrepossshkey.kubeApplicationsState,
        targetRevision: 'HEAD',
      },
      syncPolicy: {
        automated: {
          prune: true,
          selfHeal: true,
        },
        syncOptions: [
          'CreateNamespace=true',
        ],
      },
    },
  },
  // App rendered with the jsonnet-helm Config Management Plugin.
  JsonnetHelmApplication(cluster, name, namespace):: $.App(cluster, name, namespace) {
    spec+: {
      project: if isPlatformApplications(name, namespace) then 'platform' else 'default',
      source+: {
        plugin: {
          env: [
            {
              name: 'PLUGIN',
              value: 'jsonnet-helm',
            },
          ],
        },
      },
    },
  },

  // App rendered with the jsonnet-helm-with-crds plugin.
  JsonnetHelmApplicationWithCrds(cluster, name, namespace):: $.App(cluster, name, namespace) {
    spec+: {
      project: if isPlatformApplications(name, namespace) then 'platform' else 'default',
      source+: {
        plugin: {
          env: [
            {
              name: 'PLUGIN',
              value: 'jsonnet-helm-with-crds',
            },
          ],
        },
      },
    },
  },

  // CRD-aware Jsonnet Helm app with automatic synchronization enabled.
  JsonnetHelmApplicationWithCrdsAutosync(cluster, name, namespace):: $.App(cluster, name, namespace) {
    spec+: {
      source+: {
        plugin: {
          env: [
            {
              name: 'PLUGIN',
              value: 'jsonnet-helm-with-crds',
            },
          ],
        },
      },
      syncPolicy: {
        automated: {},
        syncOptions: [
          'CreateNamespace=true',
        ],
      },
    },
  },

  // Jsonnet Helm app assigned to an explicitly supplied Argo CD project.
  JsonnetHelmApplicationCustomProj(cluster, name, namespace, project):: $.App(cluster, name, namespace) {
    spec+: {
      project: project,
      source+: {
        plugin: {
          env: [
            {
              name: 'PLUGIN',
              value: 'jsonnet-helm',
            },
          ],
        },
      },
    },
  },
}
