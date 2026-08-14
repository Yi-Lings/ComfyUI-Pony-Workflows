# 模型、目录与许可证

权重不随仓库分发。请从官方或作者页面自行下载，并在使用前检查对应许可证。

## Pony V6 XL

工作流默认 checkpoint 名称：

~~~text
pony_v6_xl.safetensors
~~~

将下载的 Pony Diffusion V6 XL checkpoint 放到：

~~~text
<v6-base>/models/checkpoints/pony_v6_xl.safetensors
~~~

来源：<https://civitai.com/models/257749/pony-diffusion-v6-xl>

V6 workflow 中的 LoRA 节点可以直接选择其他 LoRA。默认示例引用 `Smooth Anime 2 Style SDXL_LoRA_Pony Diffusion V6 XL.safetensors`，文件应放到：

~~~text
<v6-base>/models/loras/
~~~

如果没有该 LoRA，可以在 ComfyUI 中改选自己的文件，或把两个 strength 设置为 `0`。

SillyTavern LoRA Selector 支持的 27 个精确文件名与 trigger words 以独立扩展仓库为准：

<https://github.com/Yi-Lings/sillytavern-pony-v6-lora-selector>

## Pony V7

官方模型页：

<https://huggingface.co/purplesmartai/pony-v7-base>

Q4 UI/API workflow 期望：

~~~text
<v7-base>/models/unet/base-v7-Q4_0.gguf
<v7-base>/models/text_encoders/model.fp16.safetensors
<v7-base>/models/vae/diffusion_pytorch_model.fp16.safetensors
~~~

Q8 UI workflow 将 UNet 文件名改为：

~~~text
base-v7-Q8_0.gguf
~~~

V7 workflow 还需要 `ComfyUI-GGUF` 提供 `UnetLoaderGGUF`。

## 再分发边界

仓库的 MIT License 只覆盖本仓库原创代码、脚本、文档和 workflow，不自动覆盖模型或 LoRA。不要因为文件已在本机可用就假定可以上传到 GitHub Release、网盘或镜像。
