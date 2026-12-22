#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

IMAGE_NAME="${1:-perfgs:1.0}"

DOCKER="${DOCKER:-docker}"
if ! command -v "${DOCKER}" >/dev/null 2>&1; then
    echo "Error: ${DOCKER} is not installed." >&2
    exit 1
fi

echo "Building ${IMAGE_NAME} from ${SCRIPT_DIR}/Dockerfile..."
# The Dockerfile's COPY . . expects the repository root as the build context.
"${DOCKER}" build \
    --file "${SCRIPT_DIR}/Dockerfile" \
    --tag "${IMAGE_NAME}" \
    "${REPO_ROOT}"

echo "Built image ${IMAGE_NAME}."
