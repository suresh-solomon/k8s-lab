# connect to remote k3s instance

## From jumpbox: run command to download kubeconfig

```
./get-k3s-config.sh 
```

The script saves each cluster as a separate YAML file. If `KUBECONFIG` is
already set in the current shell, refresh it with the export command printed
by the script (or open a new shell) before running `kubectl config get-contexts`.
The current context is not changed automatically; select the new one with
`kubectl config use-context <context-name>`.

# Kubernetes configuration - load all kubeconfig files
1. Set KUBECONFIG dynamically
On your Debian jumpbox, add this to ~/.bashrc:
```
cat >> ~/.bashrc <<'EOF'

# Automatically load all Kubernetes kubeconfig YAML files
export KUBECONFIG="$(find "$HOME/.kube" -maxdepth 1 -type f \
    \( -name '*.yaml' -o -name '*.yml' \) \
    -print | sort | paste -sd ':' -)"
EOF
```

```
kubectl config get-contexts
kubectl config current-context
kubectl get nodes -o wide
kubectl get pods -A

```

alias add to `~/.bashrc
```
# Shell completion
source <(kubectl completion bash)
complete -o default -F __start_kubectl k

alias k='kubectl'
alias kg='kubectl get'
alias kgp='kubectl get pods -A'
alias kgn='kubectl get nodes -o wide'


alias kcc='kubectl config current-context'
alias kcg='kubectl config get-contexts'
alias kcu='kubectl config use-context'
```