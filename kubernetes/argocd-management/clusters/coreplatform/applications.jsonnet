local cluster = import '../../../coreplatform/params.libsonnet';
local clusterManagement = import '../../../libs/argocd-management/cluster-argocd-application.libsonnet';

[
  clusterManagement.JsonnetHelmApplicationWithCrds(cluster, 'cert-manager', 'cert-manager'),
  clusterManagement.JsonnetHelmApplicationWithCrds(cluster, 'vault', 'vault'),
]
