# PERF-GS development environment (Vulkan, no CUDA/PyTorch required)
FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV PYTHONUNBUFFERED=1

# System dependencies: Python 3.10, Vulkan loader/tools, Mesa Vulkan drivers
# (AMD RADV / Intel / Lavapipe), and common windowing libraries for SlangPy.
RUN apt-get update && apt-get install -y --no-install-recommends \
    python3.10 \
    python3.10-dev \
    python3-pip \
    git \
    ca-certificates \
    build-essential \
    libvulkan1 \
    vulkan-tools \
    mesa-vulkan-drivers \
    libgl1 \
    libegl1 \
    libglib2.0-0 \
    libgomp1 \
    libx11-6 \
    libxext6 \
    libxrender1 \
    libxrandr2 \
    libxinerama1 \
    libxcursor1 \
    libxi6 \
    libxxf86vm1 \
    libxfixes3 \
    libxkbcommon0 \
    libwayland-client0 \
    libwayland-cursor0 \
    libwayland-egl1 \
    && rm -rf /var/lib/apt/lists/*

# Make Python 3.10 the default
RUN ln -sf /usr/bin/python3.10 /usr/bin/python && \
    ln -sf /usr/bin/pip3 /usr/bin/pip

WORKDIR /workspace/perf-gs

# Install PERF-GS (including SlangPy and dev/test tools) in editable mode.
COPY . .

RUN python -m pip install --no-cache-dir --upgrade pip setuptools wheel && \
    python -m pip install --no-cache-dir -e ".[dev]"

CMD ["/bin/bash"]
