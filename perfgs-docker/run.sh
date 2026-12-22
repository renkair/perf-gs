#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

IMAGE_NAME="${IMAGE_NAME:-perfgs:1.0}"
CONTAINER_NAME="${CONTAINER_NAME:-perfgs}"
WORKDIR="/workspace/perf-gs"
DATASET_DIR="${DATASET_DIR:-${HOME}/dataset}"
OUTPUT_DIR="${OUTPUT_DIR:-${HOME}/output/perfgs}"

DOCKER="${DOCKER:-docker}"
if ! command -v "${DOCKER}" >/dev/null 2>&1; then
    echo "Error: ${DOCKER} is not installed." >&2
    exit 1
fi

if ! "${DOCKER}" image inspect "${IMAGE_NAME}" >/dev/null 2>&1; then
    echo "Image ${IMAGE_NAME} not found. Building it first..."
    "${SCRIPT_DIR}/build.sh" "${IMAGE_NAME}"
fi

mkdir -p "${OUTPUT_DIR}"

DOCKER_ARGS=(
    --rm
    --gpus all
    --name "${CONTAINER_NAME}"
    --shm-size=16g
    --cap-add=CAP_SYS_ADMIN
    --user "$(id -u):$(id -g)"

    # Required for NVIDIA Container Toolkit to expose the Vulkan driver/ICD.
    -e NVIDIA_DRIVER_CAPABILITIES=all
    -e HOME=/tmp

    -v "${REPO_ROOT}:${WORKDIR}"
    -v "${DATASET_DIR}:/datasets"
    -v "${OUTPUT_DIR}:/output/perfgs"
    -v "${OUTPUT_DIR}:${WORKDIR}/outputs"
    -v "${SCRIPT_DIR}/entrypoint.sh:/usr/local/bin/perfgs-entrypoint.sh:ro"
    --entrypoint /usr/local/bin/perfgs-entrypoint.sh
    -w "${WORKDIR}"
)

# Forward the host X11 display so the interactive viewer can open a window.
if [[ -n "${DISPLAY:-}" && -d /tmp/.X11-unix ]]; then
    DOCKER_ARGS+=(
        -e "DISPLAY=${DISPLAY}"
        -v /tmp/.X11-unix:/tmp/.X11-unix:rw
    )
    if [[ -n "${XAUTHORITY:-}" && -f "${XAUTHORITY}" ]]; then
        DOCKER_ARGS+=(
            -e "XAUTHORITY=/tmp/.Xauthority"
            -v "${XAUTHORITY}:/tmp/.Xauthority:ro"
        )
    elif [[ -f "${HOME}/.Xauthority" ]]; then
        DOCKER_ARGS+=(
            -e "XAUTHORITY=/tmp/.Xauthority"
            -v "${HOME}/.Xauthority:/tmp/.Xauthority:ro"
        )
    fi
fi

if [[ -t 0 && -t 1 ]]; then
    DOCKER_ARGS+=(-it)
fi

# Pass an optional command through to the container; otherwise entrypoint.sh starts a shell.
exec "${DOCKER}" run "${DOCKER_ARGS[@]}" "${IMAGE_NAME}" "$@"
