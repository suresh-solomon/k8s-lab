# What does this file do?

local globals = import '../../globals.libsonnet';
local defaultValues = import 'values.libsonnet';
local c = import 'customizations.libsonnet';
local p = import 'parameters.json';

local name = p.name;
local chartRepository = p.repository;
local chartVersion = p.version;

{
  HelmDefinition(p):: {
    'Chart.yaml': {
      name: name,
      apiVersion: 'v2',
      version: chartVersion,
      dependencies: [
        {
          name: name,
          repository: chartRepository,
          version: chartVersion,
        },
      ],
    },
    'values.yaml': {
      [name]+: defaultValues + c.Customizations(p),
    },
  },
}
