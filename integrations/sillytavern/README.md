# SillyTavern Integration

完整安装说明见 [SillyTavern 接入](../../docs/sillytavern.md)。

- 标准 ComfyUI 接入：使用 `workflows/*/api`，不修改 SillyTavern。
- Pony V6 LoRA Selector：<https://github.com/Yi-Lings/sillytavern-pony-v6-lora-selector>
- Custom Image API：使用 `patches/sillytavern-custom-image-api-1.18.0.patch`。

patch 以 SillyTavern 1.18.0 / commit `8172dcd0ee672d3cd9a5e5f7af134f91a45cd2b8` 为基线，并受 AGPL-3.0 约束。

发布文件校验：

~~~text
SHA256  1066821FEBDC1B74A5049603CB4643688456430141AC28F142573849A334E37F
~~~

服务端会把 Custom Image API Key 发送到用户填写的 base URL。只填写你信任的 HTTP(S) endpoint，不要使用来自角色卡、聊天消息或陌生配置文件的 URL。
