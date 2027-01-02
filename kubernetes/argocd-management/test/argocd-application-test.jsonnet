local p = import '../../coreplatform/params.libsonnet';
local clusterManagement = import '../../libs/argocd-management/cluster-argocd-application.libsonnet';

[clusterManagement.ClusterApp(p)]
