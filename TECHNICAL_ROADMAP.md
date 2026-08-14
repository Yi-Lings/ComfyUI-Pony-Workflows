# 技术路线与二次开发

本文面向维护者、插件作者和希望二次开发本项目的用户。普通用户请阅读 [README](README.md)。

精确的节点链路、HTTP 请求、配置字段、SillyTavern endpoint 和验证命令见 [技术细节](docs/TECHNICAL_DETAILS.md)。

## 1. 项目目标

项目解决的是一条完整而可拆分的动漫图像生成链路：

~~~text
自然语言或手写提示词
        |
        v
Pony V6 / Pony V7 ComfyUI workflow
        |
        +-- 可选 Custom LLM 提示词整理
        +-- 可选 Style Preset
        +-- 可选 LoRA
        +-- 可选参考图
        |
        v
ComfyUI 本地生成或 SillyTavern 调用
~~~

核心目标：

- 普通用户可以用中文描述最终画面，不必先学习复杂的 Pony tags。
- 熟悉 WebUI 的用户仍可直接控制正向词、负向词和采样参数。
- ComfyUI、Custom LLM 和 SillyTavern 互相解耦，可以单独使用。
- workflow 保持可编辑，不把用户锁定在黑盒程序中。
- 模型、LoRA、API Key 和私人数据始终留在用户本机。

## 2. 明确边界

本仓库负责：

- ComfyUI UI workflow。
- SillyTavern 使用的 ComfyUI API workflow。
- `CustomLLMPromptGenerator` 自定义节点。
- 安装、启动、校验脚本。
- SillyTavern 接入文档和经过拆分的可选 patch。
- 与独立 LoRA Selector 扩展的集成约定。

本仓库不负责：

- 下载或重新分发模型、LoRA。
- 托管用户 API Key。
- 保存角色卡、聊天、输入图或生成图。
- 修改 Pony 模型的安全策略。
- 保证图生图精确保持人物身份或局部结构。
- 把 SillyTavern、ComfyUI 上游源码复制进本仓库。

## 3. 总体架构

~~~mermaid
flowchart TB
    U["User Input"] --> M{"Prompt Mode"}
    M -->|Manual| P["Positive / Negative Prompt"]
    M -->|Natural Language| L["Custom LLM Node"]
    L --> P
    S["Style Preset"] --> C["CLIP Conditioning"]
    R["LoRA Loader"] --> C
    P --> C
    I["Optional Source Image"] --> V["VAE Encode / Empty Latent"]
    C --> K["KSampler"]
    V --> K
    K --> O["VAE Decode / Save Image"]

    ST["SillyTavern"] --> AW["API Workflow with Placeholders"]
    LS["LoRA Selector Extension"] --> AW
    AW --> K
~~~

架构分为五层：

| 层 | 职责 |
| --- | --- |
| Workflow | 定义模型、提示词、latent、采样和保存链路 |
| Prompt | 手写提示词或调用 LLM 转换自然语言 |
| Style | Style Preset、LoRA 和 trigger words |
| Integration | SillyTavern 内置 ComfyUI 适配器与可选扩展 |
| Runtime | ComfyUI、Python、模型目录、端口和用户数据 |

各层只通过明确的字符串、workflow JSON 或 HTTP API 连接。

## 4. 当前稳定技术路线

### 4.1 ComfyUI UI Workflow

UI workflow 使用 ComfyUI 画布 JSON，必须保留：

- `nodes`
- `links`
- 每个节点的 `inputs` 与 `outputs` link 引用
- `widgets_values`
- workflow UUID、group 和画布位置

修改节点时必须同步顶层 link、输入 link 和输出 link。只修改其中一处会产生可以打开但无法正确执行的损坏 workflow。

### 4.2 ComfyUI API Workflow

SillyTavern 使用的是 API prompt graph，不是画布 JSON。它使用 `%prompt%`、`%negative_prompt%`、`%model%` 等占位符。

API workflow 的职责只限于：

- 加载模型。
- 接收 SillyTavern 替换后的参数。
- 编码正负提示词。
- 采样和保存图像。

不要在 API workflow 中写用户真实 endpoint、API Key、角色名或固定私人提示词。

### 4.3 Custom LLM Prompt Node

`CustomLLMPromptGenerator` 直接调用 OpenAI-compatible Chat Completions API。

设计约束：

- 用户输入可以是中文或英文。
- LLM 输出必须是结构化 JSON。
- 正向提示词、负向提示词和中文摘要分别输出。
- API Key 只从环境变量或本地 key 文件读取。
- workflow widget 只保存 endpoint 和 model，可留空并使用本地 `config.json`。
- 节点不读取 SillyTavern 对话和角色数据。

### 4.4 Style Preset

Style Preset 作为独立字符串追加到 LLM 正向提示词，Style Exclusions 追加到负向提示词。

这样做的原因：

- 人物动作和场景改变时，画风可以保持稳定。
- 用户可以在不改 System Prompt 的情况下更换风格。
- LLM 不必重复生成一长串固定风格词。
- workflow 可以把风格视为可编辑配置，而不是隐藏规则。

### 4.5 SillyTavern

普通接入优先使用 SillyTavern 自带的 Image Generation / ComfyUI Standard 适配器。

LoRA 选择由独立扩展处理：

<https://github.com/Yi-Lings/sillytavern-pony-v6-lora-selector>

Custom Image API patch 只用于 SillyTavern 原生界面没有覆盖的 OpenAI-compatible image provider。它不是正常使用 ComfyUI 的必需项。

## 5. 二次开发入口

### 5.1 添加新的 UI Workflow

1. 在 ComfyUI 中复制一份已经验证可用的 workflow。
2. 修改节点、默认参数和画布布局。
3. 删除真实输入图片名、私人 prompt、endpoint 和 model 默认值。
4. 保存为 JSON，不发布带生成像素的 workflow PNG。
5. 放入对应的 `workflows/<profile>/ui`。
6. 运行 workflow validator。
7. 在 README 与 `docs/workflows.md` 中补充用途。

### 5.2 添加新的 API Workflow

1. 在 ComfyUI 开启 Dev Mode。
2. 导出 API Format。
3. 将用户可调参数替换为 SillyTavern 占位符。
4. 确认所有节点引用存在。
5. 在 SillyTavern Workflow Editor 中实际保存并运行。
6. 不要把 UI workflow JSON 当作 API workflow。

### 5.3 添加新的 LoRA

LoRA Selector 使用静态白名单，而不是扫描用户目录。

新增条目时必须记录：

~~~js
{
  file: 'Exact ComfyUI File Name.safetensors',
  name: 'Short Display Name',
  triggerWords: 'official, trained, words,'
}
~~~

约束：

- `file` 必须与 ComfyUI 返回的文件名完全一致。
- `triggerWords` 只使用来源页面公布的官方 trainedWords。
- 官方 trigger words 为空时保持空字符串。
- 不提交模型文件、下载后的 hash 清单或本机绝对路径。
- 同步修改扩展 README、支持清单和回归测试。

### 5.4 添加新的 LLM Provider

优先保持 OpenAI-compatible 协议，不为单个服务商新增节点类型。

提供方必须支持：

~~~text
POST <base_url>/chat/completions
Authorization: Bearer <key>
Content-Type: application/json
~~~

如果响应格式与 OpenAI Chat Completions 不兼容，应增加一个独立 adapter，而不是在主解析函数中堆叠服务商特例。

### 5.5 添加新的 Image API Provider

优先评估 SillyTavern 是否已经原生支持。只有缺少必要功能时才维护 core patch。

新增 provider 时至少检查：

- API Key 存入 SillyTavern secrets。
- endpoint 只接受可信 HTTP(S) URL。
- 日志不打印 prompt、key 或完整响应。
- 服务端错误信息不泄露凭据。
- model 列表加载失败时不阻断其他 source。
- patch 能应用到明确的 SillyTavern commit。

## 6. LoRA Selector 技术路线

独立扩展的激活条件是：

~~~text
source         == comfy
comfy_type     == standard
comfy_workflow == Pony_V6_XL_LoRA_Selector_Comfy_Workflow.json
~~~

扩展初始化时检查专属 workflow 是否存在。如果不存在，使用内置模板通过 SillyTavern workflow API 创建。

选择 LoRA 后，扩展物化一份包含 `LoraLoader` 的 workflow；选择 None 时物化真正不含 `LoraLoader` 的基础 workflow。

trigger words 通过 `{{ponyV6LoraTrigger}}` macro 注入 `sd.prompt_prefix`。扩展只管理自己的 macro，不改写角色卡、latest message、常见正负词或用户原有 prefix。

并发控制使用两条串行 Promise 链：

- activation queue：处理 source、workflow 和 URL 切换。
- materialization queue：处理 workflow 文件写入。

快速连续点击时，新操作不会被旧请求反向覆盖。

## 7. 版本与兼容策略

当前兼容基线：

| 组件 | 基线 |
| --- | --- |
| SillyTavern | 1.18.0 |
| SillyTavern patch commit | `8172dcd0ee672d3cd9a5e5f7af134f91a45cd2b8` |
| ComfyUI | 支持当前 workflow 节点 schema 的版本 |
| Pony V6 | SDXL checkpoint workflow |
| Pony V7 | AuraFlow/GGUF workflow |
| ComfyUI-GGUF | 提供 `UnetLoaderGGUF` |

上游更新后不要直接强制应用旧 patch。应在新的干净基线重新生成 patch，并执行完整回归。

## 8. 路线图

### 已完成

- Pony V6 传统文生图、图生图、Custom LLM 文生图和图生图。
- 可编辑 Style Preset。
- Pony V6 LoRA Selector。
- Pony V7 Q4/Q8 UI workflow。
- SillyTavern V6/V7 API workflow。
- Custom OpenAI-compatible Image API patch。
- 隐私净化、workflow validator 和发布检查。

### 下一阶段

- 增加机器可读的 workflow manifest，记录依赖节点、模型文件名和推荐参数。
- 为安装脚本增加 dry-run 输出和更明确的版本诊断。
- 为 Custom LLM 节点增加可测试的 provider adapter 边界。
- 把 SillyTavern patch 的回归验证自动化到固定上游 commit。
- 补充真实 ComfyUI workflow 页面截图，但不发布带私人 metadata 的生成图。

### 可选扩展方向

- ControlNet/OpenPose 动作控制。
- Inpainting 局部服装与细节修改。
- IP-Adapter 或参考图身份保持。
- 多 Style Preset 管理。
- Pony V7 LoRA 与图生图支持。

这些方向必须以独立 workflow 或明确节点扩展实现，不应把所有功能塞入单一大型 workflow。

## 9. 发布原则

每次发布必须满足：

- 只从白名单目录构建仓库。
- 所有 JSON 可解析。
- UI workflow 节点与 link 完整。
- patch 能在固定基线应用。
- Python、PowerShell 和 JavaScript 语法检查通过。
- 不存在模型、LoRA、数据库、日志、用户目录、图片 metadata 或密钥。
- 文档说明第三方许可证和模型下载边界。

运行：

~~~powershell
.\scripts\verify-release.ps1
node .\scripts\validate-workflows.mjs
git diff --check
~~~

## 10. 设计原则

- 保持组件解耦。
- 保持 workflow 可编辑。
- 默认不保存秘密。
- 用结构化 JSON 代替自由文本协议。
- 用经过验证的上游 API 代替复制内部实现。
- 一个 workflow 解决一个清楚场景。
- 先保证基础链路稳定，再增加 ControlNet、身份保持或局部重绘。
