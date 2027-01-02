# Kubernetes tools

Install kubectl

```
 curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"


```



Install helm

```
curl -fsSL -o get_helm.sh https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-4
chmod 700 get_helm.sh
./get_helm.sh
```

yq
```
sudo apt install yq # installs version 3

# installs version 4
sudo wget https://github.com/mikefarah/yq/releases/latest/download/yq_linux_amd64 -O /usr/local/bin/yq
sudo chmod +x /usr/local/bin/yq
```

jq
```
sudo apt install jq
```

jsonnet
```
sudo apt install jsonnet
```


argocd cli

```
wget https://github.com/argoproj/argo-cd/releases/download/v2.4.14/argocd-linux-amd64
chmod +x argocd-linux-amd64

#sudo mv argocd-linux-amd64 /usr/local/bin/argocd
mv argocd-linux-amd64 /usr/local/bin/argocd


```

