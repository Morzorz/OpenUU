<p align="center">
  <img src="./apps/macos/Resources/BrandMark.png" width="92" alt="OpenUU Logo" />
</p>

<h1 align="center">OpenUU</h1>

<p align="center">
  <a href="./README.md">English</a> · <b>简体中文</b> · <a href="https://openuu.1kb.ren">官网</a>
</p>

<p align="center">
  <b>免费开源的远程控制工具 —— 把另一台电脑上的软件，直接拉到眼前用。</b>
</p>

<p align="center">
  <a href="https://github.com/onekb/OpenUU/releases/latest"><img src="https://img.shields.io/github/v/release/onekb/OpenUU?style=flat-square&color=18181b&label=Release" alt="Latest Release" /></a>
  <a href="./LICENSE"><img src="https://img.shields.io/badge/License-MIT-3f3f46?style=flat-square" alt="MIT License" /></a>
  <a href="https://github.com/onekb/OpenUU/stargazers"><img src="https://img.shields.io/github/stars/onekb/OpenUU?style=flat-square&color=18181b" alt="GitHub Stars" /></a>
</p>

<p align="center">
  <b><a href="https://github.com/onekb/OpenUU/releases/latest">下载客户端</a></b> ·
  <b><a href="https://openuu.1kb.ren/web/">在浏览器中打开 →</a></b> ·
  <a href="#窗口独立远程">窗口独立远程</a> ·
  <a href="#快速上手">快速上手</a> ·
  <a href="#支持平台与下载">支持平台</a> ·
  <a href="#浏览器网页客户端">网页版</a> ·
  <a href="#核心功能">核心功能</a> ·
  <a href="#自建私有节点">自建节点</a> ·
  <a href="#从源码构建">源码构建</a>
</p>

<br />

<p align="center">
  <img src="./docs/images/single-window-zh.png" alt="OpenUU 单应用窗口模式：把远端软件拉到本机桌面与本地窗口并排使用" width="100%" />
</p>

---

## 窗口独立远程

使用传统远程桌面时，哪怕只是想回一条聊天消息、改几行代码或找一个文件，也得把**整个远端桌面**塞进一个大框里——双重顶部菜单栏、双重程序坞、文字缩成一团，在本地软件和远端桌面间反复切来切去非常割裂。

OpenUU 的核心特色是**单应用窗口独立远程**（同时也支持一键打开整屏远程桌面）：

- **只拉你要用的那个窗口**：把家里或公司 Mac、Windows 电脑或安卓手机上的任意单个软件，直接拉到本机桌面上与本地窗口并排使用，不再“桌面套桌面”。
- **真正的本机独立窗口体验**：在 macOS 和 Windows 上，每个远端 App 都会生成独立的程序坞（Dock）或任务栏图标（macOS 支持 `Cmd+Tab`、调度中心、未读角标与通知横幅点击直达）；在[浏览器网页客户端](https://openuu.1kb.ren/web/)里，也支持将每个远端软件一键拆成与原窗口尺寸 1:1 匹配的独立系统窗口或置顶小窗（PiP）。
- **像本地软件一样操作**：拖拽窗口边缘即可实时同步缩放远端分辨率，本机中文输入法直接打字，剪贴板文字与图片双向同步，甚至可以把公司电脑窗口里的文件直接拖进家里电脑的聊天软件发送。
- **单应用声音与多机同屏混排**：支持按应用或整屏传输 48 kHz 立体声（可选远控期间被控端自动静音），并支持同时连接多台 Mac、Windows 电脑与安卓设备（含安卓多窗口应用与微信分身），把不同机器的软件自由排布在同一块屏幕上。

---

## 快速上手

1. **在被控设备上开启「允许控制」**（支持 Mac、Windows 电脑与安卓设备）。macOS 首次使用按提示授予**屏幕录制**和**辅助功能**权限；Windows 开箱即用。
2. **在控制端发起连接** —— 打开原生 OpenUU 客户端（Mac、Windows、iOS、Android），或直接在浏览器访问 [openuu.1kb.ren/web](https://openuu.1kb.ren/web/)（控制端免安装；被控设备仍需安装 OpenUU）。
   - **同局域网**：直接点击自动发现的设备并输入访问密码。
   - **跨公网**：输入被控端显示的 9 位设备码和访问密码，或粘贴 `openuu://` 连接串。
3. **打开单个软件窗口或整屏桌面** —— 支持拖边实时缩放、本机中文输入法直打与跨窗口拖拽传文件；首次配对并信任后，后续可免密一键重连。

<details>
<summary><b>移动端（iOS / Android）手势速查表</b></summary>

<br />

| 手势 | 功能说明 |
| :--- | :--- |
| **单指轻点 / 双击** | 鼠标左键单击 / 双击打开 |
| **单指长按震动后拖动** | 按住左键拖拽（拖窗口、框选文字、拖文件，放大时同样可用） |
| **单指长按原地抬起 / 双指轻点** | 鼠标右键菜单 |
| **双指捏合 / 张开** | `1.0×` – `5.0×` 缩放与视野平移 |
| **双指平行上下滑** | 滚轮滚动 |
| **三指轻点** | 呼出 / 收起系统中文软键盘与快捷键栏 |
| **三指上下滑** | 显示 / 隐藏悬浮快捷胶囊 |

</details>

---

## 支持平台与下载

前往 [**GitHub Releases**](https://github.com/onekb/OpenUU/releases/latest) 下载各平台预编译包（附 `SHA256SUMS.txt` 校验值），或直接打开浏览器网页端：

| 平台 | 角色 | 安装包 / 入口 | 系统要求与说明 |
| :--- | :--- | :--- | :--- |
| **macOS (Apple Silicon)** | 控制端 & 被控端 | `OpenUU-*-macOS-arm64.dmg` | macOS 14.0+（支持单应用窗口 + 整屏桌面） |
| **Windows (64 位)** | 控制端 & 被控端 | `OpenUU-*-Windows-x64-Setup.exe`（安装版）<br />`OpenUU-*-Windows-x64.zip`（便携版） | Windows 10 / 11 64 位；安装版默认提权以操控管理员窗口 |
| **Android** | 控制端 & 被控端 | `OpenUU-*-Android-arm64.apk` | Android 8.0+（`arm64-v8a`）；被控支持基础整屏与多窗口应用流式传输 |
| **iOS / iPadOS** | 控制端 | `OpenUU-*-iOS-unsigned.ipa` | iOS 17.0+，未签名 IPA（需自签安装） |
| **Web 浏览器** | 控制端 | [openuu.1kb.ren/web](https://openuu.1kb.ren/web/)<br />`OpenUU-*-Web-Client.zip`（自托管包） | 免安装，支持 Chrome / Edge / Safari 26+ / Firefox（Chrome / Edge 116+ 支持置顶小窗与 PWA） |

> **首次打开的系统安全提醒**：OpenUU 暂未购买 Apple Developer 或 Microsoft EV 商业代码签名证书，首次安装打开时系统可能弹出提示。全部代码均公开在本仓库，你也可以[从源码自行构建](#从源码构建)；若控制端不想处理系统签名提示，可直接使用[浏览器网页版](https://openuu.1kb.ren/web/)。

<details>
<summary><b>Windows：Microsoft Defender SmartScreen 提示</b></summary>

<br />

运行 `OpenUU-*-Windows-x64-Setup.exe`（或解压 `.zip` 后双击 `OpenUU.exe`）。若弹出蓝色拦截窗口，点击 **「更多信息」** → **「仍要运行」** 即可（内置运行时，无需额外依赖）。被控模式默认请求管理员权限，以便捕获并操控管理员权限软件及无边框 Electron 窗口。

</details>

<details>
<summary><b>macOS：「已损坏，无法打开」或「无法验证开发者」</b></summary>

<br />

打开 `.dmg` 将 **OpenUU.app** 拖入 `应用程序 (Applications)` 后，在终端执行以下命令清除下载隔离标记：

```bash
xattr -cr /Applications/OpenUU.app
```

也可打开 **系统设置 → 隐私与安全性**，在页面底部点击 **「仍要打开」**。首次开启被控模式时，请授予**屏幕录制**与**辅助功能**权限。

</details>

<details>
<summary><b>Android：「安装未知应用」提示</b></summary>

<br />

由于 APK 通过 GitHub Releases 直接分发而非应用商店，安装时请按系统提示允许安装未知来源应用。

</details>

<details>
<summary><b>iOS / iPadOS：未签名 IPA 自签安装</b></summary>

<br />

使用 **AltStore**、**SideStore**、**Sideloadly** 或 **TrollStore**（国内亦可使用**爱思助手**等工具）安装 `OpenUU-*-iOS-unsigned.ipa`，或通过 Xcode 直接装到真机。使用免费 Apple ID 自签时，需在 **设置 → 通用 → VPN 与设备管理** 信任开发者证书，并每 7 天续签一次（TrollStore 无需续签）。

</details>

---

## 浏览器网页客户端

<p align="center">
  <img src="./docs/images/web-client-zh.png" alt="OpenUU 浏览器网页客户端：WebRTC P2P 直连与独立弹出窗口" width="100%" />
</p>

- **控制端免安装**：在借来的电脑、公司受限环境、Linux、ChromeOS 或 Intel Mac 上直接打开 [openuu.1kb.ren/web](https://openuu.1kb.ren/web/) 即可远控，关闭标签页即断开。（被控电脑仍需安装原生 OpenUU 客户端。）
- **WebRTC P2P 点对点直连升级**：复用现有节点完成敲门和身份鉴权，局域网、公网 IPv6 与大多数家庭宽带下音视频及键鼠直接切换为纯 UDP P2P 传输（不占中继流量）；双对称 NAT 下自动回退至加密中继。
- **独立弹出窗口、置顶小窗与 PWA**：支持将任意远端软件或整屏桌面拆成与原窗口尺寸匹配的本机独立窗口并实时同步缩放，支持 Chrome / Edge 116+ 置顶画中画（Document PiP），也可一键安装为桌面 PWA 隐藏浏览器地址栏。
- **原生硬件解码与完整输入**：基于 WebCodecs（H.264 / HEVC 并在不支持时自动回退 H.264）、立体声远端音频与被控端静音开关、本机中文输入法直打、剪贴板双向同步、文件拖拽直传与顶部/底部快捷键栏（`⌘W`、`⌘C`、`⌘V`、`⌘Tab`、`⌘Space`、`Esc`）。

---

## 核心功能

- **硬件 60 FPS 编解码与远端音频**：全平台原生硬编硬解（H.264 / HEVC，最高 **60 FPS**），无收费分级；内置 48 kHz 立体声远端音频传输（无需虚拟声卡）及远控期间被控端自动静音。
- **智能多路直连竞速**：同局域网自动发现，跨公网按 **局域网 QUIC → 公网 IPv6 / 端口映射直连 → P2P 打洞直连（网页端走 WebRTC P2P）→ 加密中继兜底** 自动择优；直接枚举物理网卡地址，开启 Clash / Surge 等 TUN 代理时也能正常走局域网直连。
- **手机与平板适配**：单应用窗口模式下依然在原位独立叠加右键菜单和下拉浮层；新开子窗口自动聚焦，横屏全屏提供快捷标签栏（`×` 仅关闭对应远端窗口不断开连接）；支持适应/铺满画面、直接触控/虚拟触控板、`1×–5×` 捏合缩放及相册/文件直传。
- **跨系统快捷键与原生输入**：跨 Mac 与 Windows 自动映射 `Ctrl` 与 `⌘ Command` 快捷键，本地中文输入法直接在远端窗口打字，剪贴板文字、图片及拖拽文件双向互通。
- **10 种语言与双更新通道**：四端原生客户端及官网支持 **10 种语言**（简中、繁中、英、日、韩、德、西、法、葡、俄）并可免重启热切换，网页端支持中/英双语；可在设置中自由切换 **稳定版（推荐）** 与 **测试版（Beta）** 更新通道。
- **端到端安全**：全程 TLS 1.3 + Ed25519 信道绑定鉴权、零知识密码证明（网页端直连使用 WebRTC DTLS）、连续输错密码自动临时封禁、已信任设备白名单与可选后台虚拟副屏隔离。

---

## 自建私有节点

OpenUU 默认使用公共节点开箱即用。如需私有化部署或独享中继带宽，仓库提供两种部署方案：

1. **Cloudflare Workers + D1**：免服务器 Serverless 部署，免费额度充足，详见 [`deploy/cloudflare-worker/README.md`](./deploy/cloudflare-worker/README.md)。
2. **云服务器 Docker Compose**：1 核 1 GB 轻量云即可运行，详见 [`deploy/README.md`](./deploy/README.md)。

桌面端 **「网络与日志」** 中也内置了 AI 自动部署提示词，可复制给 Claude Code、Cursor 或 Antigravity 协助完成配置。

---

## 常见问题

- **用网页版时，被控电脑还需要安装 OpenUU 吗？**
  需要。网页版是免安装控制端；被控的 Mac、Windows 或安卓设备需安装并开启 OpenUU 被控模式（需 v0.8.0 及以上才支持 WebRTC P2P 直连升级）。
- **Linux、ChromeOS 或 Intel Mac 能用吗？**
  控制端可以直接使用[浏览器网页版](https://openuu.1kb.ren/web/)。原生 macOS 预编译包目前面向 Apple Silicon（`arm64`），Intel Mac 与 Linux 桌面端需求可在 Issues 中跟踪。
- **开了 Clash / Surge 的 TUN 模式后局域网走了中继怎么办？**
  请将控制端与被控端都升级到 **v0.8.0 及以上**（已改为直接枚举物理网卡，绕过 TUN 虚拟路由掩盖），同时在 macOS 系统设置中确保允许 OpenUU 访问「本地网络」。
- **怎么体验测试版（Beta）或切回稳定版？**
  在原生客户端 **设置 → 检查更新 → 更新通道** 中切换「稳定版（推荐）」或「测试版（Beta）」。测试版会在版本号旁标注 `BETA`，对应正式版发布后可无缝升级回来。

---

## 从源码构建

OpenUU 核心传输与协议层由 Rust（`openuu-core`）跨平台共享，各端分别对接系统原生 UI 与硬件编解码管线。

<details>
<summary><b>展开查看前置依赖、本地构建命令与仓库结构</b></summary>

### 前置依赖
- **通用**：Rust 工具链（`rustup` / `cargo`）
- **macOS / iOS**：Xcode 15+（Swift 工具链与 iOS SDK）
- **Windows**：.NET 8 SDK（`x64`），可选安装 [Inno Setup 6](https://jrsoftware.org/isinfo.php) 以生成 `Setup.exe`（未安装时会自动跳过）
- **Android**：JDK 21、Android SDK 与 NDK（`ANDROID_HOME`）
- **网页客户端**：`rustup target add wasm32-unknown-unknown`、`wasm-bindgen-cli`，可选 `wasm-opt`（`binaryen`）

### 构建命令

**macOS 客户端 & 被控端**
```bash
./scripts/build-macos.sh
open ./build/OpenUU.app
```

**Windows 客户端 & 被控端**
```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\build-windows.ps1
.\build\OpenUU-Windows\OpenUU.exe
# 安装程序（需 Inno Setup 6）：.\build\OpenUU-Windows-x64-Setup.exe
# 便携版压缩包：               .\build\OpenUU-Windows-x64.zip
```

**Android 客户端 & 被控端**
```bash
./scripts/build-android.sh
# 产物：./build/OpenUU-Android.apk（传入 --all-abis 可同时编译 arm64-v8a + x86_64）
```

**iOS / iPadOS 客户端**
```bash
./scripts/build-ios.sh
# 产物：./build/OpenUUMobile-iOS.app 与 ./build/OpenUUMobile-Sim.app
# 传入 --sim-only 可仅构建模拟器包
```

**网页客户端（WASM 内核）**
```bash
./scripts/build-web.sh
# 将 crates/openuu-web 编译至 ./deploy/cloudflare-worker/public/web/pkg/
# 本地预览：python3 -m http.server 8080 -d deploy/cloudflare-worker/public
```

### 目录结构
- `crates/openuu-core`：Rust 跨平台核心（多路并发直连竞速、TLS 1.3 + Ed25519 鉴权、纯 Rust `str0m` WebRTC P2P 被控端直连升级）
- `crates/openuu-web`：WebAssembly（`wasm32-unknown-unknown`）网页端内核（`iroh`、`rustls-rustcrypto`、RFC 9001 QUIC 加密、Protobuf 编解码）
- `crates/openuu-coord`：9 位设备码寻址服务
- `crates/openuu-cli`：命令行连通性测试与调试工具
- `proto/openuu.proto`：跨平台 Protobuf v3 控制协议（H.264 / HEVC）
- `apps/macos`：macOS 客户端 & 被控端（SwiftUI + AppKit + ScreenCaptureKit + VideoToolbox）
- `apps/windows`：Windows 客户端 & 被控端（.NET 8 WPF + Win32/DWM + DXGI + Media Foundation）
- `apps/ios`：iOS / iPadOS 客户端（SwiftUI + UIKit + VideoToolbox）
- `apps/android`：Android 客户端 & 被控端（Kotlin + Jetpack Compose + MediaCodec）
- `deploy/`：Docker Compose、Cloudflare Workers、官网与网页端静态文件（`deploy/cloudflare-worker/public/web/`）

</details>

---

## 反馈与开源协议

如果 OpenUU 对你有帮助，欢迎在 GitHub 点个 Star 支持。遇到问题、建议新平台（如 Linux）或交流方案，请提交 [Issue](https://github.com/onekb/OpenUU/issues)。出于安全与代码审计考虑，本仓库暂不接受外部 PR（详见 [#5](https://github.com/onekb/OpenUU/issues/5)）。

本项目基于 [MIT License](./LICENSE) 开源协议发布。

---

## Star 趋势

<a href="https://www.star-history.com/#onekb/OpenUU&type=date">
 <picture>
   <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/chart?repos=onekb/OpenUU&type=date&theme=dark" />
   <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/chart?repos=onekb/OpenUU&type=date" />
   <img alt="Star History Chart" src="https://api.star-history.com/chart?repos=onekb/OpenUU&type=date" />
 </picture>
</a>
