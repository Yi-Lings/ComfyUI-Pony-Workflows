# Custom LLM 配置

## 工作方式

`CustomLLMPromptGenerator` 接收：

- `description`：你的自然语言想法，可用中文或英文。
- `context`：需要保留的身份、发型、服装、构图或对话上下文。
- `base_url`：OpenAI-compatible API 根地址。
- `model`：服务商提供的模型 ID。

节点调用 `POST /chat/completions`，要求 LLM 返回：

~~~json
{
  "positive_prompt": "score_9, score_8_up, score_7_up, ...",
  "negative_prompt": "score_4, score_3, score_2, score_1, low quality, worst quality, ...",
  "assistant_response": "简短中文总结"
}
~~~

## 安装

把节点目录复制到：

~~~text
<v6-base>/custom_nodes/custom_llm_prompt/
~~~

然后重启 ComfyUI。也可以运行：

~~~powershell
.\scripts\install-assets.ps1 -Profile pony-v6 -ComfyUIBase <your-v6-base-directory>
~~~

## 配置 endpoint 和 model

在已安装节点目录中，把 `config.example.json` 复制为 `config.json`：

~~~json
{
  "base_url": "https://api.example.com/v1",
  "model": "your-model-name",
  "timeout_seconds": 90
}
~~~

节点会在 `base_url` 后自动补 `/chat/completions`；如果已经填写完整路径，则不会重复追加。

也可以用交互脚本：

~~~powershell
.\scripts\configure-custom-llm.ps1 -NodeDirectory <v6-base>\custom_nodes\custom_llm_prompt
~~~

## API Key

推荐只在启动 ComfyUI 的同一终端中设置环境变量：

~~~powershell
$env:CUSTOM_LLM_API_KEY = '<your-api-key>'
~~~

再从该终端启动 ComfyUI。节点也支持安装目录中的 `api_key.txt`，但该文件仅适合本机单用户环境。

不要把 key 写进 `base_url`、workflow widget 或 JSON workflow。ComfyUI 会持久化 widget 值。

## Grok/xAI

xAI API 提供 OpenAI-compatible 接口时，可把 `base_url` 设为：

~~~text
https://api.x.ai/v1
~~~

`model` 必须填写你的 xAI 账号当前可用的文本模型 ID。API Key 仍通过 `CUSTOM_LLM_API_KEY` 或本地 key 文件提供。模型名称和可用性会变化，应以服务商控制台为准。

## 与 SillyTavern 解耦

该节点直接从 ComfyUI 调用 LLM API，不依赖 SillyTavern，也不会读取酒馆角色卡、聊天或 secrets。SillyTavern 接入是另一条独立链路。
