local clusterManagement = import '../../libs/argocd-management/cluster-argocd-application.libsonnet';

[constructor.name for constructor in clusterManagement.ConstructorCatalog]
