local k3s1 = import '../../k3s1/cluster.libsonnet';
local projects = import '../../libs/argocd-management/argocd-project.libsonnet';
local cluster = import '../cluster.libsonnet';
local projectClusters = [
  {
    name: cluster.name,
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
  },
  {
    name: k3s1.name,
    destinations: [
      {
        server: k3s1.server,
        namespace: '*',
      },
    ],
  },
];

[
  projects.CreateProject(project, projectCluster.name, {
    sourceRepos: projects.StandardSourceRepos,
    destinations: projectCluster.destinations,
  })
  for projectCluster in projectClusters
  for project in projects.Projects
]


// jsonnet argocd-projects.jsonnet \
//   | jq '{apiVersion: "v1", kind: "List", items: .}' \
//   | kubectl apply -n argocd -f -
