<p align="center">
  <img src="./icon.svg" alt="vLLM" width="64" height="64">
</p>

<h1 align="center">NoctNode vLLM</h1>

<p align="center">用一张 NVIDIA 显卡运行语言模型，在实例内通过兼容 OpenAI 的接口发送对话请求。</p>

| 环境 | 说明 |
| --- | --- |
| 镜像版本 | `0.35.0-py312-cuda13.0-r2` |
| 运行平台 | Ubuntu 24.04 · x86-64 · GPU |
| CUDA / `nvcc` | CUDA 13.0 · NVIDIA R580+ · 仅在 `/opt/vllm` 内装有精简 `nvcc`/`cccl`（软链至 `/usr/local/cuda`，**非完整系统 CUDA Toolkit**） |
| 推理服务 | vLLM 0.35.0 · PyTorch 2.14.0 · Python 3.12（`/opt/vllm`） |
| 默认配置 | 本机接口 `127.0.0.1:8000/v1` · 权重缓存 `~/.cache/huggingface` |

镜像为 FlashInfer 编译仅内置了精简版 `nvcc`/`cccl`（位于 `/usr/local/cuda/bin/nvcc`），**不含完整系统 CUDA Toolkit**，也不含模型权重；请按目标模型大小预留显存与数据盘空间。

创建实例时选择 **GPU** 套餐，在「预装环境与应用」中选择 **vLLM**，核对上表中的版本。实例运行后，打开网页终端或通过 SSH 登录。

## 启动小型对话模型

首次运行会从 Hugging Face 将公开权重下载到数据盘上的 `~/.cache/huggingface`。仅在需要自定义目录时才在命令前覆盖 `HF_HOME`。

```bash
source /opt/vllm/bin/activate
python -c 'import torch; print(torch.cuda.get_device_name(0), torch.ones(1, device="cuda").item())'
vllm serve Qwen/Qwen2.5-0.5B-Instruct \
  --host 127.0.0.1 --port 8000 --dtype half \
  --max-model-len 2048 --gpu-memory-utilization 0.7 --enforce-eager
```

GPU 检查应打印设备名和 `1.0`。等待模型加载完成后保持该终端运行。

## 发送一次请求

在**实例中另开一个终端**。第一条命令检查服务是否就绪，第二条发送对话请求：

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

返回结果中的 `choices[0].message.content` 是模型回答。示例未启用认证，请保持服务仅监听 `127.0.0.1`。

## 常见问题

**连接被拒绝？** 先等第一个终端完成权重下载与服务启动，留意日志中的下载或显存报错。

**客户端脚本需要额外 Python 依赖？** 保持 `/opt/vllm` 不变，在 `/home/work` 下的项目目录另建虚拟环境（`python -m venv .venv && source .venv/bin/activate`）安装依赖。

**显存不足？** 先停止其他占用 GPU 的任务，减小 `--max-model-len` 或换用更小模型。切换模型前先按 **Ctrl+C** 结束当前服务。

> 请将文件保存在 `/home/work`，销毁实例前先备份到实例外。关闭终端后，运行中的实例仍会计费。
