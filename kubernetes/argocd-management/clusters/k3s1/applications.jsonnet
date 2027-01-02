local coreplatform = import '../../../coreplatform/params.libsonnet';
local cluster = (import '../../../k3s2/cluster.libsonnet') + {
  repoURL: coreplatform.repoURL,
  project: coreplatform.project,
};
local clusterManagement = import '../../../libs/argocd-management/cluster-argocd-application.libsonnet';

[
  clusterManagement.JsonnetHelmApplicationWithCrds(cluster, 'cert-manager', 'cert-manager'),
  clusterManagement.JsonnetHelmApplicationWithCrds(cluster, 'vault', 'vault'),
]

