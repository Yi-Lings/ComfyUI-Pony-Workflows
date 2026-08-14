# 技术细节

本文记录项目当前实现的精确契约。架构决策、开发边界和扩展步骤见 [技术路线与二次开发](../TECHNICAL_ROADMAP.md)。

## 1. 仓库结构

~~~text
assets/screenshots/                  README 使用的真实插件截图
custom_nodes/custom_llm_prompt/      ComfyUI Custom LLM 节点
docs/                               用户与技术文档
integrations/sillytavern/            酒馆接入和 core patch
scripts/                             安装、启动、停止与校验
workflows/pony-v6/ui/                ComfyUI 画布 JSON
workflows/pony-v6/api/               SillyTavern API prompt graph
workflows/pony-v7/ui/                从 workflow PNG 提取的画布 JSON
workflows/pony-v7/api/               SillyTavern API prompt graph
~~~

## 2. Pony V6 UI Workflow

### 2.1 传统文生图

`Pony_V6_XL_DirectPrompt_Text2Img_WebUI_Workflow.json`：

~~~text
CheckpointLoaderSimple
  -> LoraLoader
  -> CLIPSetLastLayer
  -> Positive / Negative CLIPTextEncode
  -> KSampler
  -> VAEDecode
  -> SaveImage

EmptyLatentImage -> KSampler
~~~

用户直接编辑正向和负向提示词。该 workflow 不调用 LLM。

### 2.2 传统图生图

`Pony_V6_XL_Img2Img_LoRA_Workflow.json`：

~~~text
LoadImage
  -> ImageScaleToTotalPixels
  -> VAEEncode
  -> KSampler latent_image

CheckpointLoaderSimple
  -> LoraLoader
  -> CLIPSetLastLayer
  -> Positive / Negative CLIPTextEncode
  -> KSampler
~~~

`KSampler.denoise` 决定参考图保留程度。

### 2.3 Custom LLM 图生图

`Pony_V6_XL_Img2Img_Custom_LLM_Workflow.json`：

~~~text
Description --------------------------+
                                      |
Context ------------------------------+-> CustomLLMPromptGenerator
                                          | positive_prompt
                                          | negative_prompt
                                          | assistant_response

positive_prompt -> PreviewAny -> CLIPTextEncode
negative_prompt -> PreviewAny -> CLIPTextEncode
assistant_response -> PreviewAny
~~~

参考图链路与传统图生图相同。

### 2.4 Style Preset LLM Workflow

Smooth Anime 文生图和图生图使用两条字符串合并链：

~~~text
LLM positive + Style Preset        -> PreviewAny -> CLIPTextEncode
LLM negative + Style Exclusions    -> PreviewAny -> CLIPTextEncode
~~~

文生图使用 `EmptyLatentImage` 和 `denoise=1.0`。图生图使用 `VAEEncode`，默认 `denoise=0.55`。

## 3. Custom LLM Node

入口文件：

- `custom_nodes/custom_llm_prompt/__init__.py`
- `custom_nodes/custom_llm_prompt/custom_llm_prompt.py`

ComfyUI 注册：

~~~python
NODE_CLASS_MAPPINGS = {
    "CustomLLMPromptGenerator": CustomLLMPromptGenerator,
}
~~~

### 3.1 输入

| 字段 | 类型 | 说明 |
| --- | --- | --- |
| `description` | multiline STRING | 最新画面需求 |
| `context` | multiline STRING | 保留条件或对话上下文 |
| `api_source` | COMBO | 兼容旧 workflow widget 位置 |
| `base_url` | STRING | OpenAI-compatible 根地址 |
| `model` | STRING | 文本模型 ID |
| `temperature` | FLOAT | 默认 0.4，Smooth Anime workflow 使用 0.1 |
| `max_tokens` | INT | 默认 800 |

### 3.2 输出

| 字段 | 类型 |
| --- | --- |
| `positive_prompt` | STRING |
| `negative_prompt` | STRING |
| `assistant_response` | STRING |

### 3.3 配置优先级

endpoint 和 model：

~~~text
workflow widget 非空值
        |
        v
custom_nodes/custom_llm_prompt/config.json
~~~

API Key：

~~~text
CUSTOM_LLM_API_KEY environment variable
        |
        v
custom_nodes/custom_llm_prompt/api_key.txt
~~~

workflow 中不保存 API Key。

### 3.4 Endpoint 处理

`_chat_endpoint()` 要求：

- URL 是绝对 `http` 或 `https` URL。
- 不允许 URL 中包含用户名或密码。
- 不允许 query string 或 fragment。
- 如果 path 不以 `/chat/completions` 结尾，自动追加。

示例：

~~~text
https://api.example.com/v1
-> https://api.example.com/v1/chat/completions
~~~

### 3.5 请求

~~~json
{
  "model": "your-model-name",
  "messages": [
    {
      "role": "system",
      "content": "Pony prompt engineering contract"
    },
    {
      "role": "user",
      "content": "Conversation context and latest image request"
    }
  ],
  "temperature": 0.4,
  "max_tokens": 800,
  "stream": false
}
~~~

认证：

~~~http
Authorization: Bearer <CUSTOM_LLM_API_KEY>
~~~

### 3.6 响应

节点优先读取：

~~~text
choices[0].message.content
~~~

兼容：

- content string
- content part array
- `choices[0].text`

LLM 必须返回：

~~~json
{
  "positive_prompt": "...",
  "negative_prompt": "...",
  "assistant_response": "..."
}
~~~

解析器也兼容 `positive`、`negative` 和 `response` 别名，并会尝试去除 Markdown code fence。

## 4. Pony 提示词契约

System Prompt 要求正向提示词以以下质量标签开始：

~~~text
score_9, score_8_up, score_7_up
~~~

负向提示词以以下内容开始：

~~~text
score_4, score_3, score_2, score_1, low quality, worst quality
~~~

LLM 输出描述的是最终画面，不应输出“请修改”“把原图改成”等操作指令。是否存在参考图由用户 description/context 决定。

Style Preset 在 LLM 输出之后追加，因此 LLM 不应重复堆叠固定风格词。

## 5. Pony V7 Workflow

UI workflow 共同节点：

~~~text
UnetLoaderGGUF
CLIPLoader
T5TokenizerOptions x2
CLIPTextEncode x2
EmptyLatentImage
KSampler
VAELoader
VAEDecode
PreviewImage
~~~

Q4：

~~~text
base-v7-Q4_0.gguf
~~~

Q8：

~~~text
base-v7-Q8_0.gguf
~~~

共同 text encoder 和 VAE：

~~~text
model.fp16.safetensors
diffusion_pytorch_model.fp16.safetensors
~~~

`UnetLoaderGGUF` 由 ComfyUI-GGUF 提供，其余 `T5TokenizerOptions` 来自当前 ComfyUI core。

## 6. SillyTavern API Workflow

API workflow 是以节点 ID 为 key 的对象：

~~~json
{
  "4": {
    "class_type": "CheckpointLoaderSimple",
    "inputs": {
      "ckpt_name": "%model%"
    }
  }
}
~~~

标准占位符：

| 占位符 | 含义 |
| --- | --- |
| `%prompt%` | SillyTavern 生成的正向提示词 |
| `%negative_prompt%` | 负向提示词 |
| `%model%` | checkpoint |
| `%seed%` | Seed |
| `%steps%` | Steps |
| `%scale%` | CFG |
| `%sampler%` | Sampler |
| `%scheduler%` | Scheduler |
| `%width%` / `%height%` | 图像尺寸 |
| `%clip_skip%` | CLIP skip |

LoRA Selector workflow 增加：

| 占位符 | 含义 |
| --- | --- |
| `%comfy_lora%` | LoRA 文件名 |
| `%comfy_lora_strength_model%` | Model strength |
| `%comfy_lora_strength_clip%` | CLIP strength |

这些自定义占位符由 LoRA Selector 扩展在 workflow 物化前写入，不是 SillyTavern 上游内置占位符。

## 7. LoRA Selector

扩展仓库：

<https://github.com/Yi-Lings/sillytavern-pony-v6-lora-selector>

### 7.1 状态

~~~js
extension_settings.ponyV6LoraSelector = {
    lora: '',
    strengthModel: 0.8,
    strengthClip: 0.8,
}
~~~

强度经过 `normalizeStrength()` 限制到 `0-2`。

### 7.2 激活条件

~~~js
source === 'comfy'
comfy_type === 'standard'
comfy_workflow === 'Pony_V6_XL_LoRA_Selector_Comfy_Workflow.json'
~~~

### 7.3 Workflow 物化

扩展使用 SillyTavern endpoint：

~~~text
POST /api/sd/comfy/workflows
POST /api/sd/comfy/workflow
POST /api/sd/comfy/save-workflow
~~~

模板：

- `workflow-base.json`：不含 `LoraLoader`。
- `workflow-lora.json`：节点 11 是 `LoraLoader`。

选择 None 时使用 base 模板，不依赖零强度 LoRA 的实现差异。

### 7.4 Macro

~~~text
{{ponyV6LoraTrigger}}
~~~

macro 只在专属 workflow 激活且当前 LoRA 有官方 trigger words 时返回内容。扩展会按逗号拆分并去重 prefix，避免重复注入。

### 7.5 并发

`activationPromise` 串行化激活状态更新。

`materializePromise` 串行化 workflow 文件写入。

任一操作失败后 Promise 链会恢复，使后续操作仍可执行。

## 8. SillyTavern Custom Image API Patch

文件：

~~~text
integrations/sillytavern/patches/
  sillytavern-custom-image-api-1.18.0.patch
~~~

基线：

~~~text
SillyTavern 1.18.0
8172dcd0ee672d3cd9a5e5f7af134f91a45cd2b8
~~~

SHA-256：

~~~text
1066821FEBDC1B74A5049603CB4643688456430141AC28F142573849A334E37F
~~~

修改范围严格限制为五个文件：

- `public/scripts/extensions/stable-diffusion/index.js`
- `public/scripts/extensions/stable-diffusion/settings.html`
- `public/scripts/secrets.js`
- `src/endpoints/secrets.js`
- `src/endpoints/stable-diffusion.js`

新增能力：

- Custom Image source。
- xAI base URL/model override。
- `CUSTOM_IMAGE` secret。
- `POST /api/sd/custom/models`。
- `POST /api/sd/custom/generate`。
- `POST /api/sd/comfy/free` 代理。

Custom endpoint 接收用户配置的 base URL，服务端会把 Custom Image API Key 发送到该 URL。只能使用可信 endpoint。

## 9. 启动参数

`scripts/start-comfyui.ps1` 最终执行：

~~~text
python -B main.py
  --listen <address>
  --port <port>
  --base-directory <base>
  --reserve-vram <number>
  --preview-method <method>
~~~

V6 与 V7 可以共用 ComfyUI core，但使用不同 base directory 和端口。

推荐本地端口：

| Profile | Port |
| --- | ---: |
| Pony V7 | 8188 |
| Pony V6 | 8189 |

端口不是协议的一部分，可以由用户修改。

## 10. 校验

### 10.1 发布安全检查

~~~powershell
.\scripts\verify-release.ps1
~~~

检查：

- 禁止文件名和扩展名。
- 10 MiB 以上文件。
- JSON 解析。
- 常见 API Key 格式。
- 私人绝对路径。
- 模型、数据库、日志和 PID。

### 10.2 Workflow 检查

~~~powershell
node .\scripts\validate-workflows.mjs
~~~

UI workflow：

- link 两端节点存在。
- input link 存在。
- output link 存在。

API workflow：

- node 包含 `class_type` 与 `inputs`。
- 节点引用目标存在。

### 10.3 Patch 检查

~~~powershell
git read-tree 8172dcd0ee672d3cd9a5e5f7af134f91a45cd2b8
git apply --cached --check --whitespace=error-all <patch>
~~~

必须使用 alternate index 或独立干净工作树，不能污染用户正在运行的 SillyTavern 仓库。

### 10.4 语言检查

~~~powershell
python -m py_compile custom_nodes\custom_llm_prompt\*.py
node --check <patched-javascript-file>
~~~

PowerShell 使用 `System.Management.Automation.Language.Parser` 检查语法。

## 11. 已知限制

- 基础 img2img 不能保证精确身份保持。
- 动作和局部服装控制需要 ControlNet/OpenPose、IP-Adapter 或 inpainting。
- LoRA Selector 当前使用静态白名单，不扫描目录。
- Pony V7 当前只提供文生图基础 workflow。
- Custom LLM 依赖 provider 遵守 OpenAI-compatible Chat Completions 格式。
- SillyTavern patch 绑定固定上游 commit，升级后必须重新审查。
- ComfyUI 生成 PNG 会嵌入 prompt/workflow metadata，不能把私人输出图当作普通截图发布。
