local globals = import '../../../../libs/globals.libsonnet';
(import 'cluster.libsonnet') +
{
  name: 'k3s1',
  domain: 'k8s.lab',
  hostname: 'k3s1',
  policy: importstr 'policy.csv',
  region: 'az1',
  environment: 'dev',
  repositories: {
    'k8s-cluster-configuration': {
      url: 'https://github.com/belajarpowershell/k3s-repository.git',      
    },
  },
  timeZone: 'America/Argentina/Buenos_Aires'
}
