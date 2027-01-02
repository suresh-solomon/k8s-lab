local projects = import '../../libs/argocd-management/argocd-project.libsonnet';
local projectClusters = [
  import '../cluster.libsonnet',
  import '../../k3s1/cluster.libsonnet',
];

std.flattenArrays([
  projects.LocalUserBindings(cluster.name)
  for cluster in projectClusters
])
