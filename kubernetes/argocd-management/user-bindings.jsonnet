local projects = import '../libs/argocd-management/argocd-project.libsonnet';
local managedClusters = [
  import '../coreplatform/cluster.libsonnet',
  import '../k3s1/cluster.libsonnet',
  import '../k3s2/cluster.libsonnet',
];

std.flattenArrays([
  projects.LocalUserBindings(cluster.name)
  for cluster in managedClusters
])
