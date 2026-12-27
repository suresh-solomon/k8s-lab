ArgoCD is manually deployed using helm

```
k create ns argocd
helm repo add argo https://argoproj.github.io/argo-helm
helm install argocd argo/argo-cd --version 6.4.0 -n argocd
```

---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: argocd-server
  namespace: argocd
spec:
  ingressClassName: traefik
  rules:
    - host: argocd.k8s.lab
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: argocd-server
                port:
                  number: 80

```
Once created to self manage ArgoCD the source repository is required.
The folder is outside of the cluster, stored the argocd-helm/cluster folder.

This will allow the deployment of jsonnet-helm and jsonnet-helm-with-crds be deployed first.
( Chicken and egg situation to deploy applications using jsonnet)




