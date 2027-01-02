local coreplatformApplications = import '../clusters/coreplatform/applications.jsonnet';
local coreplatformProjects = import '../clusters/coreplatform/projects.jsonnet';
local k3s1Applications = import '../clusters/k3s1/applications.jsonnet';
local k3s1Projects = import '../clusters/k3s1/projects.jsonnet';
local k3s2Applications = import '../clusters/k3s2/applications.jsonnet';
local k3s2Projects = import '../clusters/k3s2/projects.jsonnet';


local projectResources = [
  project {
    metadata+: {
      annotations+: {
        'argocd.argoproj.io/sync-wave': '-1',
      },
    },
  }
  for project in coreplatformProjects + k3s1Projects + k3s2Projects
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
  for application in coreplatformApplications + k3s1Applications + k3s2Applications
];

projectResources + applicationResources
