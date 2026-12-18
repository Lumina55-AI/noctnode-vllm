<p align="center">
  <img src="./icon.svg" alt="vLLM" width="64" height="64">
</p>

<h1 align="center">NoctNode vLLM</h1>

<p align="center">用一张 NVIDIA 显卡运行语言模型，在实例内通过兼容 OpenAI 的接口发送对话请求。</p>

| 环境 | 说明 |
| --- | --- |
| 镜像版本 | `0.35.0-py312-cuda13.0-r1` |
| 运行平台 | Ubuntu 24.04 · x86-64 · GPU |
| GPU 环境 | CUDA 13.0 · NVIDIA R580+ |
| 推理服务 | vLLM 0.35.0 · Python 3.12 |
| 框架 | PyTorch 2.14.0 |
| 本机接口 | `127.0.0.1:8000/v1` |

创建实例时选择 **GPU** 套餐，在「预装环境与应用」中选择 **vLLM**，核对上表中的版本。实例运行后，打开网页终端或通过 SSH 登录。

## 启动小型对话模型

镜像不含权重，首次运行会从 Hugging Face 将示例模型下载到数据盘。请先确认模型许可，并为权重和上下文预留足够显存。

```bash
source /opt/vllm/bin/activate
export HF_HOME=/home/work/huggingface
python -c 'import torch; print(torch.cuda.get_device_name(0), torch.ones(1, device="cuda").item())'
vllm serve Qwen/Qwen2.5-0.5B-Instruct \
  --host 127.0.0.1 --port 8000 --dtype half \
  --max-model-len 2048 --gpu-memory-utilization 0.7 --enforce-eager
```

GPU 检查应打印设备名和 `1.0`。等待模型加载完成，保持这个终端打开。

## 发送一次请求

在**实例中另开一个终端**。第一条命令检查服务是否可用，第二条发送一条简短消息。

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

返回结果中的 `choices[0].message.content` 是回答内容。示例没有设置接口认证，请保持服务仅监听本机。

## 常见问题

**连接被拒绝？** 先等服务完成启动。查看第一个终端，确认下载是否成功、是否出现显存错误。

**显存不足？** 先停止其他占用 GPU 的任务，减小 `--max-model-len` 或换用更小的模型。部署更大的模型时，分别估算权重和缓存占用。换模型前用 **Ctrl+C** 结束服务。

> 请将文件保存在 `/home/work`，销毁实例前先备份到实例外。关闭终端后，运行中的实例仍会计费。
