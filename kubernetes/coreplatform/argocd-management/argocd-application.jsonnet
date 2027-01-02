local p = import '../params.libsonnet';
local k3s1 = (import '../../k3s1/cluster.libsonnet') + {
  repoURL: p.repoURL,
  project: p.project,
};
local clustermgmt = import '../../libs/argocd-management/cluster-argocd-application.libsonnet';
local kube = import '../../libs/kube.libsonnet';

// the application is as declared in `/libs/argocd-management/cluster-applicationsets.libsonnet`
// each type of ArgoCD applicaton is generated based on the individual requirements.


//clustermgmt.BaseClusterApp(p)
//clustermgmt.ClusterApp(p)
// Example only , only one application to be configured here.
[
  clustermgmt.JsonnetHelmApplicationWithCrds(p, 'cert-manager', 'cert-manager'),
  clustermgmt.JsonnetHelmApplicationWithCrds(p, 'vault', 'vault'),
  clustermgmt.JsonnetHelmApplicationWithCrds(k3s1, 'cert-manager', 'cert-manager') {
    spec+: {
      project: p.name + '-platform',
    },
  },
  // clustermgmt.BaseClusterApp(p),
  //clustermgmt.ClusterApp(p),
  // clustermgmt.ClusterAppWithAutoSync(p),
  // clustermgmt.BaseClusterApp(p),
  // clustermgmt.ClusterAppProject(p),
  //clustermgmt.App(p, 'cert-manager', 'cert-manager'),
  //clustermgmt.AppWithAutoSync(p, 'cert-manager', 'cert-manager'),
  //clustermgmt.JsonnetHelmApplication(p, 'cert-manager', 'cert-manager'),

  //clustermgmt.JsonnetHelmApplicationWithCrdsAutosync(p, 'cert-manager', 'cert-manager'),
  //clustermgmt.JsonnetHelmApplicationCustomProj(p, 'cert-manager', 'cert-manager','projectxyz'), //arguments: ['cluster', 'name', 'namespace', 'project'],

]
