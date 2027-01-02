local globals = import '../../../../libs/globals.libsonnet';
local cluster = import 'cluster.libsonnet';
(import 'cluster.libsonnet') +
{
# Variables from `cluster.libsonnet` and `libs/globals.libsonnet`
  // not used anywhere name: 'aaaa', //cluster.name + 'sss',
  //revision: 'main',
  //destinationServer: cluster.server,
  //sourcePath: 'kubernetes/' + cluster.k8scluster,
  //domain: 'k8s.lab',
  //hostname: name,
  // policy: importstr 'policy.csv',
  //region: 'az1',
  //environment: 'dev',
  // repositories: {
  //   'k8s-cluster-configuration': {
  //     url: 'https://github.com/belajarpowershell/k3s-repository.git',
  //   },
  // },
  //timeZone: 'America/Argentina/Buenos_Aires'
}
