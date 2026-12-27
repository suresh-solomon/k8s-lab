# Customizations are done outside of values.libsonnet/values.yaml
# to preserve customizations.
# Changes to the original Helm charts can overwrite changes
# if made directly in values.yaml.

{
  Customizations(p):: {
    local name =
      if p.name == 'k3s-master'
      then 'k3s-master-example-001'
      else 'ddd',

    namespaceOverride: name,

    serviceAccount: {
      create: false,
      name: '',
      automountServiceAccountToken: true,
      annotations: {},
    },
    installCRDs: true,
  },
}
