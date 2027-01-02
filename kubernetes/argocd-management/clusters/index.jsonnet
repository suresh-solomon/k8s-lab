[
  {
    cluster: import '../../coreplatform/cluster.libsonnet',
    applications: import 'coreplatform/applications.jsonnet',
    projects: import 'coreplatform/projects.jsonnet',
  },
  {
    cluster: import '../../k3s1/cluster.libsonnet',
    applications: import 'k3s1/applications.jsonnet',
    projects: import 'k3s1/projects.jsonnet',
  },
  {
    cluster: import '../../k3s2/cluster.libsonnet',
    applications: import 'k3s2/applications.jsonnet',
    projects: import 'k3s2/projects.jsonnet',
  },
]
