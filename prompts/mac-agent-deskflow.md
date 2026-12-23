# Mac 端 AI Agent 提示词：安装 Deskflow 客户端

将下面内容替换占位符后，直接发给 Mac 端的 AI Agent 即可：

```text
请帮我在当前这台 Mac 上安装并配置开源键鼠共享工具 Deskflow，作为客户端（Client）连接到我的 Windows 服务端。

⚠️ 严格红线：绝对不要修改或关闭当前 Mac 的任何代理/VPN/TUN/DNS 设置。

1. 检查环境与网络连通性
- 检查本机芯片架构（uname -m）和当前局域网 IP。
- Windows 服务端信息：IP 为 `<WINDOWS_LAN_IP>`，端口默认 `24800`，已开启 TLS。
- 用 `nc -zv -G 3 <WINDOWS_LAN_IP> 24800` 测试能否连通；如果不通，先汇报网络状态，不要碰代理。

2. 安装 Deskflow（与 Windows 端主版本保持一致）
- 按芯片架构从官方 GitHub Release 下载安装到 `/Applications/Deskflow.app`：
  https://github.com/deskflow/deskflow/releases/latest
  - arm64 (Apple Silicon): `*macos-arm64.dmg`
  - x86_64 (Intel): `*macos-x86_64.dmg`
- 安装后执行 `xattr -cr /Applications/Deskflow.app`。

3. 打开应用与辅助功能权限页
- 启动 `/Applications/Deskflow.app`。
- 执行 `open "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"` 打开「辅助功能」设置页面。

4. 完成后汇报
- 告诉我这台 Mac 的 Deskflow 屏幕名称（`scutil --get LocalHostName`），方便我在 Windows 端屏幕布局中添加。
- 列出需要我手动点击确认的最后几步（勾选辅助功能权限、允许本地网络、点 Start、核对并信任 TLS 指纹）。
```
