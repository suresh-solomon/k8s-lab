local applications = import '../argocd-application.jsonnet';
local projects = import '../argocd-projects.jsonnet';

local projectResources = [
  project {
    metadata+: {
      annotations+: {
        'argocd.argoproj.io/sync-wave': '-1',
      },
    },
  }
  for project in projects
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
  for application in applications
];

projectResources + applicationResources



