# Third-Party Notices

## ComfyUI

本仓库不包含 ComfyUI 本体。ComfyUI 的源码和许可由其上游项目负责：

- <https://github.com/comfyanonymous/ComfyUI>

## SillyTavern

`integrations/sillytavern/patches` 中的 patch 以 SillyTavern 1.18.0 源码为基础，目标提交为：

~~~text
8172dcd0ee672d3cd9a5e5f7af134f91a45cd2b8
~~~

SillyTavern 采用 GNU Affero General Public License v3.0。patch 中源自或修改 SillyTavern 的内容按 AGPL-3.0 分发：

- <https://github.com/SillyTavern/SillyTavern>
- <https://www.gnu.org/licenses/agpl-3.0.html>

## Pony Models and LoRAs

本仓库不包含 checkpoint、GGUF、VAE、text encoder 或 LoRA 权重，也不授予这些权重的再分发权。下载和使用前应分别检查模型页的许可证与使用条件：

- Pony Diffusion V6 XL: <https://civitai.com/models/257749/pony-diffusion-v6-xl>
- Pony V7 Base: <https://huggingface.co/purplesmartai/pony-v7-base>
- Styles for Pony Diffusion V6 XL: <https://civitai.com/models/264290/not-artists-styles-for-pony-diffusion-v6-xl?modelVersionId=882225>

## API Providers

Custom LLM 节点只实现 OpenAI-compatible HTTP 协议，不包含或转售任何 API 服务。使用者应自行取得 API 凭据，并遵守所选服务商条款。
