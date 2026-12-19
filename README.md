# ComfyUI Pony Workflows

用 ComfyUI 和 Pony 模型生成动漫图片的一套完整工作流。你可以直接说中文描述想要的画面，也可以像传统 WebUI 一样自己写提示词，还能在 SillyTavern（酒馆）里选择 LoRA 后直接出图。

> 普通用户从本页开始即可。开发者和维护者请阅读 [技术路线与二次开发](TECHNICAL_ROADMAP.md)；节点、API、占位符和 patch 的精确实现见 [技术细节](docs/TECHNICAL_DETAILS.md)。

## 第一次出图：只用 Pony V6 XL

1. 通过 [Code → Download ZIP](https://github.com/Yi-Lings/ComfyUI-Pony-Workflows/archive/refs/heads/main.zip) 解压源码，进入包含 `scripts` 的目录。准备 ComfyUI，并按[模型清单](docs/models-and-licenses.md)放好 V6 XL 权重。
2. 打开 ComfyUI，把 [直接提示词工作流](workflows/pony-v6/ui/Pony_V6_XL_DirectPrompt_Text2Img_WebUI_Workflow.json) 从本地拖入画布。若提示缺少节点，先按 [Windows 安装说明](docs/installation-windows.md)补齐依赖。
3. 选择本机的 checkpoint。模板的 LoRA 加载器默认启用，请选中已安装的 Smooth Anime 2 Style 权重；只用基础模型时，可先将该节点设为旁路（Bypass）。在正向提示词框试填 `a small blue house, pine trees, sunrise`，运行队列。看到输出图后，再按需要尝试图生图或 LLM。此路径无需配置语言模型密钥或安装酒馆。

[酒馆 LoRA 选择器](https://github.com/Yi-Lings/sillytavern-pony-v6-lora-selector) 只用于其专属 V6 工作流。V7 使用下方独立模板。

## 这套项目能做什么

- **中文自然语言生图**：输入“一个白发剑士站在雨后的城市天台”，LLM 会整理成 Pony 能理解的正向和负向提示词。
- **文生图与图生图**：既能从零生成，也能上传参考图后修改动作、服装、场景和画风。
- **传统提示词模式**：不想接 LLM 时，可以像 WebUI 一样手写正向提示词、负向提示词、Seed、Steps 和 CFG。
- **画风可保存、可修改**：Style Preset 独立于人物描述，换动作时不必重新写整套画风。
- **LoRA 可选择**：在 ComfyUI 中直接换 LoRA，也可以在 SillyTavern 里用插件选择 LoRA 和强度。
- **支持 Pony V6 XL 与 Pony V7**：V6 提供完整的 LLM、传统文生图和图生图工作流；V7 提供 Q4/Q8 文生图工作流。
- **API 与酒馆解耦**：Custom LLM 直接接 OpenAI-compatible API，不依赖 SillyTavern。酒馆接入是另一条独立链路。

## 实际界面

下面不是示意图，而是正在 SillyTavern 中运行的真实 Pony V6 LoRA Selector 插件。

选择 Smooth Anime，并分别设置 Model 与 CLIP 强度：

![SillyTavern 中真实运行的 Smooth Anime LoRA 选择器](assets/screenshots/selector-smooth-anime.png)

选择需要 trigger words 的 LoRA 时，插件会显示并注入来源页面公布的官方触发词：

![Sketch Illustration LoRA 与官方 trigger words](assets/screenshots/selector-sketch-trigger.png)

插件会自动注册自己的 ComfyUI API workflow，用户只需在酒馆里选中它：

![SillyTavern 中已选中的 Pony V6 LoRA workflow](assets/screenshots/workflow-template-selected.png)

## 它怎么工作

~~~mermaid
flowchart LR
    A["你输入中文或英文想法"] --> B["Custom LLM 整理提示词"]
    B --> C["Pony 正向提示词"]
    B --> D["Pony 负向提示词"]
    C --> E["ComfyUI 工作流"]
    D --> E
    F["Style Preset / LoRA"] --> E
    G["参考图（可选）"] --> E
    E --> H["生成新图片"]
~~~

在 SillyTavern 中使用时：

~~~mermaid
flowchart LR
    A["酒馆中的角色与对话"] --> B["Image Generation"]
    C["LoRA Selector"] --> B
    B --> D["参数化 ComfyUI API workflow"]
    D --> E["Pony V6 / V7"]
    E --> F["图片返回酒馆"]
~~~

## 选择适合你的模式

| 你的需求 | 推荐工作流 |
| --- | --- |
| 我只想像传统 WebUI 一样写提示词 | `Pony_V6_XL_DirectPrompt_Text2Img_WebUI_Workflow.json` |
| 我想上传图片后自己写提示词修改 | `Pony_V6_XL_Img2Img_LoRA_Workflow.json` |
| 我想用中文告诉 LLM 怎么修改图片 | `Pony_V6_XL_Img2Img_Custom_LLM_Workflow.json` |
| 我想用中文从零生成图片 | `Pony_V6_XL_SmoothAnime_CustomLLM_Text2Img_Workflow.json` |
| 我想保留 Smooth Anime 画风做图生图 | `Pony_V6_XL_SmoothAnime_CustomLLM_Workflow.json` |
| 我想使用 Pony V7 Q4/Q8 | `workflows/pony-v7/ui` 下对应 JSON |
| 我想让 SillyTavern 调用 ComfyUI | `workflows/pony-v6/api` 或 `workflows/pony-v7/api` |

完整节点和参数说明见 [工作流说明](docs/workflows.md)。

## 快速开始

### 1. 准备 ComfyUI 和模型

先安装 [ComfyUI](https://github.com/comfyanonymous/ComfyUI)，再按 [模型与许可证](docs/models-and-licenses.md) 下载 Pony V6 XL 或 Pony V7。

模型文件获取：[迅雷云盘](https://pan.xunlei.com/s/VP--1bhNcvqiuxoUIlQWWD5EA1?pwd=rruf)（提取码：`rruf`）。下载后请按 [模型与许可证](docs/models-and-licenses.md) 中的目录说明放置文件，并自行核对各模型与 LoRA 的许可证和使用条件。

模型权重不在本仓库中。这样既避免几十 GB 的无效下载，也避免未经授权重新分发模型和 LoRA。

### 2. 安装工作流

Pony V6：

~~~powershell
.\scripts\install-assets.ps1 -Profile pony-v6 -ComfyUIBase <your-v6-base-directory>
~~~

Pony V7：

~~~powershell
.\scripts\install-assets.ps1 -Profile pony-v7 -ComfyUIBase <your-v7-comfyui-directory>
~~~

详细步骤见 [Windows 安装](docs/installation-windows.md)。

### 3. 使用中文自然语言

需要 LLM 自动整理提示词时，配置你自己的 OpenAI-compatible API：

~~~powershell
$env:CUSTOM_LLM_API_KEY = '<your-api-key>'
~~~

endpoint、model 和 Grok/xAI 的配置方式见 [Custom LLM 配置](docs/custom-llm.md)。API URL 和 API Key 都由用户自己填写，工作流不会绑定作者的账号。

### 4. 接入 SillyTavern

普通用户推荐使用 SillyTavern 自带的 Image Generation + ComfyUI：

1. 启动 ComfyUI。
2. 在 SillyTavern 打开 `Extensions -> Image Generation`。
3. Source 选择 `ComfyUI`，类型选择 `Standard`。
4. 填写 ComfyUI 地址。
5. 把本仓库的 API workflow 粘贴进 ComfyUI Workflow Editor。

需要在酒馆界面直接选择 LoRA 时，安装独立扩展：

<https://github.com/Yi-Lings/sillytavern-pony-v6-lora-selector>

完整接入步骤见 [SillyTavern 接入](docs/sillytavern.md)。

## 项目里有什么

| 目录 | 内容 |
| --- | --- |
| `workflows/pony-v6/ui` | Pony V6 可视化工作流 |
| `workflows/pony-v6/api` | SillyTavern 调用 V6 的 API workflow |
| `workflows/pony-v7/ui` | Pony V7 Q4/Q8 可视化工作流 |
| `workflows/pony-v7/api` | SillyTavern 调用 V7 的 API workflow |
| `custom_nodes/custom_llm_prompt` | 中文/英文自然语言转 Pony 提示词节点 |
| `integrations/sillytavern` | 酒馆扩展、接入说明和可选 patch |
| `scripts` | 安装、启动、停止和安全检查脚本 |
| `docs` | 安装、模型、工作流与技术文档 |

## 面向开发者

准备增加 LoRA、修改 workflow、接入新的 LLM/Image API、维护 SillyTavern patch 或发布自己的版本前，请先阅读：

- [技术路线与二次开发](TECHNICAL_ROADMAP.md)
- [技术细节](docs/TECHNICAL_DETAILS.md)

这两份文档说明了组件边界、数据流、节点契约、SillyTavern workflow 物化、macro、并发处理、兼容基线和回归检查。不要直接把本机的 `user/`、`data/`、模型或密钥目录复制进仓库。

## 隐私与安全

仓库不包含：

- API Key、token 或私人 endpoint 配置
- Pony checkpoint、GGUF、VAE、text encoder 或 LoRA 权重
- 输入图片、生成图片及其 prompt/workflow metadata
- SillyTavern 角色卡、聊天记录、用户设置和数据库
- ComfyUI 数据库、日志、PID 和虚拟环境

发布或提交修改前运行：

~~~powershell
.\scripts\verify-release.ps1
node .\scripts\validate-workflows.mjs
~~~

## 许可

本仓库原创代码、脚本、文档和 workflow 采用 [MIT License](LICENSE)。

SillyTavern patch 基于 AGPL-3.0 项目生成，并在 patch 目录附带 AGPL-3.0 License。ComfyUI、Pony 模型、LoRA 和第三方 API 服务有各自的许可证与使用条件，详见 [第三方声明](THIRD_PARTY_NOTICES.md)。
