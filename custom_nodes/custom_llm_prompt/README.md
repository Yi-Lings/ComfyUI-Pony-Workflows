# Custom LLM Prompt Generator

ComfyUI 自定义节点，将中文或英文自然语言描述发送给 OpenAI-compatible `/chat/completions` API，并输出：

- `positive_prompt`
- `negative_prompt`
- `assistant_response`

安装后把 `config.example.json` 复制为 `config.json`，填写自己的 endpoint 和 model。API Key 使用 `CUSTOM_LLM_API_KEY` 环境变量或本地 `api_key.txt`，不要写入 workflow。

完整配置与请求格式见 [Custom LLM 配置](../../docs/custom-llm.md)。
