# Customizations are done outside of values.libsonnet/values.yaml to preserve customizations.
# changes on the original helm charts can overwrite changes if done on values.yaml

{
  Customizations(p):: {
  local name = if p.name == 'k3s-master' then 'k3s-master-example-001' else 'ddd',
    
    namespaceOverride: name,
    serviceAccount: {
    create: false,
    name: '',
    automountServiceAccountToken: true,
    annotations: {},
    },

    
  },
}