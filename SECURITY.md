# Security

## API Keys

优先通过进程环境变量提供密钥：

~~~powershell
$env:CUSTOM_LLM_API_KEY = '<your-api-key>'
~~~

也可以使用节点目录中的本地 `api_key.txt`，但该文件不得提交。不要把密钥填入 ComfyUI workflow widget、SillyTavern 聊天、截图或生成提示词中。

如果密钥曾进入 Git 历史、workflow PNG 或公开日志，应立即在服务商后台撤销并重新签发。仅删除最新提交中的文件不足以清除历史。

## Before Publishing

运行：

~~~powershell
.\scripts\verify-release.ps1
git status --short
git diff --cached
~~~

确认没有模型、输入输出图片、SillyTavern 用户数据、数据库、日志或真实本机路径。
