# Mac 端 AI Agent 提示词：安装 SyncClipboard 客户端

将下面内容替换占位符后，直接发给 Mac 端的 AI Agent 即可：

```text
请帮我在当前这台 Mac 上安装并配置开源跨平台剪贴板同步工具 SyncClipboard，连接到同一局域网 Windows 机器上的 SyncClipboard 内置服务端，实现文字、高清截图、微信图片和任意文件的跨机复制粘贴同步。

⚠️ 严格红线：绝对不要修改或关闭当前 Mac 的任何代理/VPN/TUN/DNS 设置。

1. 先测试局域网直连 Windows 服务端（不走代理）
- 执行：
  curl -sS --noproxy '*' -u "<USER>:<PASSWORD>" "http://<WINDOWS_LAN_IP>:5033/SyncClipboard.json"
- 预期返回 HTTP 200 和 JSON。如果不通，直接汇报报错，不要碰代理。

2. 安装 SyncClipboard（与 Windows 端版本一致）
- 按芯片架构从官方 GitHub Release 下载安装到 `/Applications/SyncClipboard.app`：
  https://github.com/Jeric-X/SyncClipboard/releases/latest
  - arm64: `*macos_arm64.dmg`
  - x86_64: `*macos_x64.dmg`
- 安装后执行 `xattr -cr /Applications/SyncClipboard.app`。

3. 写入纯局域网安全配置（零代理、零自动更新）
- 在 `~/Library/Application Support/SyncClipboard/SyncClipboard.json` 写入：
  - `Account`: `AccountType = "SyncClipboard"`, `AccountId = "1"`
  - `SavedAccounts.SyncClipboard.1.RemoteURL = "http://<WINDOWS_LAN_IP>:5033/"`
  - `Proxy.Type = "None"`
  - `Program.CheckUpdateOnStartUp = false`
  - `SyncService`: 开启 Text / Image / SingleFile / MultiFile，`MaxFileByte = 104857600`，`IntervalTime = 1`
- 将配置文件权限设为 `chmod 600`，并启动 `/Applications/SyncClipboard.app`。

4. 完成后汇报
- 确认文字同步、无代理直连、未改动系统代理/VPN/DNS。
- 不要在聊天日志或报告里回显明文密码。
- 提示我：按 `Command + Shift + 5` → 选项 → 存储到「剪贴板」，即可截图后直接切回 Windows 粘贴。
```
