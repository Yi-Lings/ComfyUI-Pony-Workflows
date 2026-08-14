# Windows 安装

## 1. 准备 ComfyUI

使用官方 ComfyUI 安装方式即可。本仓库不会复制或修改 ComfyUI 上游源码：

~~~powershell
git clone https://github.com/comfyanonymous/ComfyUI.git
~~~

Pony V7 GGUF 工作流还需要：

~~~powershell
cd <your-comfyui-directory>\custom_nodes
git clone https://github.com/city96/ComfyUI-GGUF.git
~~~

依赖安装方式以 ComfyUI 和 ComfyUI-GGUF 当前 README 为准。

## 2. 安装本仓库资产

Pony V6：

~~~powershell
.\scripts\install-assets.ps1 -Profile pony-v6 -ComfyUIBase <your-v6-base-directory>
~~~

该命令复制 V6 UI workflow 和 `custom_llm_prompt` 节点，不复制模型，也不会覆盖已有 `config.json` 或 `api_key.txt`。

Pony V7：

~~~powershell
.\scripts\install-assets.ps1 -Profile pony-v7 -ComfyUIBase <your-v7-comfyui-directory>
~~~

## 3. 启动

如果 V6 和 V7 共用一个 ComfyUI core，可以通过不同 `BaseDirectory` 和端口隔离模型、用户 workflow 与输出：

~~~powershell
# Pony V7
.\scripts\start-comfyui.ps1 -ComfyUIRoot <path-to-comfyui-core> -PythonPath <path-to-python> -BaseDirectory <your-v7-base-directory> -Port 8188

# Pony V6
.\scripts\start-comfyui.ps1 -ComfyUIRoot <path-to-comfyui-core> -PythonPath <path-to-python> -BaseDirectory <your-v6-base-directory> -Port 8189
~~~

8 GB 显存不建议同时加载 V6 和 V7。启动脚本默认使用 `--reserve-vram 1 --preview-method none`。

## 4. 停止

优先在运行 ComfyUI 的终端按 `Ctrl+C`。如果终端已丢失，可按端口停止：

~~~powershell
.\scripts\stop-comfyui.ps1 -Port 8189
~~~

脚本会要求确认，并显示将要停止的 PID。
