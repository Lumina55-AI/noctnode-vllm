<p align="center">
  <img src="./icon.svg" alt="vLLM" width="64" height="64">
</p>

<h1 align="center">NoctNode vLLM</h1>

<p align="center">Serve a language model on one NVIDIA GPU and send chat requests to its local OpenAI-compatible API.</p>

| Environment | Details |
| --- | --- |
| Version | `0.35.0-py312-cuda13.0-r1` |
| Platform | Ubuntu 24.04 · x86-64 · GPU |
| GPU runtime | CUDA 13.0 · NVIDIA R580+ |
| Server | vLLM 0.35.0 · Python 3.12 |
| Runtime | PyTorch 2.14.0 |
| API | `127.0.0.1:8000/v1` |

Choose a **GPU** plan. Under **Preinstalled environment**, select **vLLM** and check the version above. Open the web terminal or connect over SSH when the instance is running.

## Serve a small chat model

No weights are bundled. The first run downloads the example model from Hugging Face to your data disk. Check the license and make sure the model and its context fit the selected GPU.

```bash
source /opt/vllm/bin/activate
export HF_HOME=/home/work/huggingface
python -c 'import torch; print(torch.cuda.get_device_name(0), torch.ones(1, device="cuda").item())'
vllm serve Qwen/Qwen2.5-0.5B-Instruct \
  --host 127.0.0.1 --port 8000 --dtype half \
  --max-model-len 2048 --gpu-memory-utilization 0.7 --enforce-eager
```

The GPU check prints the device name and `1.0`. Wait for the server to finish loading. Keep this terminal open.

## Send a request

Open a **second terminal on the instance**. The first command checks readiness. The second requests a short reply.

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

Look for `choices[0].message.content` in the response. Keep the endpoint local. This example has no API authentication.

## Troubleshooting

**Connection refused?** Wait for startup to finish. Check the first terminal for a model download or memory error.

**Out of memory?** Stop other GPU jobs, reduce `--max-model-len` or use a smaller model. For larger models, estimate weight and cache memory separately. Stop the server with **Ctrl+C** before loading a different model.

> Keep your files in `/home/work` and back them up outside the instance before destroying it. Closing a terminal does not stop billing for a running instance.
