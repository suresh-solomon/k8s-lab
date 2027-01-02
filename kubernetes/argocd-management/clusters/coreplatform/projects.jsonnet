local cluster = import '../../../coreplatform/cluster.libsonnet';
local projectLibrary = import '../../../libs/argocd-management/argocd-project.libsonnet';

local clusterSettings = {
  sourceRepos: projectLibrary.StandardSourceRepos,
  destinations: [
    {
      server: 'https://kubernetes.default.svc',
      namespace: '*',
    },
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
