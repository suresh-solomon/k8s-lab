local chart = import '../../libs/cert-manager/v1.14.4/Chart.libsonnet';
local p = import '../params.libsonnet'; // nothing from here is used
local overrides = import 'overrides.libsonnet';

# Generate the Helm chart definition using params.
# values.yaml combines the library defaults/customizations
# with the local overrides from overrides.libsonnet.
 
chart.HelmDefinition(p) {
  'values.yaml'+: overrides,
}

# to apply this helm chart manually, run:
## Cannot run this command for jsonnet helm manifest
# kubectl apply -f <(jsonnet k3s-master/ingress-nginx/helm/helm-chart.libsonnet)

