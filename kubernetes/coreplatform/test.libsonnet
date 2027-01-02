// Self contained test file to validate variables from exampleParams
// and how it can be used in the json generation.

local cluster = import 'cluster.libsonnet';

local exampleParams = {
  name: cluster.name,
  destinationServer: cluster.server,
  sourcePath: 'kubernetes/' + cluster.k8scluster + '/cert-manager',
  project: cluster.k8scluster  + '-' + 'platform',
};

local certManagerChart = import '../libs/cert-manager/v1.14.4/Chart.libsonnet';
local chartName = certManagerChart.HelmDefinition(exampleParams)['Chart.yaml'].name;

{
  cluster: cluster.k8scluster,
  exampleParams: exampleParams,
  exampleApplication: {
    apiVersion: 'argoproj.io/v1alpha1',
    kind: 'Application',
    metadata: {
      name: exampleParams.name + '-' + chartName + '-test',
      namespace: 'argocd',
    },
    spec: {
      project: exampleParams.project ,
      destination: {
        server: exampleParams.destinationServer,
        namespace: 'cert-manager',
      },
      source: {
        repoURL: 'https://example.invalid/k8s-lab.git',
        targetRevision: 'main',
        path: exampleParams.sourcePath,
      },
    },
  },
}


// local globals = import '../../../../libs/globals.libsonnet';
// (import 'cluster.libsonnet') +
// {
// # Variables from `cluster.libsonnet` and `libs/globals.libsonnet`
//   name: name,
//   revision: 'main',
//   destinationServer: server,
//   sourcePath: 'kubernetes' + cluster + Charts.name,
//   domain: 'k8s.lab',
//   hostname: 'coreplatform',
//   policy: importstr 'policy.csv',
//   region: 'az1',
//   environment: 'dev',
//   repositories: {
//     'k8s-cluster-configuration': {
//       url: 'https://github.com/belajarpowershell/k3s-repository.git',
//     },
//   },
//   timeZone: 'America/Argentina/Buenos_Aires'
// }
