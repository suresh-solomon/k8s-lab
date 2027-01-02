#!/usr/bin/env bash
set -e

shopt -s expand_aliases

if command -v podman &> /dev/null; then
    alias docker='podman'
    VOLUME_FLAG=":Z"
else
    VOLUME_FLAG=""
fi

# Resolve the parent directory (~/git-repo/labv2) regardless of where you run the script from
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

IMAGE="localhost/mkdocs-d2"
PORT=8000

echo "Mounting project root: $PROJECT_ROOT"
echo "Starting MkDocs Material on http://localhost:$PORT ..."

docker run --rm -it \
    -p ${PORT}:8000 \
    -v "${PROJECT_ROOT}:/docs${VOLUME_FLAG}" \
    "$IMAGE"
