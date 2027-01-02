
#!/usr/bin/env bash

set -Eeuo pipefail

# ----------------------------------------
# K3s Remote Kubeconfig Downloader
# ----------------------------------------

usage() {
    cat <<'EOF'
Usage: ./get-k3s-config.sh [--help]

Interactively download a K3s kubeconfig over SSH. Prompts accept these
defaults when left blank:
  Server IP/FQDN: 192.168.100.201
  SSH username:   ubuntu
  Context name:   k3s1

Enter another server and a unique context name to add a different cluster.
Each run saves a separate file at ~/.kube/<context-name>.yaml. The context,
cluster, and user entries are named after the context so multiple files can
be combined without name collisions.

Examples:
  ./get-k3s-config.sh
  # At the prompts, enter 192.168.100.200 and coreplatform for that cluster.
  # Run it again and accept the defaults to download k3s1.

Use one downloaded config:
  kubectl --kubeconfig ~/.kube/k3s1.yaml get nodes

Use multiple downloaded configs together in the current shell:
  export KUBECONFIG="$HOME/.kube/coreplatform.yaml:$HOME/.kube/k3s1.yaml"
  kubectl config get-contexts
  kubectl --context k3s1 get nodes

Requirements: ssh, scp, kubectl, and python3 locally; SSH access and sudo
permission to read /etc/rancher/k3s/k3s.yaml on the remote server.
EOF
}

if [[ $# -gt 0 ]]; then
    if [[ $# -eq 1 && ( "$1" == "-h" || "$1" == "--help" ) ]]; then
        usage
        exit 0
    fi
    echo "ERROR: Unknown argument(s): $*" >&2
    usage >&2
    exit 2
fi

read -rp "K3s Server IP/FQDN [192.168.100.201]: " SERVER
SERVER="${SERVER:-192.168.100.201}"
read -rp "SSH Username [ubuntu]: " SSH_USER
SSH_USER="${SSH_USER:-ubuntu}"

read -rp "Kubernetes Context Name [k3s1]: " CONTEXT
CONTEXT="${CONTEXT:-k3s1}"

if [[ -z "$SERVER" ]]; then
    echo "ERROR: Server IP/FQDN is required."
    exit 1
fi

REMOTE="${SSH_USER}@${SERVER}"
KUBE_DIR="${HOME}/.kube"
KUBE_FILE="${KUBE_DIR}/${CONTEXT}.yaml"
LOCAL_TMP="${KUBE_FILE}.tmp.$$"
REMOTE_TMP="/tmp/k3s-kubeconfig-${SSH_USER}-$$"

mkdir -p "$KUBE_DIR"
chmod 700 "$KUBE_DIR"

if ! command -v python3 >/dev/null 2>&1; then
    echo "ERROR: python3 is required to make kubeconfig names unique."
    exit 1
fi

echo
echo "K3s Server : ${SERVER}"
echo "SSH User   : ${SSH_USER}"
echo "Context    : ${CONTEXT}"
echo "Destination: ${KUBE_FILE}"
echo

cleanup() {
    ssh "$REMOTE" "rm -f '${REMOTE_TMP}'" 2>/dev/null || true
    rm -f "$LOCAL_TMP"
}
trap cleanup EXIT

echo "[1/5] Checking SSH connectivity..."

ssh -o ConnectTimeout=10 "$REMOTE" "true"

echo "[2/5] Preparing remote kubeconfig..."
echo "Enter the remote sudo password if prompted."

ssh -tt "$REMOTE" \
    "sudo install -o \$(id -u) -g \$(id -g) -m 600 \
    /etc/rancher/k3s/k3s.yaml '${REMOTE_TMP}'"

echo "[3/5] Downloading kubeconfig..."

scp "${REMOTE}:${REMOTE_TMP}" "${KUBE_FILE}"

chmod 600 "$KUBE_FILE"

echo "[4/5] Updating API server endpoint..."

kubectl --kubeconfig "$KUBE_FILE" config view --raw -o json |
    python3 -c '
import json
import sys

context_name, server = sys.argv[1:]
config = json.load(sys.stdin)

def find_entry(section, name):
    matches = [entry for entry in config[section] if entry["name"] == name]
    if len(matches) != 1:
        raise SystemExit("Expected one {} entry named {!r}".format(section, name))
    return matches[0]

current_context_name = config["current-context"]
context = find_entry("contexts", current_context_name)
cluster_name = context["context"]["cluster"]
cluster = find_entry("clusters", cluster_name)
user_name = context["context"].get("user")
user = find_entry("users", user_name) if user_name else None

for section, selected in (
    ("contexts", context),
    ("clusters", cluster),
    ("users", user),
):
    if selected is not None and any(
        entry is not selected and entry["name"] == context_name
        for entry in config[section]
    ):
        raise SystemExit(
            "Cannot rename {} entry: {!r} already exists".format(
                section, context_name
            )
        )

context["name"] = context_name
context["context"]["cluster"] = context_name
cluster["name"] = context_name
cluster["cluster"]["server"] = "https://{}:6443".format(server)
if user is not None:
    context["context"]["user"] = context_name
    user["name"] = context_name
config["current-context"] = context_name

json.dump(config, sys.stdout, indent=2)
sys.stdout.write("\n")
' "$CONTEXT" "$SERVER" > "$LOCAL_TMP"

chmod 600 "$LOCAL_TMP"
mv "$LOCAL_TMP" "$KUBE_FILE"

echo "[5/5] Testing Kubernetes connection..."

kubectl --kubeconfig "$KUBE_FILE" \
    --context "$CONTEXT" get nodes -o wide

echo
echo "SUCCESS: Kubeconfig downloaded."
echo "File: ${KUBE_FILE}"
echo
echo "Refresh KUBECONFIG in this shell to include newly downloaded files:"
echo "export KUBECONFIG=\"\$(find \"\$HOME/.kube\" -maxdepth 1 -type f \\"
echo "    \\( -name '*.yaml' -o -name '*.yml' \\) -print | sort | paste -sd ':' -)\""
echo
echo "Switch to this context with:"
echo "kubectl config use-context '${CONTEXT}'"
echo
echo "Or use this file directly:"
echo "kubectl --kubeconfig '${KUBE_FILE}' get nodes"
