<p align="center">
  <img src="./icon.svg" alt="vLLM" width="64" height="64">
</p>

<h1 align="center">NoctNode vLLM</h1>

<p align="center">Serve a language model on an NVIDIA GPU and query an OpenAI-compatible chat API locally inside the instance.</p>

| Environment | Details |
| --- | --- |
| Version | `0.35.0-py312-cuda13.0-r2` |
| Platform | Ubuntu 24.04 · x86-64 · GPU |
| CUDA / `nvcc` | CUDA 13.0 · NVIDIA R580+ · minimal `nvcc`/`cccl` inside `/opt/vllm` (linked at `/usr/local/cuda`, not a full system CUDA Toolkit) |
| Serving | vLLM 0.35.0 · PyTorch 2.14.0 · Python 3.12 (`/opt/vllm`) |
| Local API | `127.0.0.1:8000/v1` · Hugging Face cache in `~/.cache/huggingface` |

This image includes a minimal `nvcc` and `cccl` package inside `/opt/vllm` (symlinked at `/usr/local/cuda`) for FlashInfer JIT compilation, **not a full system CUDA Toolkit**. Model weights are not bundled; choose VRAM and disk space for your target model.

Choose a **GPU** plan. Under **Preinstalled environment**, select **vLLM** and check the version shown above. Once the instance is running, open the web terminal or connect over SSH.

## Launch a small chat model

First-time runs download public weights into `~/.cache/huggingface` on `/home/work`. Override `HF_HOME` inline only if you want a custom path.

```bash
source /opt/vllm/bin/activate
python -c 'import torch; print(torch.cuda.get_device_name(0), torch.ones(1, device="cuda").item())'
vllm serve Qwen/Qwen2.5-0.5B-Instruct \
  --host 127.0.0.1 --port 8000 --dtype half \
  --max-model-len 2048 --gpu-memory-utilization 0.7 --enforce-eager
```

The GPU check should print your GPU name and `1.0`. Wait until the server finishes loading and leave this terminal open.

## Send a test request

Open a **second terminal on the instance**. Check the model list, then send a short chat completion:

```bash
curl -fsS http://127.0.0.1:8000/v1/models
curl -fsS http://127.0.0.1:8000/v1/chat/completions \
  -H 'Content-Type: application/json' \
  -d '{
    "model": "Qwen/Qwen2.5-0.5B-Instruct",
    "messages": [{"role": "user", "content": "Give me a name for a small cat."}],
    "max_tokens": 32
  }'
```

Read the reply under `choices[0].message.content`. The example has no API authentication; keep `--host 127.0.0.1`.

## Troubleshooting

**Connection refused?** Wait for model download and engine startup in the first terminal and inspect its logs for memory or network errors.

**Need extra Python packages for a client script?** Keep `/opt/vllm` untouched and create a separate project virtual environment under `/home/work` (`python -m venv .venv && source .venv/bin/activate`).

**Out of GPU memory?** Stop other GPU jobs, reduce `--max-model-len`, or pick a smaller model. Press **Ctrl+C** in the server terminal before switching models.

> Save your work in `/home/work` and back it up outside the instance before destroying it. Closing the terminal leaves the instance running and billable.
