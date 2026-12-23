# 实测排错与避坑指南

## 1. 鼠标滑到 Mac 上感觉“帧率很低 / 一顿一顿”

- **先测局域网延迟抖动**：在 Windows PowerShell 跑 `ping -n 12 <MAC_LAN_IP>`。
  - 60Hz 屏幕每帧只有 `16.7 ms`；如果延迟周期性飙到 `50~85 ms`，鼠标就会肉眼掉帧瞬移。
- **常见元凶与解法**：
  1. **Mac 未插电 / 开启了低电量模式**：电池模式下 Wi-Fi 网卡会微休眠，插上电源往往立刻恢复。
  2. **macOS AWDL 扫频（隔空投送 / 接力 / 隔空播放）**：Mac 会周期性切信道扫描附近 Apple 设备造成 80ms 尖峰，可关闭隔空投送测试。
  3. **两台都走 Wi-Fi（双跳无线）**：只要让 Windows 插一根网线到路由器，抖动会明显下降。
  4. **高回报率游戏鼠标（1000Hz）**：在 Wi-Fi 下可临时把鼠标回报率调到 `125Hz / 250Hz`，反而更顺滑。

---

## 2. Mac 连 Windows `5033` 端口超时（`curl: (28) Timeout`）

按顺序排查：
1. **Windows 进程是否常驻**：在命令行里直接启动 GUI 程序，有些终端退出时会连带杀掉子进程。本仓库脚本改用 `explorer.exe SyncClipboard.exe` 独立拉起。
2. **Windows 防火墙**：首次启动时若点过取消或网络类型为「公用网络（Public）」，Windows 会自动生成 **Block 入站规则**。需删除自动拦截规则，再添加 `Allow TCP 5033` 且 `RemoteAddress = LocalSubnet`。
3. **绝对不要通过关闭 Mac 代理/VPN 来排错**：主流代理默认让 `192.168.0.0/16` 直连；直接用 `curl --noproxy '*'` 验证。
4. **虚拟网卡干扰**：Windows 若同时装有 Clash/Mihomo、VMware、WSL、Tailscale，务必核对物理 Wi-Fi/以太网的真实局域网 IP（例如 `192.168.x.x`），不要误填 `198.18.0.1` 或 `100.x.x.x`。

---

## 3. 刚装好双件套后，文字突然也复制不过去了

- 原因：为了防冲突把 Deskflow 剪贴板关掉了，但另一端的 SyncClipboard 还没配好。
- 解决：两边 SyncClipboard 都连上并确认 `HTTP 200` 后，再在 Deskflow 里关闭剪贴板并点一下「刷新/重启」按钮。

---

## 4. 在 Mac 终端里按 `Ctrl+C` 没法中断命令

- 因为开启了 **`Ctrl ↔ Super(Command)` 互换**，你在 Mac 上按 `Ctrl+C` 发送的是 `⌘+C`（复制）。
- 终端中断信号（SIGINT = `^ + C`）请改按 **`Win + C`**。

---

## 5. 为什么不推荐给保号/固定外网节点的 Mac 开 Tailscale？

- 在 macOS 上同时跑 **Tailscale** 和代理软件的 **TUN / 增强模式**，容易出现 MagicDNS 和虚拟网卡抢路由，极端情况下重连瞬间可能导致后台请求裸奔直连。
- 同局域网双机协作用 **纯局域网 IP** 最干净、零干扰。
