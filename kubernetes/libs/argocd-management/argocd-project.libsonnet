local argocd = import 'argocd.libsonnet';
local policyCsv = std.stripChars(importstr 'policy.csv', '\r\n');
local projectCsv = std.stripChars(importstr 'projects.csv', '\r\n');
local policyRows = [
  local columns = std.split(line, ',');
  {
    type: columns[0],
    role: columns[1],
    subject: columns[2],
    resource: columns[3],
    action: columns[4],
  }
  for line in std.split(policyCsv, '\n')
  if line != '' && line != 'type,role,subject,resource,action'
];

local projectPolicies = [
  {
    role: row.role,
    resource: row.resource,
    action: row.action,
  }
  for row in policyRows
  if row.type == 'policy'
];

local standardRoleTemplates = {
  admin: {
    description: 'Full application access within this project',
  },
  viewer: {
    description: 'Read-only application access within this project',
  },
};

local project(name, description) = {
  name: name,
  description: description,
  server: '*',
  namespace: '*',
  clusterResourceWhitelist: [
    {
      group: '*',
      kind: '*',
    },
  ],
};

local projects = [
  local columns = std.split(line, ',');
  project(columns[0], columns[1])
  for line in std.split(projectCsv, '\n')
  if line != '' && line != 'name,description'
];

local projectRole(projectName, roleType) =
  local template = standardRoleTemplates[roleType];
  local policies = [
    policy
    for policy in projectPolicies
    if policy.role == roleType
  ];
  local groups = [
    assignment.subject
    for assignment in policyRows
    if assignment.type == 'group' && assignment.role == roleType
  ];
  local roleName = projectName + '-' + roleType;
  assert std.length(policies) > 0 : 'No policies configured for role ' + roleType;
  {
    name: roleName,
    description: template.description,
    policies: [
      'p, proj:' + projectName + ':' + roleName + ', ' +
      policy.resource + ', ' + policy.action + ', ' +
      projectName + '/*, allow'
      for policy in policies
    ],
    groups: groups,
  };

{
  StandardSourceRepos: [
    'https://github.com/suresh-solomon/k8s-lab.git',
    'https://argoproj.github.io/argo-helm',
    'https://charts.jetstack.io',
    'https://github.com/suresh-solomon',
  ],

  Projects: projects,

  LocalUserBindings(clusterName): [
    'g, ' + assignment.subject + ', proj:' +
    clusterName + '-' + project.name + ':' +
    clusterName + '-' + project.name + '-' + assignment.role
    for project in $.Projects
    for assignment in policyRows
    if assignment.type == 'user'
  ],

  CreateProject(project, clusterName, clusterSettings)::
    local projectName = clusterName + '-' + project.name;
    local description = project.description + ' for cluster ' + clusterName;
    local roles = [
      projectRole(projectName, roleType)
      for roleType in ['admin', 'viewer']
    ];
    argocd.AppProject(
      projectName,
      roles[0],
      project.server,
      project.namespace
    ) {
      metadata+: {
        namespace: 'argocd',
      },
      spec+: {
        description: description,
        roles: roles,
        sourceRepos: clusterSettings.sourceRepos,
        destinations: clusterSettings.destinations,
        clusterResourceWhitelist: project.clusterResourceWhitelist,
      },
    },
}
