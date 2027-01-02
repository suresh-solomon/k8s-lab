local cluster = import '../../../k3s1/cluster.libsonnet';
local projectLibrary = import '../../../libs/argocd-management/argocd-project.libsonnet';

local clusterSettings = {
  sourceRepos: projectLibrary.StandardSourceRepos,
  destinations: [
    {
      server: cluster.server,
      namespace: '*',
    },
  ],
};

[
  projectLibrary.CreateProject(project, cluster.name, clusterSettings)
  for project in projectLibrary.Projects
]
