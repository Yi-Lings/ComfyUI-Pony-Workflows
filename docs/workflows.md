# 工作流说明

## Pony V6 UI Workflows

| 文件 | 模式 |
| --- | --- |
| `Pony_V6_XL_DirectPrompt_Text2Img_WebUI_Workflow.json` | 传统 WebUI 风格，手写正向/负向提示词，文生图 |
| `Pony_V6_XL_Img2Img_LoRA_Workflow.json` | 手写提示词、可选 LoRA，图生图 |
| `Pony_V6_XL_Img2Img_Custom_LLM_Workflow.json` | 中文/英文自然语言经 LLM 整理，图生图 |
| `Pony_V6_XL_SmoothAnime_CustomLLM_Text2Img_Workflow.json` | LLM 文生图，带可编辑 Style Preset |
| `Pony_V6_XL_SmoothAnime_CustomLLM_Workflow.json` | LLM 图生图，带可编辑 Style Preset |
| `Pony_V6_XL_SmoothAnime_CustomLLM_Workflow_base.json` | 上述 Smooth Anime 工作流的较早基础版本 |

LLM workflow 的自然语言输入可以是中文。节点会要求 LLM 输出适合 Pony V6 XL 的英文正向、负向提示词。Direct Prompt workflow 不调用翻译模型，英文自然语言或 Pony/Danbooru tags 通常更稳定。

修改画风时编辑 `Style Preset` 和 `Style Exclusions` 节点。修改 LoRA 时在 `LoraLoader` 选择文件并调节 model/CLIP strength；设为 `0` 可禁用效果。

图生图 `denoise` 建议起点：

| 目标 | 范围 |
| --- | --- |
| 尽量保留构图和身份 | `0.30-0.45` |
| 风格、服装或动作平衡修改 | `0.50-0.65` |
| 大幅重构姿势和构图 | `0.70-0.85` |

## Pony V6 API Workflows

`workflows/pony-v6/api` 使用 SillyTavern 的占位符，例如：

~~~text
%prompt%
%negative_prompt%
%model%
%seed%
%steps%
%scale%
%width%
%height%
~~~

这些 JSON 是 API format，不是 ComfyUI 画布格式。应导入 SillyTavern 的 ComfyUI Workflow Editor。

## Pony V7

- `pony-v7-simple-gguf-q4.json`：Q4 可视化 workflow。
- `pony-v7-simple-gguf-q8.json`：Q8 可视化 workflow。
- `Pony_V7_Q4_Comfy_Workflow.json`：SillyTavern API workflow。

原始本地 workflow 以 PNG 保存，并嵌入生成图像与 metadata。公开版本只提取 JSON workflow，不包含原始像素。
