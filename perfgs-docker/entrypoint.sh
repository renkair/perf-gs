#!/usr/bin/env bash
set -euo pipefail

echo "=== PERF-GS container ==="

if command -v nvidia-smi >/dev/null 2>&1; then
    nvidia-smi --query-gpu=name,memory.total,driver_version --format=csv,noheader || true
fi

if command -v vulkaninfo >/dev/null 2>&1; then
    vulkaninfo --summary 2>/dev/null | sed -n '/^GPU0:/,/^$/p' || true
else
    echo "Warning: vulkaninfo not found (Vulkan loader/tools missing)" >&2
fi

if command -v python >/dev/null 2>&1; then
    echo "Python: $(python --version 2>&1)"
    if python -c "import slangpy" >/dev/null 2>&1; then
        python - <<'PY'
from importlib.metadata import version
print(f"SlangPy: {version('slangpy')}")
PY
    else
        echo "Warning: slangpy is not importable" >&2
    fi
fi

echo "Workspace: $(pwd)"
echo "========================="

if [[ $# -gt 0 ]]; then
    exec "$@"
fi

exec /bin/bash
