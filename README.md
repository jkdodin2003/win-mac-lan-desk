<div align="center">

# Win + Mac 纯局域网双机协同套件 (`win-mac-lan-desk`)

**一套键鼠无缝控制 Windows + Mac · 截图 / 微信图片 / 文件跨机 `Ctrl+C / Ctrl+V` · 纯局域网零代理干扰**

[简体中文](README.md) · [English](README_EN.md)

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Windows%2010%2F11%20%7C%20macOS%20(Intel%20%26%20Apple%20Silicon)-informational)](#快速部署3-分钟打通)
[![Upstream: Deskflow](https://img.shields.io/badge/KVM-Deskflow%20(GPL--2.0)-brightgreen)](https://github.com/deskflow/deskflow)
[![Upstream: SyncClipboard](https://img.shields.io/badge/Clipboard-SyncClipboard%20(MIT)-orange)](https://github.com/Jeric-X/SyncClipboard)

</div>

如果你正在找 **Windows + Mac 一套键鼠共享**、**Barrier / Input Leap / Synergy 替代方案**、**Windows 版通用控制（Universal Control）**，或者想解决 **微信截图 / 大图 / 文件跨机粘贴失败** 且 **绝不干扰 Mac 代理 / VPN / TUN 节点**——这套开箱即用的一键部署脚手架就是为此设计的。

把两款成熟开源工具组合打通并避开常见深坑：

- **[Deskflow](https://github.com/deskflow/deskflow)**（GPL-2.0）：负责一套键鼠跨屏无缝切换（TLS 加密，支持 `Ctrl ↔ Command` 键位互换）
- **[SyncClipboard](https://github.com/Jeric-X/SyncClipboard)**（MIT）：负责文字、高清/Retina 截图、微信图片、单文件/多文件跨机 `Ctrl+C / Ctrl+V`（默认上限 100 MB）

> ⚠️ **声明与开源协议说明**：本仓库**不包含** Deskflow 或 SyncClipboard 的二进制或源码，仅提供本组合方案的**自动化部署脚本、脱敏配置模板、Agent 协作提示词与实测避坑指南**（以 MIT 协议开源）。上游软件版权归各自作者与对应开源协议所有。

---

## 为什么选这个组合？

| 需求 / 痛点 | 只用 Barrier / Input Leap | 只用 Deskflow | 微软 Mouse without Borders | Deskflow + SyncClipboard（本方案） |
| --- | --- | --- | --- | --- |
| Windows + macOS 跨系统 | ⚠️ 维护放缓/偶发权限问题 | ✅ 活跃维护，体验最稳 | ❌ 仅限 Windows 间 | ✅ 由 Deskflow 专职负责 |
| 一套键鼠跨屏无缝切换 | ✅ | ✅（TLS 加密） | ✅ | ✅ |
| 跨机文字复制粘贴 | ✅ | ✅ | ✅ | ✅（关闭 Deskflow 剪贴板防冲突） |
| 高清 / Retina 截图粘贴 | ❌ 常丢图 | ❌ 默认 3 MB 上限易丢图 | ❌ 不支持 Mac | ✅ 稳定同步（默认 100 MB） |
| 微信图片 / 任意文件 `Ctrl+C / Ctrl+V` | ❌ 不支持 | ❌ 不支持传文件 | ❌ 不支持 Mac | ✅ 支持单文件 / 多文件 |
| Mac 代理 / VPN / TUN 纯净度 | ✅ 仅走局域网 | ✅ 仅走局域网 | — | ✅ 强制 `Proxy.Type = None`，关闭自动查更新 |
| 完全免费开源 | ✅ | ✅ | 免费闭源 | ✅ |

---

## 典型使用场景

- **开发与 AI 办公双机流**：Windows 当主力机 + 键鼠中心，鼠标滑到左边 Mac 的 Claude / Agent 输入框里直接粘贴截图或需求文件。
- **微信截图 / 聊天文件跨机秒传**：Windows 微信里对图片或文件按 `Ctrl+C`，滑到 Mac 直接 `Ctrl+V`；Mac 按 `⌘+Shift+4` 截图，滑回 Windows 微信直接 `Ctrl+V` 发送。
- **对 Mac 网络纯净度要求极高**：不想开 Tailscale 抢路由/DNS，也不想任何工具走代理——全部通信锁定在 `192.168.x.x` 局域网直连。

---

## 目录结构

```text
win-mac-lan-desk/
├── README.md                          # 中文总览与快速上手
├── README_EN.md                       # English documentation
├── LICENSE                            # MIT 协议（仅覆盖本仓库脚本与文档）
├── .gitignore
├── scripts/
│   ├── setup-windows.ps1              # Windows 一键部署（装双件套、放行局域网 5033、随机密码、关 Deskflow 剪贴板）
│   └── setup-macos.sh                 # macOS 一键部署（自动识别 arm64/x86_64、去隔离属性、强制直连无代理）
├── templates/
│   ├── Deskflow.conf.example          # Deskflow 配置模板（含 enableClipboard=false & Ctrl<->Super 映射）
│   ├── deskflow-server.conf.example   # Deskflow 服务端屏幕拓扑模板
│   └── SyncClipboard.json.example     # SyncClipboard 配置模板（v3.3.6，无代理、无自动更新）
├── prompts/
│   ├── mac-agent-deskflow.md          # 直接发给 Mac 端 AI Agent 的 Deskflow 部署提示词
│   └── mac-agent-syncclipboard.md     # 直接发给 Mac 端 AI Agent 的 SyncClipboard 部署提示词
└── docs/
    └── TROUBLESHOOTING.md             # 实测踩坑与排错指南（Wi-Fi 抖动、防火墙、快捷键等）
```

---

## 安全边界（为什么不会干扰代理 / VPN / 节点环境）

- **纯局域网通信**：Deskflow 默认走 TCP `24800`（带 TLS 加密），SyncClipboard 默认走 TCP `5033`（仅限局域网 `LocalSubnet` 入站）。
- **零虚拟网卡、零路由修改**：不创建 TUN、不改系统 DNS、不碰任何 Clash / Mihomo / Surge / Shadowrocket 规则。
- **强制直连 + 关闭查更新**：SyncClipboard 模板默认配置 `Proxy.Type = "None"` 与 `CheckUpdateOnStartUp = false`。
- **提示**：SyncClipboard 局域网默认使用 HTTP 明文传输 + Basic 认证，请仅在可信的家庭/办公局域网内使用；脚本会为你随机生成独立密码，不要把真实配置提交到任何公共仓库。

---

## 快速部署（3 分钟打通）

### 前提条件

- Windows 与 Mac 连在**同一个局域网**（推荐同一 5GHz Wi-Fi，条件允许时 Windows 插网线延迟更低）。
- 仅在可信局域网使用；不要为了排错关闭 Mac 上已有的稳定代理环境。

### 第一步：Windows 端（服务端）

在 PowerShell 中运行：

```powershell
Set-ExecutionPolicy -Scope Process Bypass -Force
.\scripts\setup-windows.ps1
```

脚本会自动完成：
1. 从 GitHub Releases 检查/下载安装 **Deskflow**（可选 `-SkipInstall` 跳过下载）与 **SyncClipboard**。
2. 生成随机 `SyncClipboard` 账号密码（保存至本机配置文件，不在仓库内硬编码）。
3. 写入 `SyncClipboard.json`（开启内置服务端 `5033` 端口、上限 `100 MB`、强制 `Proxy.Type=None`、关闭启动查更新）。
4. 提示 UAC 添加仅限局域网（`LocalSubnet`）入站的 `TCP 5033` 防火墙规则。
5. 将 `Deskflow` 的剪贴板同步设为关闭（避免与 SyncClipboard 冲突）。
6. 在终端打印供 Mac 端连接的 `IP`、`端口`、`用户名`、`密码`（请妥善保管，勿公开分享）。

### 第二步：macOS 端（客户端）

把 Windows 端输出的参数传给 Mac 上的脚本（自动识别 Apple Silicon `arm64` 或 Intel `x86_64`）：

```bash
chmod +x ./scripts/setup-macos.sh
./scripts/setup-macos.sh \
  --server-ip <WINDOWS_LAN_IP> \
  --port 5033 \
  --user <USERNAME> \
  --password <PASSWORD>
```

> 如果你的 Mac 上有 AI Agent，也可以直接复制 `prompts/mac-agent-deskflow.md` 和 `prompts/mac-agent-syncclipboard.md` 交给它按步骤执行。

### 第三步：完成 3 个系统授权

1. **Mac 辅助功能**：系统设置 → 隐私与安全性 → **辅助功能** → 勾选 `Deskflow`。
2. **Mac 本地网络**：首次启动弹窗「允许查找本地网络上的设备」→ 点**允许**。
3. **Deskflow 屏幕布局与 TLS 指纹**：
   - Mac 端选客户端并填入 Windows 局域网 IP，两边弹出 TLS 指纹时核对一致后点**信任**；
   - Windows 端「配置服务器」里把 Mac 屏幕方块拖到实际摆放位置（必须紧贴 Windows 方块边缘）。
4. **Mac 截图默认进剪贴板（强烈推荐）**：按 `⌘ + Shift + 5` → 选项 → 存储到 → 选择**剪贴板**。

---

## 日常快捷键对照（开启 `Ctrl ↔ Command` 互换后）

| 操作 | Mac 原生 | Windows 键盘按法 |
| --- | --- | --- |
| 复制 / 粘贴 / 剪切 / 撤销 / 保存 | `⌘ + C / V / X / Z / S` | **`Ctrl + C / V / X / Z / S`** |
| 切换应用 | `⌘ + Tab` | **`Ctrl + Tab`** |
| 聚焦搜索 Spotlight | `⌘ + Space` | **`Ctrl + Space`** |
| 区域截图 | `⌘ + Shift + 4` | **`Ctrl + Shift + 4`** |
| **终端终止命令（SIGINT）** | `^ + C` | **`Win + C`** |
| 向左删除 / 向右删除 | `Delete ⌫` / `⌦` | `Backspace` / `Delete` |

---

## 上游项目与致谢

- [Deskflow](https://github.com/deskflow/deskflow) — 开源跨平台软件 KVM（GPL-2.0）
- [SyncClipboard](https://github.com/Jeric-X/SyncClipboard) — 开源跨平台剪贴板同步工具（MIT）

遇到鼠标卡顿、连不上端口或剪贴板冲突，请查看 [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md)。

---

如果这套避坑脚手架帮到你省下折腾时间，欢迎点一个 ⭐ Star 收藏备用，也欢迎提 Issue 补充你在不同系统/路由器环境下遇到的坑。

---

## 更多开源效率与 AI 工具（`jkdodin2003`）

- **[`codex-session-finder`](https://github.com/jkdodin2003/codex-session-finder)** — Windows 本地秒搜 OpenAI Codex 与 Google Antigravity（Gemini）全部历史对话并一键接续
- **[`ai-ics-guide`](https://github.com/jkdodin2003/ai-ics-guide)** — AI 工控实战向导桌面软件（覆盖 PLC / HMI / EPLAN / AutoCAD 开源 MCP & Skill 全家桶）

**检索关键词**：`Win Mac 键鼠共享`、`Windows Mac 跨机剪贴板`、`微信图片跨机粘贴`、`Deskflow SyncClipboard 一键部署`、`Barrier Input Leap Synergy 替代`、`通用控制 Windows 版`、`纯局域网软件 KVM`。
