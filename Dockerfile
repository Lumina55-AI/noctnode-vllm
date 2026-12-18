FROM ghcr.io/lumina55-ai/noctnode-python:3.12-ubuntu24.04-r2

RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      build-essential python3-dev libnuma1 libibverbs1 libgl1 libglib2.0-0t64 curl \
 && rm -rf /var/lib/apt/lists/*

RUN python -m venv /opt/vllm \
 && /opt/vllm/bin/pip install --no-cache-dir --timeout 120 \
      vllm==0.35.0 torch==2.14.0 'cuda-toolkit[nvcc,cccl]==13.0.3' \
 && /opt/vllm/bin/pip check

# FlashInfer discovers the CUDA toolkit here when a session starts.
RUN ln -s /opt/vllm/lib/python3.12/site-packages/nvidia/cu13 /usr/local/cuda

LABEL org.opencontainers.image.source="https://github.com/Lumina55-AI/noctnode-vllm"
