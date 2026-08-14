# AI Generation: ComfyUI Pony Workflows and SillyTavern Integration

一套可编辑、可复现的 Pony Diffusion 图像生成配置，包含 Pony V6 XL、Pony V7、中文/英文自然语言 LLM 提示词节点，以及 SillyTavern 图像生成接入。

仓库是本地 `AI_generation` 环境的净化开源版本。模型、LoRA、API Key、用户图片、生成图片、聊天记录、数据库、日志和虚拟环境均未纳入版本控制。

## 包含内容

- 6 个 Pony V6 XL ComfyUI 可视化工作流。
- 3 个 Pony V6 XL SillyTavern/ComfyUI API 工作流。
- 2 个从原始 workflow PNG 提取的 Pony V7 可视化工作流（Q4、Q8）。
- 1 个 Pony V7 Q4 SillyTavern/ComfyUI API 工作流。
- `Custom LLM Prompt Generator` 自定义节点，支持任意 OpenAI-compatible Chat Completions API。
- 参数化的 Windows 安装、启动、停止、LLM 配置与发布校验脚本。
- SillyTavern 标准 ComfyUI 接入、Pony V6 LoRA 选择器和可选 Custom Image API patch 的说明。

## 快速开始

1. 安装 [ComfyUI](https://github.com/comfyanonymous/ComfyUI)。
2. 按 [模型与许可证](docs/models-and-licenses.md) 自行下载模型并放入对应目录。
3. 安装工作流与 Custom LLM 节点：

   ~~~powershell
   .\scripts\install-assets.ps1 -Profile pony-v6 -ComfyUIBase <your-v6-base-directory>
   .\scripts\install-assets.ps1 -Profile pony-v7 -ComfyUIBase <your-v7-comfyui-directory>
   ~~~

4. 需要 LLM 提示词时，按 [Custom LLM 配置](docs/custom-llm.md) 创建本地 `config.json` 并设置 `CUSTOM_LLM_API_KEY`。
5. 打开 ComfyUI，加载 `user/default/workflows` 中的 JSON 工作流。
6. 需要酒馆接入时，继续阅读 [SillyTavern 接入](docs/sillytavern.md)。

通用启动脚本示例：

~~~powershell
.\scripts\start-comfyui.ps1 -ComfyUIRoot <path-to-comfyui-core> -PythonPath <path-to-python> -BaseDirectory <your-v6-base-directory> -Port 8189
~~~

## 工作流目录

| 目录 | 用途 |
| --- | --- |
| `workflows/pony-v6/ui` | 可在 ComfyUI 画布中编辑的 V6 工作流 |
| `workflows/pony-v6/api` | SillyTavern 使用的参数化 API workflow |
| `workflows/pony-v7/ui` | 从 workflow PNG 安全提取的 V7 JSON |
| `workflows/pony-v7/api` | SillyTavern 使用的 V7 Q4 API workflow |
| `custom_nodes/custom_llm_prompt` | 自然语言转 Pony 正向/负向提示词节点 |
| `integrations/sillytavern` | 酒馆安装说明和可选 patch |

各工作流的模式、节点和依赖见 [工作流说明](docs/workflows.md)。

## 安全边界

- 不要把 API Key 写进 workflow 节点。ComfyUI 会把 widget 值写入 workflow、执行历史和生成 PNG metadata。
- `config.json`、`api_key.txt`、`.env`、`input/`、`output/`、`user/`、模型文件和数据库已被 `.gitignore` 排除。
- 发布前运行：

  ~~~powershell
  .\scripts\verify-release.ps1
  ~~~

## 许可

本仓库原创代码、脚本、文档和 workflow 采用 [MIT License](LICENSE)。

SillyTavern patch 基于 AGPL-3.0 项目生成，patch 目录按 AGPL-3.0 条款分发。ComfyUI、Pony 模型、LoRA 和第三方服务不受本仓库 MIT License 授权，详情见 [第三方声明](THIRD_PARTY_NOTICES.md)。
