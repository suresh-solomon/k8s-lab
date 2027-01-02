local projects = import '../../libs/argocd-management/argocd-project.libsonnet';
local cluster = import '../cluster.libsonnet';
local clusterSettings = {
  sourceRepos: projects.StandardSourceRepos,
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
  projects.CreateProject(project, cluster.name, clusterSettings)
  for project in projects.Projects
]


// jsonnet argocd-projects.jsonnet \
//   | jq '{apiVersion: "v1", kind: "List", items: .}' \
//   | kubectl apply -n argocd -f -