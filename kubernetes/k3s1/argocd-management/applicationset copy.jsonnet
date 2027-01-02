local p = import '../params.libsonnet';
local clustermgmt = import '../../libs/argocd-management/cluster-applicationsets.libsonnet';


// the application is as declared in `/libs/argocd-management/cluster-applicationsets.libsonnet`
// each type of ArgoCD applicaton is generated based on the individual requirements.


//clustermgmt.BaseClusterApp(p)
//clustermgmt.ClusterApp(p)
// Example only , only one application to be configured here.
[
  clustermgmt.BaseClusterApp(p),
  clustermgmt.ClusterApp(p),
]


