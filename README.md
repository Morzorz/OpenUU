<p align="center">
  <img src="./apps/macos/Resources/BrandMark.png" width="92" alt="OpenUU Logo" />
</p>

<h1 align="center">OpenUU</h1>

<p align="center">
  <b>English</b> · <a href="./README.zh-CN.md">简体中文</a> · <a href="https://openuu.1kb.ren">Website</a>
</p>

<p align="center">
  <b>Free, open-source remote desktop — pull any app from another computer onto your screen as a native window.</b>
</p>

<p align="center">
  <a href="https://github.com/onekb/OpenUU/releases/latest"><img src="https://img.shields.io/github/v/release/onekb/OpenUU?style=flat-square&color=18181b&label=Release" alt="Latest Release" /></a>
  <a href="./LICENSE"><img src="https://img.shields.io/badge/License-MIT-3f3f46?style=flat-square" alt="MIT License" /></a>
  <a href="https://github.com/onekb/OpenUU/stargazers"><img src="https://img.shields.io/github/stars/onekb/OpenUU?style=flat-square&color=18181b" alt="GitHub Stars" /></a>
</p>

<p align="center">
  <b><a href="https://github.com/onekb/OpenUU/releases/latest">Download</a></b> ·
  <b><a href="https://openuu.1kb.ren/web/">Open in Browser →</a></b> ·
  <a href="#single-app-window-mode">Single-App Windows</a> ·
  <a href="#quick-start">Quick Start</a> ·
  <a href="#platforms-and-download">Platforms</a> ·
  <a href="#browser-web-client">Web Client</a> ·
  <a href="#key-features">Features</a> ·
  <a href="#self-hosting">Self-Hosting</a> ·
  <a href="#build-from-source">Build</a>
</p>

<br />

<p align="center">
  <img src="./docs/images/single-window-en.png" alt="OpenUU Single-App Window Mode showing remote apps side by side with local windows" width="100%" />
</p>

---

## Single-App Window Mode

Traditional remote desktop tools cram an **entire remote screen** into one box — nested menu bars, double docks, shrunk unreadable text, and constant window switching even when you only want to answer a chat message or edit a file on another machine.

OpenUU's core workflow is **independent per-window remote streaming** (with one-click Full Desktop whenever you want it):

- **Pull only the app you need**: Stream any individual window from a remote Mac, Windows PC, or Android device directly onto your local desktop alongside local apps — no desktop-in-desktop clutter.
- **Real independent OS windows**: On macOS and Windows, each remote app gets its own standalone Dock or Taskbar icon (with `Cmd+Tab`, Mission Control, unread badges, and clickable notifications on macOS). Even in the [Browser Web Client](https://openuu.1kb.ren/web/), every remote app pops out into an independent OS window matched 1:1 to remote dimensions or an Always-on-Top PiP window.
- **Native window interaction**: Drag window edges to resize the remote window in real time, type directly with your local IME, sync clipboard text/images, and drag files straight across windows from different computers (for example, from your office Mac's Finder into your home Mac's chat app).
- **Per-app audio & multi-machine workspace**: Stream per-app or full-screen 48 kHz stereo audio (with optional automatic host mute), and connect to multiple Mac, Windows, and Android devices simultaneously — including multi-window Android apps — arranging every window freely on one display.

---

## Quick Start

1. **Enable Host Mode on the device you want to control** (Mac, Windows PC, or Android device). On macOS, grant **Screen Recording** and **Accessibility** permissions on first use; Windows works out of the box.
2. **Connect from any controller** — open the native OpenUU app (Mac, Windows, iOS, or Android) or open [openuu.1kb.ren/web](https://openuu.1kb.ren/web/) directly in a browser (no install required on the controller; the remote host still needs OpenUU installed).
   - **Same LAN**: Select the auto-discovered device and enter its access password.
   - **Over the Internet**: Enter the host's 9-digit device code and password, or paste its `openuu://` connection ticket.
3. **Open a single app window or the full desktop** — drag edges to resize, type with your local IME, and drag files across windows. Trusted devices can reconnect without re-entering a password.

<details>
<summary><b>Mobile (iOS / Android) Touch Gesture Cheat Sheet</b></summary>

<br />

| Gesture | Action |
| :--- | :--- |
| **Single tap / Double tap** | Left-click / Double-click |
| **Long-press (until haptic) & drag** | Left-button drag (move windows, select text, drag files — works while zoomed) |
| **Long-press & release / Two-finger tap** | Right-click context menu |
| **Two-finger pinch** | Smooth `1.0×` – `5.0×` zoom & pan |
| **Two-finger vertical drag** | Scroll wheel |
| **Three-finger tap** | Show / hide system keyboard & shortcut bar |
| **Three-finger vertical swipe** | Show / hide floating quick-action pill |

</details>

---

## Platforms and Download

Download prebuilt releases from [**GitHub Releases**](https://github.com/onekb/OpenUU/releases/latest) (all packages include `SHA256SUMS.txt`), or launch the browser client directly:

| Platform | Role | Package / Link | Requirements & Notes |
| :--- | :--- | :--- | :--- |
| **macOS (Apple Silicon)** | Client & Host | `OpenUU-*-macOS-arm64.dmg` | macOS 14.0+ (Single-App Window + Full Desktop) |
| **Windows (x64)** | Client & Host | `OpenUU-*-Windows-x64-Setup.exe` (installer)<br />`OpenUU-*-Windows-x64.zip` (portable) | Windows 10 / 11 64-bit; installer runs elevated to control admin windows |
| **Android** | Client & Host | `OpenUU-*-Android-arm64.apk` | Android 8.0+ (`arm64-v8a`); host supports Basic Full-Screen & Multi-Window App Streaming |
| **iOS / iPadOS** | Client | `OpenUU-*-iOS-unsigned.ipa` | iOS 17.0+, unsigned IPA for sideloading |
| **Web Browser** | Client | [openuu.1kb.ren/web](https://openuu.1kb.ren/web/)<br />`OpenUU-*-Web-Client.zip` (self-host) | Zero install on Chrome / Edge / Safari 26+ / Firefox (Chrome / Edge 116+ for PiP & PWA) |

> **First-launch OS security prompts**: OpenUU does not currently hold commercial Apple Developer or Microsoft EV signing certificates, so your OS may show a warning on first open. All source code is public here, you can [build from source](#build-from-source), or use the [Web Client](https://openuu.1kb.ren/web/) as a zero-install controller without downloading an unsigned binary.

<details>
<summary><b>Windows: SmartScreen ("Windows protected your PC")</b></summary>

<br />

Run `OpenUU-*-Windows-x64-Setup.exe` (or extract the `.zip` and launch `OpenUU.exe`). If SmartScreen appears, click **More info** → **Run anyway**. No extra runtime is required. Host mode requests administrator privileges so it can capture and interact with elevated apps and frameless Electron windows.

</details>

<details>
<summary><b>macOS: "App is damaged" or "Unidentified Developer"</b></summary>

<br />

Open the `.dmg`, drag **OpenUU.app** into `Applications`, then clear the quarantine attribute in Terminal:

```bash
xattr -cr /Applications/OpenUU.app
```

Alternatively, open **System Settings → Privacy & Security** and click **Open Anyway**. When enabling Host Mode for the first time, grant **Screen Recording** and **Accessibility**.

</details>

<details>
<summary><b>Android: "Install unknown apps"</b></summary>

<br />

Because the APK is distributed via GitHub Releases rather than an app store, allow installing unknown apps when prompted.

</details>

<details>
<summary><b>iOS / iPadOS: Sideloading the unsigned IPA</b></summary>

<br />

Sideload `OpenUU-*-iOS-unsigned.ipa` using **AltStore**, **SideStore**, **Sideloadly**, or **TrollStore** (or deploy directly from Xcode). With a free Apple ID, trust the developer profile under **Settings → General → VPN & Device Management** and refresh every 7 days (TrollStore does not expire).

</details>

---

## Browser Web Client

<p align="center">
  <img src="./docs/images/web-client-en.png" alt="OpenUU Browser Web Client with WebRTC P2P and independent pop-out window" width="100%" />
</p>

- **Zero-install controller**: Open [openuu.1kb.ren/web](https://openuu.1kb.ren/web/) on a borrowed laptop, locked-down work machine, Linux, ChromeOS, or Intel Mac — close the tab to disconnect. (The remote computer you connect to still runs the native OpenUU host.)
- **Direct WebRTC P2P upgrade**: Reuses existing signaling/relay nodes to knock and authenticate, then upgrades media and input directly to peer-to-peer WebRTC UDP on LAN, IPv6, and most broadband networks (zero relay bandwidth), falling back to the encrypted relay behind double symmetric NAT.
- **Pop-out OS windows, PiP & PWA**: Detach any remote app or Full Desktop into standalone OS windows matched to remote dimensions with live drag-to-resize, pin a window on top via Document Picture-in-Picture (Chrome / Edge 116+), or install as a desktop PWA to hide browser address bars.
- **Hardware decoding & input**: Uses WebCodecs (H.264 + HEVC with automatic H.264 fallback), stereo remote audio with host mute, native CJK IME input, clipboard sync, drag-and-drop file transfer, and a shortcut bar (`⌘W`, `⌘C`, `⌘V`, `⌘Tab`, `⌘Space`, `Esc`).

---

## Key Features

- **Hardware 60 FPS Video & Remote Audio**: Hardware-accelerated H.264 / HEVC encoding and decoding up to **60 FPS** with no paywalls or quality tiers, paired with 48 kHz stereo remote audio (no virtual audio driver required) and optional automatic host-speaker mute during sessions.
- **Direct Connection Racing**: Auto-discovers hosts on the same LAN and races **LAN QUIC → Public IPv6 / Port-Forward Direct → P2P NAT Traversal (plus WebRTC P2P for Web) → Encrypted Relay Fallback** over the internet, using direct OS interface enumeration so active TUN/VPN proxies (e.g. Clash, Surge) do not hide LAN addresses.
- **Mobile & Tablet Controls**: Renders floating context menus and popups in place even in Single-App Window Mode, auto-focuses newly opened child windows with a quick landscape tab bar (`×` closes only the remote window), and supports Fit/Fill, Direct Touch / Virtual Trackpad, pinch zoom (`1×–5×`), and file/photo sending.
- **Cross-OS Shortcuts & Seamless Input**: Automatically maps `Ctrl` and `⌘ Command` shortcuts across macOS and Windows, supports local CJK IME composition directly in remote windows, and keeps clipboard text, images, and drag-and-drop files synchronized bidirectionally.
- **10 Languages & Stable / Beta Channels**: All four native clients and the website support **10 languages** (Simplified Chinese, Traditional Chinese, English, Japanese, Korean, German, Spanish, French, Portuguese (Brazil), Russian) with live switching; the Web Client supports Simplified Chinese and English. Switch between **Stable** and **Beta** update channels in Settings.
- **End-to-End Security**: TLS 1.3 + Ed25519 channel-bound authentication, zero-knowledge PIN proof (and WebRTC DTLS on Web), automatic brute-force lockout after repeated wrong passwords, trusted-device allowlists, and optional virtual display isolation.

---

## Self-Hosting

OpenUU works over the internet using the default public nodes. To run dedicated private signaling and relay servers, two deployment options are included:

1. **Cloudflare Workers + D1**: Zero-VPS serverless deployment on Cloudflare's free tier — see [`deploy/cloudflare-worker/README.md`](./deploy/cloudflare-worker/README.md).
2. **Docker Compose on a VPS**: Runs on a lightweight 1 vCPU / 1 GB server — see [`deploy/README.md`](./deploy/README.md).

For guided setup, open **Network & Logs** in the desktop app to copy the built-in AI deployment prompt into Claude Code, Cursor, or Antigravity.

---

## FAQ

- **Does the remote computer need OpenUU installed when I use the Web Client?**
  Yes. The Web Client is a zero-install controller; the Mac, Windows, or Android device you connect to must run OpenUU with Host Mode enabled (v0.8.0+ for direct WebRTC P2P upgrade).
- **What if I'm on Linux, ChromeOS, or an Intel Mac?**
  Use the [Browser Web Client](https://openuu.1kb.ren/web/) as your controller. Native macOS releases currently target Apple Silicon (`arm64`); Intel Mac and Linux desktop builds are tracked via Issues.
- **Why does my LAN session fall back to relay when Clash / Surge TUN mode is enabled?**
  Upgrade both Host and Client to **v0.8.0+**, which enumerates physical OS interfaces directly instead of relying only on the default TUN route. Also ensure macOS **Local Network** permission is allowed for OpenUU.
- **How do I try Beta builds or return to Stable?**
  Open **Settings → Updates → Update Channel** in any native client to switch between **Stable (Recommended)** and **Beta**. Beta builds display a `BETA` badge next to the version number and upgrade cleanly when a matching Stable release ships.

---

## Build from Source

OpenUU shares its transport and protocol core in Rust (`openuu-core`), paired with native platform UI and hardware media pipelines.

<details>
<summary><b>Show prerequisites, build commands, and repository layout</b></summary>

### Prerequisites
- **All platforms**: Rust toolchain (`rustup` / `cargo`)
- **macOS / iOS**: Xcode 15+ (Swift toolchain & iOS SDK)
- **Windows**: .NET 8 SDK (`x64`), optional [Inno Setup 6](https://jrsoftware.org/isinfo.php) to generate `Setup.exe` (skipped if not installed)
- **Android**: JDK 21, Android SDK & NDK (`ANDROID_HOME`)
- **Web Client**: `rustup target add wasm32-unknown-unknown`, `wasm-bindgen-cli`, and optional `wasm-opt` (`binaryen`)

### Build Commands

**macOS Client & Host**
```bash
./scripts/build-macos.sh
open ./build/OpenUU.app
```

**Windows Client & Host**
```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\build-windows.ps1
.\build\OpenUU-Windows\OpenUU.exe
# Installer (requires Inno Setup 6): .\build\OpenUU-Windows-x64-Setup.exe
# Portable:                          .\build\OpenUU-Windows-x64.zip
```

**Android Client & Host**
```bash
./scripts/build-android.sh
# Output: ./build/OpenUU-Android.apk (pass --all-abis for arm64-v8a + x86_64)
```

**iOS / iPadOS Client**
```bash
./scripts/build-ios.sh
# Output: ./build/OpenUUMobile-iOS.app and ./build/OpenUUMobile-Sim.app
# Pass --sim-only to build only the Simulator app
```

**Web Client (WASM Core)**
```bash
./scripts/build-web.sh
# Compiles crates/openuu-web into ./deploy/cloudflare-worker/public/web/pkg/
# Preview locally: python3 -m http.server 8080 -d deploy/cloudflare-worker/public
```

### Repository Structure
- `crates/openuu-core`: Cross-platform Rust core (multi-path racing transport, TLS 1.3 + Ed25519 auth, pure-Rust `str0m` WebRTC P2P Host upgrade)
- `crates/openuu-web`: WebAssembly (`wasm32-unknown-unknown`) client core (`iroh`, `rustls-rustcrypto`, RFC 9001 QUIC crypto, Protobuf codec)
- `crates/openuu-coord`: 9-digit device-code signaling server
- `crates/openuu-cli`: CLI connectivity testing and debugging tool
- `proto/openuu.proto`: Cross-platform Protobuf v3 control protocol (H.264 / HEVC)
- `apps/macos`: macOS app (SwiftUI + AppKit + ScreenCaptureKit + VideoToolbox)
- `apps/windows`: Windows app (.NET 8 WPF + Win32/DWM + DXGI + Media Foundation)
- `apps/ios`: iOS / iPadOS app (SwiftUI + UIKit + VideoToolbox)
- `apps/android`: Android app (Kotlin + Jetpack Compose + MediaCodec)
- `deploy/`: Docker Compose, Cloudflare Workers, website, and static Web Client (`deploy/cloudflare-worker/public/web/`)

</details>

---

## Feedback and License

If OpenUU is useful to you, consider giving it a Star on GitHub. Bug reports, platform requests (such as Linux), and technical proposals are welcome in [Issues](https://github.com/onekb/OpenUU/issues). For security and supply-chain audit reasons, external Pull Requests are not accepted (see [#5](https://github.com/onekb/OpenUU/issues/5)).

Released under the [MIT License](./LICENSE).

---

## Star History

<a href="https://www.star-history.com/#onekb/OpenUU&type=date">
 <picture>
   <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/chart?repos=onekb/OpenUU&type=date&theme=dark" />
   <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/chart?repos=onekb/OpenUU&type=date" />
   <img alt="Star History Chart" src="https://api.star-history.com/chart?repos=onekb/OpenUU&type=date" />
 </picture>
</a>
