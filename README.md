<p align="center">
  <img src="./apps/macos/Resources/BrandMark.png" width="108" alt="OpenUU Logo" />
</p>

<h1 align="center">OpenUU</h1>

<p align="center">
  <b>English</b> · <a href="./README.zh-CN.md">简体中文</a> · <a href="https://openuu.1kb.ren">Website</a>
</p>

<p align="center">
  <b>Free, open-source remote desktop — pull any remote app onto your local screen as a standalone native window</b>
</p>

<p align="center">
  <a href="https://github.com/onekb/OpenUU/releases/latest"><img src="https://img.shields.io/github/v/release/onekb/OpenUU?style=flat-square&color=0EA5E9&label=Download" alt="Latest Release" /></a>
  <img src="https://img.shields.io/badge/macOS-Client%20%26%20Host-0F172A?style=flat-square&logo=apple&logoColor=white" alt="macOS" />
  <img src="https://img.shields.io/badge/Windows-Client%20%26%20Host-0F172A?style=flat-square&logo=windows&logoColor=00A4EF" alt="Windows" />
  <img src="https://img.shields.io/badge/iOS%20%2F%20iPadOS-Client-0F172A?style=flat-square&logo=ios&logoColor=white" alt="iOS" />
  <img src="https://img.shields.io/badge/Android-Client%20%26%20Host-0F172A?style=flat-square&logo=android&logoColor=3DDC84" alt="Android" />
  <a href="https://openuu.1kb.ren/web/"><img src="https://img.shields.io/badge/Web-Browser%20Client-0F172A?style=flat-square&logo=googlechrome&logoColor=white" alt="Web Client" /></a>
  <a href="./LICENSE"><img src="https://img.shields.io/badge/License-MIT-6366F1?style=flat-square" alt="MIT License" /></a>
  <a href="https://github.com/onekb/OpenUU/stargazers"><img src="https://img.shields.io/github/stars/onekb/OpenUU?style=flat-square&color=10B981" alt="GitHub Stars" /></a>
</p>

<p align="center">
  <a href="#-download-and-installation"><b>Download</b></a> ·
  <a href="#-single-app-window-mode">Single-App Window Mode</a> ·
  <a href="#-key-features">Key Features</a> ·
  <a href="#-supported-platforms">Platforms</a> ·
  <a href="#-quick-start">Quick Start</a> ·
  <a href="#-self-hosting">Self-Hosting</a> ·
  <a href="#-build-from-source">Build from Source</a>
</p>

<br />

<p align="center">
  <img src="./docs/images/single-window-mode.png" alt="Traditional Remote Desktop vs OpenUU Single-App Window Mode" width="100%" />
</p>

---

## ✨ Single-App Window Mode

With traditional remote desktop tools, even checking a chat message, editing a file, or running a terminal command on another computer forces you to cram an **entire remote screen** into a single box — nested menu bars, double docks, blurry scaled text, and constant window juggling.

**OpenUU supports both Full-Screen Remote Desktop and Single-App Window Mode:**

- **Pull only the window you need**: Stream any individual app (IDE, terminal, chat client, browser, etc.) from a remote Mac, Windows PC, or Android device directly onto your desktop alongside local windows — no desktop-in-desktop clutter.
- **Native feel**: Drag window edges to resize in real time with crisp Retina-grade text; type directly with your local IME; sync clipboard text, images, and drag-and-drop files bidirectionally; automatically map `Ctrl` and `⌘ Command` shortcuts across macOS and Windows.
- **Remote audio streaming + automatic host mute**: Stream per-app or full-screen audio (48 kHz stereo AAC-LC) with no third-party virtual audio driver required, and optionally mute the host speakers during a session (automatically restored on disconnect).
- **Independent Dock / Taskbar icons & live notifications**: On macOS, each remote app runs in its own proxy process with an independent Dock icon, `Cmd+Tab` entry, Mission Control window, unread badge, and system notification banner — click a notification to jump straight back to that remote window.
- **Multiple computers, one workspace**: Connect to several Mac, Windows, and Android devices simultaneously and arrange windows from different machines side by side on one display.

---

## 🚀 Key Features

### 1. Free, Open-Source, No Quality or Speed Caps
- No paywalls, no resolution or frame-rate limits, no ads.
- Hardware-accelerated encoding and decoding across all platforms (up to **60 FPS**), balancing low latency during fast motion with razor-sharp text when still.

### 2. Zero-Config LAN, Smart Direct WAN
- **Same LAN**: Automatic device discovery with millisecond latency and zero setup.
- **Across the Internet**: Happy-Eyeballs multi-path racing across **LAN QUIC → Public IPv6 / Port-Forward Direct → P2P NAT Traversal → Relay Fallback** so traffic always takes the fastest direct path available.
- **Flexible pairing**: Connect in seconds with a 9-digit device code or an `openuu://` direct link. Trusted devices can reconnect in one click without re-entering a password.

### 3. Built for 10 Languages Out of the Box
- All four clients (macOS, Windows, iOS, Android) and the [website](https://openuu.1kb.ren) natively support **10 languages**: **Simplified Chinese, Traditional Chinese, English, Japanese, Korean, German, Spanish, French, Portuguese (Brazil), and Russian**.
- Automatically follows the system language and supports instant live switching without restarting the app.

### 4. Refined Mobile & Tablet Remote Control
- **Floating popup & context-menu overlay**: Independently captures and overlays context menus, dropdowns, and popups in place even in Single-App Window Mode.
- **Auto-focus new windows & browser-style tab bar**: Automatically switches to newly opened child windows with a quick top tab bar in fullscreen landscape and clean close semantics (`×` closes only the remote window without dropping the session).
- **Edge-to-edge fullscreen & multi-touch gestures**: Switch between Fit / Fill and Direct Touch / Virtual Trackpad, with two-finger right-click, `1×–5×` pinch-to-zoom, long-press drag, three-finger IME + shortcut bar (`Cmd` / `Opt` / `Esc` / `⌘C` / `⌘V`), and direct photo/file transfer.

### 5. Private and Secure by Design
- End-to-end encrypted transport (TLS 1.3 + Ed25519 channel-bound authentication), built-in brute-force rate limiting, and trusted-device allowlists.
- Optional background virtual display isolation and silent input to minimize disruption on the host's main display.
- Self-host your own signaling and relay servers in minutes — including a built-in **AI deployment prompt** inside the app.

<br />

<p align="center">
  <img src="./docs/images/cross-platform-showcase.png" alt="OpenUU Cross-Platform Native Clients" width="100%" />
</p>

---

## 📱 Supported Platforms

| Platform | Controller (Client) | Controlled (Host) | Status |
| :--- | :---: | :---: | :--- |
| **macOS** | ✅ Supported | ✅ Supported | Available (Single-App Window + Full Desktop) |
| **Windows** | ✅ Supported | ✅ Supported | Available (Windows 10 / 11, Single-App Window + Full Desktop) |
| **iOS / iPadOS** | ✅ Supported | — | Available (Native hardware decoding on iPhone & iPad) |
| **Android** | ✅ Supported | ✅ Supported | Available (Dual-mode host: Basic Full-Screen + Multi-Window App Streaming) |
| **Web Browser** | ✅ Supported | — | Available ([openuu.1kb.ren/web](https://openuu.1kb.ren/web/)): zero-install browser client with `iroh` WASM signaling/fallback, direct WebRTC P2P upgrade, WebCodecs hardware decode, independent pop-out windows, Document PiP, and optional Chrome/Edge PWA |

> If you find OpenUU useful, please give the repo a **Star ⭐**. Feel free to open an [Issue](https://github.com/onekb/OpenUU/issues) for additional platform requests (such as Linux) or technical proposals.

---

## 📥 Download and Installation

Download prebuilt binaries for all platforms from [**GitHub Releases**](https://github.com/onekb/OpenUU/releases/latest) (verified with `SHA256SUMS.txt`):

| Platform | Package | Requirements & Notes |
| :--- | :--- | :--- |
| **macOS (Apple Silicon)** | `OpenUU-*-macOS-arm64.dmg` | Client & Host, requires macOS 14.0+ |
| **Windows (64-bit Installer)** | `OpenUU-*-Windows-x64-Setup.exe` | **Recommended** · Client & Host, creates shortcuts & uninstaller, runs elevated to control admin windows (Windows 10 / 11 `x64`) |
| **Windows (64-bit Portable)** | `OpenUU-*-Windows-x64.zip` | Client & Host, extract and run with no installer (Windows 10 / 11 `x64`) |
| **Android (Phone / Tablet)** | `OpenUU-*-Android-arm64.apk` | Client & Host, requires Android 8.0+ (`arm64-v8a`) |
| **iOS / iPadOS** | `OpenUU-*-iOS-unsigned.ipa` | Client only, requires iOS 17.0+, unsigned IPA for sideloading |
| **Web Browser** | [openuu.1kb.ren/web](https://openuu.1kb.ren/web/) / `OpenUU-*-Web-Client.zip` | Client only, zero-install in modern Chrome / Edge / Safari 26+ / Firefox (or self-host the static bundle) |

> **⚠️ About OS Security Warnings (Important)**  
> OpenUU is an independent open-source project and **does not currently hold commercial Apple Developer / Microsoft EV code-signing certificates**. Your OS may display a security prompt on first launch. All source code is public in this repository, and you can also [build directly from source](#-build-from-source).

- **🪟 Windows ("Windows protected your PC" / SmartScreen)**:  
  Run `OpenUU-*-Windows-x64-Setup.exe` (or extract the `.zip` and launch `OpenUU.exe`). If SmartScreen appears, click **More info** → **Run anyway**. No extra runtime installation is required.  
  > Host mode requests administrator privileges by default so it can capture and interact with elevated apps and frameless Electron windows.

- **🍎 macOS ("App is damaged" or "Unidentified Developer")**:  
  Open the `.dmg`, drag **OpenUU.app** into `Applications`, then clear the browser quarantine attribute in Terminal:
  ```bash
  xattr -cr /Applications/OpenUU.app
  ```
  > Alternatively, open **System Settings → Privacy & Security** and click **Open Anyway**.  
  > When enabling **Host Mode** for the first time, grant **Screen Recording** (window capture) and **Accessibility** (remote input & IME) permissions.

- **🤖 Android ("Unknown sources" prompt)**:  
  Because the APK is distributed directly via GitHub Releases, allow installing unknown apps when prompted by Android.

- **📱 iOS / iPadOS (Sideloading)**:  
  Releases provide an **unsigned `.ipa`**. Sideload it using **AltStore**, **SideStore**, **Sideloadly**, or **TrollStore** (or build directly to your device with Xcode). With a free Apple ID, trust the developer certificate under **Settings → General → VPN & Device Management** and refresh every 7 days (TrollStore does not expire).

---

## ⚡ Quick Start

### 1. Local Network (Zero Configuration)
1. Open OpenUU on the Mac or Windows machine you want to control and enable **Host Mode** (on macOS, grant Screen Recording & Accessibility on first use; Windows works out of the box).
2. Open OpenUU on your second Mac, Windows PC, phone, or tablet, select the auto-discovered LAN device, and enter its access password.
3. Choose any **Single-App Window** or open the **Full Desktop**.

### 2. Over the Internet
- **Option A (9-digit Device Code)**: Copy the 9-digit device code and password displayed on the host and enter them on the controller.
- **Option B (Direct Link)**: Copy the `openuu://...` connection URI from the host and paste it on the controller to connect immediately.

<details>
<summary><b>👆 Mobile (iOS / Android) Touch Gesture Cheat Sheet</b></summary>

<br />

| Gesture | Action |
| :--- | :--- |
| **Single tap / Double tap** | Left-click / Double-click |
| **Long-press (until haptic) & drag** | Left-button drag (move windows, select text, drag files — works while zoomed) |
| **Long-press & release / Two-finger tap** | Right-click context menu |
| **Two-finger pinch** | Smooth `1.0×` – `5.0×` zoom & pan |
| **Two-finger vertical drag** | Smooth scroll wheel |
| **Three-finger tap** | Show / hide system keyboard & shortcut bar |
| **Three-finger vertical swipe** | Show / hide floating quick-action pill |

</details>

---

## ☁️ Self-Hosting

OpenUU works over the internet out of the box. If you want **dedicated full-speed relay bandwidth** or complete self-hosted privacy, two lightweight deployment options are included:

1. **Zero-cost Cloudflare Workers + D1**: Generous free tier with no public VPS required — see [`deploy/cloudflare-worker/README.md`](./deploy/cloudflare-worker/README.md).
2. **Docker Compose on a lightweight VPS**: Runs comfortably on a 1 vCPU / 1 GB server — see [`deploy/README.md`](./deploy/README.md).
3. **One-click AI Deployment Prompt**: Open **Network & Logs** in the desktop app, copy the built-in AI deployment prompt, and hand it to Claude Code, Cursor, or Antigravity to automate setup end-to-end.

---

## 🛠️ Build from Source

OpenUU shares its core transport and protocol layer in Rust (`openuu-core`), paired with native UI and hardware media pipelines on every platform.

<details>
<summary><b>Show local build commands and repository layout</b></summary>

### macOS Client & Host
```bash
chmod +x scripts/build-macos.sh
./scripts/build-macos.sh
open ./build/OpenUU.app
```

### Windows Client & Host
```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\build-windows.ps1
.\build\OpenUU-Windows\OpenUU.exe
# Installer: .\build\OpenUU-Windows-x64-Setup.exe
# Portable:  .\build\OpenUU-Windows-x64.zip
```

### Android Client & Host
```bash
chmod +x scripts/build-android.sh
./scripts/build-android.sh
# Output: ./build/OpenUU-Android.apk (pass --all-abis to build both arm64-v8a and x86_64)
```

### iOS / iPadOS Client
```bash
chmod +x scripts/build-ios.sh
./scripts/build-ios.sh
# Output: ./build/OpenUUMobile-iOS.app (device) and ./build/OpenUUMobile-Sim.app (simulator)
```

### Web Client (WASM + Static Assets)
```bash
chmod +x scripts/build-web.sh
./scripts/build-web.sh
# Output: ./deploy/cloudflare-worker/public/web/ (serve statically, e.g. python3 -m http.server 8080 -d deploy/cloudflare-worker/public)
```

### Repository Structure
- `crates/openuu-core`: Cross-platform Rust core (multi-path racing transport, TLS 1.3 + Ed25519 channel-bound auth, pure-Rust `str0m` WebRTC P2P Host upgrade)
- `crates/openuu-web`: WebAssembly (`wasm32-unknown-unknown`) browser client core (`iroh` + `rustls-rustcrypto` + RFC 9001 QUIC crypto + Protobuf codec)
- `crates/openuu-coord`: Lightweight 9-digit device-code signaling server
- `crates/openuu-cli`: CLI connectivity testing and debugging tool
- `proto/openuu.proto`: Cross-platform Protobuf v3 control protocol (H.264 / HEVC)
- `apps/macos`: Native macOS app (SwiftUI + AppKit + ScreenCaptureKit + VideoToolbox)
- `apps/windows`: Native Windows app (.NET 8 WPF + Win32/DWM + DXGI + Media Foundation)
- `apps/ios`: Native iOS / iPadOS app (SwiftUI + UIKit + VideoToolbox)
- `apps/android`: Native Android app (Kotlin + Jetpack Compose + MediaCodec)
- `deploy/`: Docker Compose and Cloudflare Workers deployment bundles

</details>

---

## 💬 Feedback & Community

If OpenUU helps your workflow, please consider giving it a **Star ⭐**!  
Found a bug, have a feature idea, or want to share a fix proposal? Please open an [Issue](https://github.com/onekb/OpenUU/issues). For security and supply-chain integrity reasons, external Pull Requests are not accepted (see [#5](https://github.com/onekb/OpenUU/issues/5)).

---

## 📄 License

Released under the [MIT License](./LICENSE).

---

## ⭐ Star History

<a href="https://www.star-history.com/#onekb/OpenUU&type=date">
 <picture>
   <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/chart?repos=onekb/OpenUU&type=date&theme=dark" />
   <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/chart?repos=onekb/OpenUU&type=date" />
   <img alt="Star History Chart" src="https://api.star-history.com/chart?repos=onekb/OpenUU&type=date" />
 </picture>
</a>
