# SillyTavern 接入

本仓库提供三条彼此独立的接入方式。

## 1. SillyTavern 调用 ComfyUI

这是默认方案，不需要修改 SillyTavern 源码。

1. 启动 ComfyUI，例如 V6 `http://127.0.0.1:8189` 或 V7 `http://127.0.0.1:8188`。
2. 打开 SillyTavern 的 `Extensions -> Image Generation`。
3. Source 选择 `ComfyUI`，类型选择 `Standard`。
4. 填写 ComfyUI URL 和 checkpoint。
5. 在 `ComfyUI Workflow` 中新建 workflow，打开编辑器。
6. 粘贴 `workflows/pony-v6/api` 或 `workflows/pony-v7/api` 下对应 JSON。
7. 保存并选择该 workflow，再生成测试图片。

API workflow 使用 `%prompt%` 等 SillyTavern 占位符；不要把 ComfyUI 画布 JSON 直接粘贴到这里。

## 2. Pony V6 LoRA Selector

已经发布的独立 SillyTavern 扩展：

<https://github.com/Yi-Lings/sillytavern-pony-v6-lora-selector>

在 SillyTavern 的扩展安装界面粘贴该 URL。扩展会注册专用 API workflow，并在 Image Generation 面板中增加 LoRA、model strength、CLIP strength 和官方 trigger words 控件。

该扩展只负责 SillyTavern 到 ComfyUI 的 LoRA 参数，不读取本仓库的 Custom LLM API Key。

## 3. Custom OpenAI-Compatible Image API Patch

`integrations/sillytavern/patches` 提供一个可选 patch，用于给 SillyTavern 1.18.0 增加自定义 OpenAI-compatible image endpoint、model 和独立 secret。它适合直接调用支持 image generation 的远程服务，与 ComfyUI workflow 和 LoRA Selector 无关。

patch 只针对以下 SillyTavern 提交验证：

~~~text
8172dcd0ee672d3cd9a5e5f7af134f91a45cd2b8
~~~

在干净的 SillyTavern 工作树中：

~~~powershell
git switch --detach 8172dcd0ee672d3cd9a5e5f7af134f91a45cd2b8
git apply --check --whitespace=error-all <path-to-this-repo>\integrations\sillytavern\patches\sillytavern-custom-image-api-1.18.0.patch
git apply --whitespace=error-all <path-to-this-repo>\integrations\sillytavern\patches\sillytavern-custom-image-api-1.18.0.patch
npm install
npm run lint
npm start
~~~

不要在含有未提交改动的 SillyTavern 目录中直接应用。升级 SillyTavern 后应重新审查 patch，而不是强制应用。

## 数据边界

不要把以下内容复制到开源仓库：

- `SillyTavern/data/`
- `SillyTavern/secrets.json`
- 角色卡、聊天、用户设置和备份
- 日志、PID、生成图片
