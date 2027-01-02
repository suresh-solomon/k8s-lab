local projects = import '../libs/argocd-management/argocd-project.libsonnet';
local managedClusters = import 'clusters/index.jsonnet';

std.flattenArrays([
  projects.LocalUserBindings(managedCluster.cluster.name)
  for managedCluster in managedClusters
])
