local clustermgmt = import '../libs/clustermanagement.libsonnet';
local kube = import '../libs/kube.libsonnet';

// This function provides default Rbac rules for Future Factory and DXC.
local k3sRbac(p) = clustermgmt.App(p, 'rbac', 'rbac') {
  spec+: {
    project: 'platform',
    source+: {
      path: 'libs/k3s/rbac',
    },
    syncPolicy: {
      automated: {},
      syncOptions: [
        'CreateNamespace=true',
      ],
    },
  },
};

local versionChooser(p) = {
  spec+: {
    project: 'platform',
    source+: {
      path: 'libs/k3s/upgrade-plans',
      directory+: {
        jsonnet: {
          tlas: [
            {
              code: false,
              name: 'version',
              value: p.version,
            },
          ],
        },
      },
    },
    syncPolicy: {
      //automated: {},
      syncOptions: [
        'CreateNamespace=true',
      ],
    },
  },
};

{
  DefaultApplications(p):: {

    // https://github.com/bitnami-labs/sealed-secrets
    sealed_secrets: clustermgmt.JsonnetHelmApplicationWithCrds(p, 'sealed-secrets', 'kube-system') {
      spec+: {
        project: 'platform',
        syncPolicy: {
          automated: {
            prune: true,
            selfHeal: false,
          },
          syncOptions: [
            'CreateNamespace=true',
          ],
        },
      },
    },

    // filebeat: clustermgmt.App(p, 'filebeat', 'beats') {
    //   spec+: {
    //     project: 'platform',
    //     source+: {
    //       path: 'libs/logging/filebeat',
    //       directory+: {
    //         jsonnet: {
    //           tlas: [
    //             {
    //               code: false,
    //               name: 'country',
    //               value: p.country,
    //             },
    //             {
    //               code: false,
    //               name: 'name',
    //               value: p.name,
    //             },
    //             {
    //               code: false,
    //               name: 'factory',
    //               value: p.factory,
    //             },
    //           ],
    //         },
    //       },
    //     },
    //     syncPolicy: {
    //       automated: {
    //         prune: true,
    //         selfHeal: false,
    //       },
    //       syncOptions: [
    //         'CreateNamespace=true',
    //       ],
    //     },
    //   },
    // },

    'fluent-bit': clustermgmt.JsonnetHelmApplication(p, 'fluent-bit', 'logging') {
      spec+: {
        project: 'platform',
        syncPolicy: {
          automated: {},
          syncOptions: [
            'CreateNamespace=true',
          ],
        },
      },
    },


    // https://github.com/external-secrets/external-secrets
    external_secrets_operator: clustermgmt.JsonnetHelmApplicationWithCrds(p, 'external-secrets-operator', 'external-secrets') {
      spec+: {
        project: 'platform',
        syncPolicy: {
          automated: {
            prune: true,
            selfHeal: false,
          },
          syncOptions: [
            'CreateNamespace=true',
          ],
        },
      },
    },

    // Allow services to register their ip in Azure Private Dns.
    external_dns: clustermgmt.JsonnetHelmApplication(p, 'external-dns', 'external-dns') {
      spec+: {
        project: 'platform',
        syncPolicy: {
          automated: {
            prune: true,
            selfHeal: false,
          },
          syncOptions: [
            'CreateNamespace=true',
          ],
        },
      },
    },

    // https://github.com/jetstack/cert-manager
    cert_manager: clustermgmt.JsonnetHelmApplicationWithCrds(p, 'cert-manager', 'cert-manager') {
      spec+: {
        project: 'platform',
        syncPolicy: {
          automated: {
            prune: true,
            selfHeal: false,
          },
          syncOptions: [
            'CreateNamespace=true',
          ],
        },
      },
    },

    nginx: clustermgmt.JsonnetHelmApplication(p, 'nginx', 'nginx') {
      spec+: {
        project: 'platform',
        syncPolicy: {
          automated: {
            prune: false,
            selfHeal: false,
          },
          syncOptions: [
            'CreateNamespace=true',
          ],
        },
      },
    },

    velero: clustermgmt.JsonnetHelmApplicationWithCrds(p, 'velero', 'velero') {
      spec+: {
        project: 'platform',
        syncPolicy: {
          automated: {
            prune: true,
            selfHeal: false,
          },
          syncOptions: [
            'CreateNamespace=true',
          ],
        },
      },
    },

    argoRollouts: clustermgmt.JsonnetHelmApplication(p, 'argo-rollouts', 'argo-rollouts') {
      spec+: {
        project: 'platform',
        syncPolicy: {
          automated: {
            prune: true,
            selfHeal: false,
          },
          syncOptions: [
            'CreateNamespace=true',
          ],
        },
      },
    },

    argo_events: clustermgmt.JsonnetHelmApplication(p, 'argo-events', 'argo-events') {
      spec+: {
        project: 'platform',
        syncPolicy: {
          automated: {
            prune: true,
            selfHeal: false,
          },
          syncOptions: [
            'CreateNamespace=true',
          ],
        },
      },
    },

    "dxc-nsmanager": clustermgmt.AppWithAutoSync(p, 'dxc-nsmanager', 'dxc-nsmanager'),
  },

  AdditionalApplicationsForGlobalSites(p):: {

    eck: clustermgmt.JsonnetHelmApplicationWithCrds(p, 'eck-operator', 'eck') {
      spec+: {
        project: 'platform',
        syncPolicy: {
          automated: {
            prune: true,
            selfHeal: false,
          },
          syncOptions: [
            'CreateNamespace=true',
          ],
        },
      },
    },
    
    elasticsearch: clustermgmt.App(p, 'elasticsearch', 'elasticsearch'),
    thanos: clustermgmt.JsonnetHelmApplicationWithCrds(p, 'thanos', 'thanos') {
      spec+: {
        project: 'platform',
        // syncPolicy: {
        //   automated: {
        //     //prune: true,
        //     //selfHeal: false,
        //   },
        // },
      },
    },
    thanos_rules: clustermgmt.App(p, 'thanos-rules', 'thanos') {
      spec+: {
        project: 'platform',
        source+: {
          path: 'libs/monitoring/thanos-15.4.6/rules',
        },
        syncPolicy: {
          automated: {
            prune: true,
            selfHeal: false,
          },
        },
      },
    },
    blackbox: clustermgmt.JsonnetHelmApplication(p, 'prometheus-blackbox-exporter', 'blackbox-exporter') {
      spec+: {
        syncPolicy: {
          automated: {
            prune: true,
            selfHeal: false,
          },
          syncOptions: [
            'CreateNamespace=true',
          ],
        },
      },
    },
    grafanaDashboardsGlobal: clustermgmt.App(p, 'grafana-dashboards-global', 'grafana-operator') {
      spec+: {
        source+: {
          path: 'libs/platform-components/grafana-operator-2.9.3/dashboards-global',
          directory+: {
            jsonnet: {
              extVars: [
                {
                  name: 'cluster-name',
                  value: p.name,
                },
              ],
            },
          },
        },
        syncPolicy: {
          automated: {
            prune: true,
            selfHeal: false,
          },
          syncOptions: [
            'CreateNamespace=true',
          ],
        },
      },
    },
  },

  MonitoringStack(p):: {
    prometheus: clustermgmt.JsonnetHelmApplication(p, 'prometheus', 'monitoring') {
      spec+: {
        project: 'platform',
        syncPolicy: {
          automated: {
            prune: true,
            selfHeal: false,
          },
          syncOptions: [
            'CreateNamespace=true',
            'ApplyOutOfSyncOnly=true',
            //'Replace=true',
          ],
        },
      },
    },

    // Workaround for prometheus CRD being too big..Split the installation of kube-prometheus-stack into two ArgoCD app,
    // 1) To installs prometheus Helm chart , 2) To install CRD only
    // https://github.com/prometheus-operator/prometheus-operator/issues/4439#issuecomment-1030198014
    prometheusCRDs: clustermgmt.App(p, 'prometheus-crds', 'monitoring') {
      spec+: {
        project: 'platform',
        source+: {
          path: 'charts/kube-prometheus-stack/charts/crds/crds/',
          repoURL: 'https://github.com/prometheus-community/helm-charts.git',
          targetRevision: 'kube-prometheus-stack-54.0.1',
        },
        syncPolicy: {
          automated: {
            prune: true,
            selfHeal: false,
          },
          syncOptions: [
            'ApplyOutOfSyncOnly=true',
            'Replace=true',
          ],
        },
      },
    },

    // Custom prometheus rules to monitor platform component.
    prometheusRules: clustermgmt.App(p, 'prometheus-rules', 'monitoring') {
      spec+: {
        project: 'platform',
        syncPolicy: {
          automated: {
            prune: true,
            selfHeal: false,
          },
          syncOptions: [
            'ApplyOutOfSyncOnly=true',
            'Replace=true',
          ],
        },
        source+: {
          path: 'libs/monitoring/platform-prometheus-rules',
          directory+: {
            jsonnet: {
              extVars: [
                {
                  name: 'cluster-type',
                  value: p.type,
                },
                {
                  name: 'cluster-name',
                  value: p.name,
                },
                {
                  name: 'k3s-type',
                  value: if std.objectHas(p, 'k3s_type') then p.k3s_type else '',
                },
              ],
            },
          },
        },
      },
    },

    // https://github.com/cloudworkz/kube-eagle
    kube_eagle: clustermgmt.JsonnetHelmApplication(p, 'kube-eagle', 'kube-eagle') {
      spec+: {
        project: 'platform',
        syncPolicy: {
          automated: {
            prune: true,
            selfHeal: false,
          },
          syncOptions: [
            'CreateNamespace=true',
          ],
        },
      },
    },

    grafanaOperator: clustermgmt.JsonnetHelmApplicationWithCrdsAutosync(p, 'grafana-operator', 'grafana-operator') {
      spec+: {
        project: 'platform',
        syncPolicy: {
          automated: {
            prune: true,
            selfHeal: false,
          },
        },
      },
    },
    grafanaDashboards: clustermgmt.App(p, 'grafana-dashboards', 'grafana-operator') {
      spec+: {
        project: 'platform',
        source+: {
          path: 'libs/platform-components/grafana-operator-2.9.3/dashboards',
        },
        syncPolicy: {
          automated: {
            prune: true,
            selfHeal: false,
          },
          syncOptions: [
            'CreateNamespace=true',
          ],
        },
      },
    },
  },

  // When installing k3s we disable the default local path provisioner. Instead we control it from here.
  // This allows us to set a different directory for data and possibly other benefits.
  DefaultK3sAddons(p):: {
    local_path_provisioner: clustermgmt.App(p, 'local-path', 'kube-system') {
      spec+: {
        project: 'platform',
        source+: {
          path: 'libs/k3s/local-path-provisioner',
        },
        syncPolicy: {
          automated: {},
          syncOptions: [
            'CreateNamespace=true',
          ],
        },
      },
    },
    version_chooser: clustermgmt.App(p, 'k3s-version-chooser', 'system-upgrade') + versionChooser(p),
    system_upgrade: clustermgmt.App(p, 'k3s-auto-upgrade', 'system-upgrade') {
      spec+: {
        project: 'platform',
        source+: {
          path: 'libs/k3s/system-upgrade',
        },
        syncPolicy: {
          automated: {},
          syncOptions: [
            'CreateNamespace=true',
          ],
        },
      },
    },
    //longhorn: clustermgmt.JsonnetHelmApplicationWithCrds(p, 'longhorn', 'longhorn-system'),

    rbac: k3sRbac(p),

  },

  // When installing k3s we disable the default local path provisioner. Instead we control it from here.
  // This allows us to set a different directory for data and possibly other benefits.
  // AddsOn for Single node k3s on HCI. Excluding longhorn storage.
  DefaultK3sAddonsOnSingleNodeOnHci(p):: {
    version_chooser: clustermgmt.App(p, 'k3s-version-chooser', 'system-upgrade') + versionChooser(p),
    system_upgrade: clustermgmt.App(p, 'k3s-auto-upgrade', 'system-upgrade') {
      spec+: {
        project: 'platform',
        source+: {
          path: 'libs/k3s/system-upgrade',
        },
        syncPolicy: {
          automated: {},
          syncOptions: [
            'CreateNamespace=true',
          ],
        },
      },
    },
    local_path_provisioner: clustermgmt.App(p, 'local-path', 'kube-system') {
      spec+: {
        project: 'platform',
        source+: {
          path: 'libs/k3s/local-path-provisioner-hci',
        },
        syncPolicy: {
          automated: {},
          syncOptions: [
            'CreateNamespace=true',
          ],
        },
      },
    },
    //longhorn: clustermgmt.JsonnetHelmApplicationWithCrds(p, 'longhorn', 'longhorn-system'),

    rbac: k3sRbac(p),

  },

  // AddsOn for HA k3s on HCI. Excluding local-path storage provisioner.
  DefaultHAK3sAddonsOnHci(p):: {
    version_chooser: clustermgmt.App(p, 'k3s-version-chooser', 'system-upgrade') + versionChooser(p),
    system_upgrade: clustermgmt.App(p, 'k3s-auto-upgrade', 'system-upgrade') {
      spec+: {
        project: 'platform',
        source+: {
          path: 'libs/k3s/system-upgrade',
        },
        syncPolicy: {
          automated: {},
          syncOptions: [
            'CreateNamespace=true',
          ],
        },
      },
    },
    longhorn: clustermgmt.JsonnetHelmApplicationWithCrds(p, 'longhorn', 'longhorn-system'),

    rbac: k3sRbac(p),

    metallb: clustermgmt.JsonnetHelmApplicationWithCrds(p, 'metallb', 'metallb-system') {
      spec+: {
        project: 'platform',
        syncPolicy: {
          automated: {
            prune: true,
            selfHeal: false,
          },
          syncOptions: [
            'CreateNamespace=true',
          ],
        },
        ignoreDifferences: [
          {
            group: 'apiextensions.k8s.io',
            kind: 'CustomResourceDefinition',
            name: 'addresspools.metallb.io',
            jsonPointers: [
              '/spec/conversion/webhook/clientConfig/caBundle',
            ],
          },
          {
            group: 'apiextensions.k8s.io',
            kind: 'CustomResourceDefinition',
            name: 'bgppeers.metallb.io',
            jsonPointers: [
              '/spec/conversion/webhook/clientConfig/caBundle',
            ],
          },
        ],
      },
    },

  },

  // When installing k3s we disable the default local path provisioner. Instead we control it from here.
  // This allows us to set a different directory for data and possibly other benefits.
  DefaultK3sAddonsAzure(p):: {
    version_chooser: clustermgmt.App(p, 'k3s-version-chooser', 'system-upgrade') + versionChooser(p),
    system_upgrade: clustermgmt.App(p, 'k3s-auto-upgrade', 'system-upgrade') {
      spec+: {
        project: 'platform',
        source+: {
          path: 'libs/k3s/system-upgrade',
        },
        syncPolicy: {
          automated: {},
          syncOptions: [
            'CreateNamespace=true',
          ],
        },
      },
    },
    local_path_provisioner: clustermgmt.App(p, 'local-path', 'kube-system') {
      spec+: {
        project: 'platform',
        source+: {
          path: 'libs/k3s/local-path-provisioner-azure',
        },
        syncPolicy: {
          automated: {},
          syncOptions: [
            'CreateNamespace=true',
          ],
        },
      },
    },
    longhorn: clustermgmt.JsonnetHelmApplicationWithCrds(p, 'longhorn', 'longhorn-system'),

    rbac: k3sRbac(p),

  },

  Policies(p):: {
    // gatekeeper: clustermgmt.JsonnetHelmApplicationWithCrds(p, 'gatekeeper', 'gatekeeper-system') {
    //   spec+: {
    //     syncPolicy: {
    //       automated: {},
    //       syncOptions: [
    //         'CreateNamespace=true',
    //       ],
    //     },
    //   },
    // },

    // policies: clustermgmt.App(p, 'policies', 'gatekeeper-system') {
    //   spec+: {
    //     syncPolicy: {
    //       //automated: {},
    //     },
    //   },
    // },
  },
}
