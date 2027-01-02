// This is a debug tool to list the argocd constructors

local clustermgmt = import '../../libs/argocd-management/cluster-applicationsets.libsonnet';

// Names, signatures, resource kinds, and descriptions of exported constructors.


# List Constructor Calatog

//clustermgmt.ConstructorCatalog

# List Constructor names
[constructor.name for constructor in clustermgmt.ConstructorCatalog]

