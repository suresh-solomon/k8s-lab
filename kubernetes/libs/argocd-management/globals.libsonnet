{
  clusterAppNamespaces: [
    'cert-manager',
    'vault',
  ],

  tenantID: 'ddddd',

  argocd: {
    encryptedData: {
      'admin.password': '',
      'admin.passwordMtime': '',
      'server.secretkey': '',
      'oidc.azure.clientSecret': '',
    },

    //# In order to get this works, the repositories/projects MUST grant access to the service account ##
    reposPrivatekey: {
      privateKey: '',

    },
    region1: {
      dev: [
        'lbu1',
        'lbu2',
      ],
      prd: [
        'lbu1',
        'lbu2',
      ],
    },
  },

  subscriptions: {
    azure: {
      dev: {
      },
      prd: {
      },
    },
  },

  //# Access HTTPS repositories link using reposPatToken ##
  gitrepos: {
    kubeApplicationsState: '',
  },

  //# Access ssh repositories link using reposPrivatekey ##
  gitrepossshkey: {
    kubeApplicationsState: '',
  },


  // servicePrincipals: import 'servicePrincipals.json',

  thanos: {
    // stores: import '../clusters/thanos-endpoints.json',
  },

  loganalyticsWorkspace: {
    dev: {
    },
    prd: {
    },
  }
}
