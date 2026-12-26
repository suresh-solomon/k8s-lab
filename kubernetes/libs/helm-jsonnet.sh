
#!/usr/bin/env bash
#
# helm-jsonnet.sh
# Download Helm charts and convert them to Jsonnet Helm format.
#
# Usage:
# ./helm-jsonnet.sh <repo-alias> <helm-repo-url> <chart-name> <version> [output-dir] [git-repository] [app-name]

set -Eeuo pipefail

SCRIPT_NAME="$(basename "$0")"

usage() {
    cat <<EOF
Usage:
  $SCRIPT_NAME <repo-alias> <helm-repo-url> <chart-name> <version> [output-dir] [git-repository] [app-name]

Example:
  $SCRIPT_NAME argo https://argoproj.github.io/argo-helm argo-cd 4.10.0 ./ https://github.com/kubernetes/01-example-helm 001-example

Arguments:
  repo-alias       Helm repository alias
  helm-repo-url    Helm repository URL
  chart-name       Helm chart name
  version          Helm chart version
  output-dir       Output directory (default: ./)
  git-repository   Application Git repository URL (default: empty)
  app-name         Application name (default: chart name)

EOF
}

die() {
    echo "ERROR: $*" >&2
    exit 1
}

[[ $# -ge 4 && $# -le 7 ]] || {
    usage >&2
    exit 2
}

REPO_ALIAS="$1"
REPO_URL="$2"
CHART_NAME="$3"
CHART_VERSION="$4"
OUTPUT_DIR="${5:-.}"
GIT_REPOSITORY="${6:-}"
APP_NAME="${7:-$CHART_NAME}"

# Check dependencies
for cmd in helm yq jsonnetfmt; do
    command -v "$cmd" >/dev/null 2>&1 ||
        die "Required command not found: $cmd"
done

# Verify mikefarah/yq v4
YQ_VERSION="$(yq --version 2>&1 || true)"

[[ "$YQ_VERSION" == *"version v4."* || "$YQ_VERSION" == *"version 4."* ]] ||
    die "mikefarah/yq v4+ required. Detected: $YQ_VERSION"

CHART_REF="${REPO_ALIAS}/${CHART_NAME}"

# Directory structure: /application/version/
DEST_DIR="${OUTPUT_DIR%/}/${CHART_NAME}/${CHART_VERSION}"

[[ ! -e "$DEST_DIR" ]] ||
    die "Destination already exists: $DEST_DIR"

mkdir -p "$OUTPUT_DIR"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

# Add/update Helm repository
echo
echo "==> Adding/updating Helm repository: $REPO_ALIAS"

helm repo add "$REPO_ALIAS" "$REPO_URL" --force-update
helm repo update "$REPO_ALIAS"

# Download Helm chart
echo
echo "==> Downloading $CHART_REF version $CHART_VERSION"

helm pull "$CHART_REF" \
    --version "$CHART_VERSION" \
    --untar \
    --untardir "$TMP_DIR"

EXTRACTED_DIR="$TMP_DIR/$CHART_NAME"

[[ -d "$EXTRACTED_DIR" ]] ||
    die "Extracted chart directory not found."

# Create destination directory
echo
echo "==> Preparing output directory: $DEST_DIR"

mkdir -p "$(dirname "$DEST_DIR")"

mv "$EXTRACTED_DIR" "$DEST_DIR"

VALUES_FILE="$DEST_DIR/values.yaml"

[[ -f "$VALUES_FILE" ]] ||
    die "values.yaml not found in downloaded chart."

# Convert values.yaml to Jsonnet
echo
echo "==> Converting values.yaml to values.libsonnet"

if ! yq -o=json '.' "$VALUES_FILE" |
     jsonnetfmt - > "$DEST_DIR/values.libsonnet"; then
    die "Failed to convert values.yaml to Jsonnet."
fi

[[ -s "$DEST_DIR/values.libsonnet" ]] ||
    die "values.libsonnet is empty."

# Generate parameters.json
echo
echo "==> Creating parameters.json"

PARAMETERS_FILE="$DEST_DIR/parameters.json"

cat > "$PARAMETERS_FILE" <<EOF
{
  "repository": "$REPO_URL",
  "name": "$CHART_NAME",
  "version": "$CHART_VERSION"
}
EOF

python3 -m json.tool "$PARAMETERS_FILE" >/dev/null ||
    die "Generated parameters.json is invalid."

# Validate generated JSON
if ! python3 -m json.tool "$PARAMETERS_FILE" >/dev/null; then
    die "Generated parameters.json is invalid."
fi

# Generate Chart.libsonnet
echo
echo "==> Creating Chart.libsonnet"

cat > "$DEST_DIR/Chart.libsonnet" <<'EOF'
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
EOF

[[ -s "$DEST_DIR/Chart.libsonnet" ]] ||
    die "Chart.libsonnet generation failed."


# Generate customizations.libsonnet
echo
echo "==> Creating customizations.libsonnet"

cat > "$DEST_DIR/customizations.libsonnet" <<'EOF'
# Customizations are done outside of values.libsonnet/values.yaml
# to preserve customizations.
# Changes to the original Helm charts can overwrite changes
# if made directly in values.yaml.

{
  Customizations(p):: {
    local name =
      if p.name == 'k3s-master'
      then 'k3s-master-example-001'
      else 'ddd',

    namespaceOverride: name,

    serviceAccount: {
      create: false,
      name: '',
      automountServiceAccountToken: true,
      annotations: {},
    },
  },
}
EOF

[[ -s "$DEST_DIR/customizations.libsonnet" ]] ||
    die "customizations.libsonnet generation failed."

# Summary
echo
echo "========================================"
echo " Helm to Jsonnet conversion completed"
echo "========================================"
echo "Application : $APP_NAME"
echo "Chart       : $CHART_NAME"
echo "Version     : $CHART_VERSION"
echo "Repository  : $GIT_REPOSITORY"
echo "Output      : $DEST_DIR"
echo
echo "Generated files:"
echo "  - values.yaml"
echo "  - values.libsonnet"
echo "  - parameters.json"
echo "  - Chart.libsonnet"
echo "  - customizations.libsonnet"
echo "========================================"
