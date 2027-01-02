local projects = import '../../libs/argocd-management/argocd-project.libsonnet';
local cluster = import '../cluster.libsonnet';

projects.LocalUserBindings(cluster.name)
