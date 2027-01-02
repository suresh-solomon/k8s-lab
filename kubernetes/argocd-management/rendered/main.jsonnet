local managedClusters = import '../clusters/index.jsonnet';

local projectResources = [
  project {
    metadata+: {
      annotations+: {
        'argocd.argoproj.io/sync-wave': '-1',
      },
    },
  }
  for managedCluster in managedClusters
  for project in managedCluster.projects
];

local applicationResources = [
  application {
    metadata+: {
      namespace: 'argocd',
      annotations+: {
        'argocd.argoproj.io/sync-wave': '0',
      },
    },
  }
  for managedCluster in managedClusters
  for application in managedCluster.applications
];

projectResources + applicationResources
