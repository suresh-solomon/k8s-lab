# Coreplatform tools

## Deploy k3s

```
sudo curl -sfL https://get.k3s.io | sh -
```

```
export KUBECONFIG=/etc/rancher/k3s/k3s.yaml
```

```
mkdir -p ~/.kube

sudo cp /etc/rancher/k3s/k3s.yaml ~/.kube/config

sudo chown "$(id -u):$(id -g)" ~/.kube/config

chmod 600 ~/.kube/config

export KUBECONFIG=~/.kube/config
```

## Configure storage 

Update default manifest
` /var/lib/rancher/k3s/server/manifests/local-storage.yaml`
to use `/data/local-path` storage as default path

```
sudo sed -i 's|/var/lib/rancher/k3s/storage|/data/local-path|g' \
/var/lib/rancher/k3s/server/manifests/local-storage.yaml
```

Verify
```
sudo grep -A5 'nodePathMap' \
/var/lib/rancher/k3s/server/manifests/local-storage.yaml
```


## Tools to deploy after k3s is setup.

### Traefik

Default with k3s

### ArgoCD

```
k create ns argocd
helm repo add argo https://argoproj.github.io/argo-helm
helm install argocd argo/argo-cd --version 6.4.0 -n argocd


#to remove
helm uninstall argocd argo/argo-cd --version 6.4.0
```
Expose Argocd Web
```
kubectl patch configmap argocd-cmd-params-cm \
  -n argocd \
  --type merge \
  -p '{"data":{"server.insecure":"true"}}'

kubectl rollout restart deployment argocd-server -n argocd
```
```
user : admin
password: get from command below.

kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d && echo
```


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
Cert-manager
CoreDNS
Local DNS

