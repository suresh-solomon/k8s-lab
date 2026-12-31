# Core platform applications

`app-of-apps/applicationset.yaml` defines an Argo CD ApplicationSet. Its Git
files generator reads `app-of-apps/configs/*.yaml` and creates one Argo CD
Application from each matching file. These config files provide the template
values (`name`, repository, revision, source path, namespace, and plugin name);
they are not themselves Kubernetes or Argo CD Application manifests.

Each generated Application points to an application directory, such as
`cert-manager` or `vault`, and selects the
`jsonnet-helm-with-crds-v1.0` config-management plugin. Those directories
contain `helm-chart.libsonnet` and their local overrides. The plugin is
selected in the Application spec; its implementation is not defined here.

## Why are the ApplicationSet config files YAML instead of Jsonnet?

The Git files generator consumes JSON or YAML files as input data. It does not
evaluate Jsonnet, so a `.jsonnet` file cannot be used directly as one of these
generator inputs. The files could be authored in Jsonnet if a separate build
step renders them to JSON or YAML before Argo CD reads them, but plain YAML is
the direct input format used here.

This is separate from the child Applications' source directories: Argo CD can
render Jsonnet sources, and this setup explicitly selects a config-management
plugin for those applications.