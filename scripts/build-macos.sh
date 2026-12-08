#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_VERSION="$(tr -d '[:space:]' < "$ROOT_DIR/VERSION" 2>/dev/null || echo "0.9.0")"
APP_BUILD="900"

# arm64 stays the default; set OPENUU_MAC_ARCH=x86_64 to cross-compile an Intel build.
OPENUU_MAC_ARCH="${OPENUU_MAC_ARCH:-arm64}"
case "$OPENUU_MAC_ARCH" in
  arm64)
    CORE_LIB_DIR="../../target/release"
    SWIFT_CACHE_DIR="/tmp/openuu-spm-cache"
    CARGO_ARCH_FLAGS=()
    SWIFT_ARCH_FLAGS=()
    APP_DIR="$ROOT_DIR/build/OpenUU.app"
    ;;
  x86_64)
    CORE_LIB_DIR="../../target/x86_64-apple-darwin/release"
    SWIFT_CACHE_DIR="/tmp/openuu-spm-cache-x86_64"
    CARGO_ARCH_FLAGS=(--target x86_64-apple-darwin)
    SWIFT_ARCH_FLAGS=(--arch x86_64 --scratch-path /tmp/openuu-spm-scratch-x86_64)
    APP_DIR="$ROOT_DIR/build/OpenUU-x86_64.app"
    ;;
  *)
    echo "ERROR: OPENUU_MAC_ARCH must be arm64 or x86_64 (got: $OPENUU_MAC_ARCH)" >&2
    exit 2
    ;;
esac
export OPENUU_CORE_LIB_DIR="$CORE_LIB_DIR"
# Keep native objects aligned with LSMinimumSystemVersion in Info.plist.
export MACOSX_DEPLOYMENT_TARGET="${MACOSX_DEPLOYMENT_TARGET:-14.0}"

export PATH="$HOME/.rustup/toolchains/stable-aarch64-apple-darwin/bin:$HOME/.cargo/bin:$PATH"
if [ "$OPENUU_MAC_ARCH" = "arm64" ]; then
  CLANG_CACHE_DIR="/tmp/openuu-clang-cache"
else
  CLANG_CACHE_DIR="/tmp/openuu-clang-cache-x86_64"
fi
export CLANG_MODULE_CACHE_PATH="${CLANG_MODULE_CACHE_PATH:-$CLANG_CACHE_DIR}"

if [ -f "$ROOT_DIR/.env.local" ]; then
  set -a
  # shellcheck disable=SC1091
  . "$ROOT_DIR/.env.local"
  set +a
fi

echo "==> 1/3 Building openuu-core (Rust release staticlib for $OPENUU_MAC_ARCH)..."
cargo build --manifest-path "$ROOT_DIR/Cargo.toml" -p openuu-core --release --offline ${CARGO_ARCH_FLAGS[@]+"${CARGO_ARCH_FLAGS[@]}"}

echo "==> 2/3 Building OpenUUApp (macOS Swift release for $OPENUU_MAC_ARCH)..."
SWIFT_BUILD_ARGS=(
  --disable-sandbox
  --cache-path "$SWIFT_CACHE_DIR"
  --package-path "$ROOT_DIR/apps/macos"
  -c release
  ${SWIFT_ARCH_FLAGS[@]+"${SWIFT_ARCH_FLAGS[@]}"}
)
swift build "${SWIFT_BUILD_ARGS[@]}"

BIN_PATH="$(swift build "${SWIFT_BUILD_ARGS[@]}" --show-bin-path)/OpenUUApp"

echo "==> 3/3 Packaging standalone $APP_DIR ..."
rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS" \
  "$APP_DIR/Contents/Resources/zh-Hans.lproj" \
  "$APP_DIR/Contents/Resources/zh-Hant.lproj" \
  "$APP_DIR/Contents/Resources/en.lproj" \
  "$APP_DIR/Contents/Resources/ja.lproj" \
  "$APP_DIR/Contents/Resources/ko.lproj" \
  "$APP_DIR/Contents/Resources/de.lproj" \
  "$APP_DIR/Contents/Resources/es.lproj" \
  "$APP_DIR/Contents/Resources/fr.lproj" \
  "$APP_DIR/Contents/Resources/pt-BR.lproj" \
  "$APP_DIR/Contents/Resources/ru.lproj"
cp "$BIN_PATH" "$APP_DIR/Contents/MacOS/OpenUU"
if [ -f "$ROOT_DIR/apps/macos/Resources/AppIcon.icns" ]; then
  cp "$ROOT_DIR/apps/macos/Resources/AppIcon.icns" "$APP_DIR/Contents/Resources/AppIcon.icns"
fi
if [ -f "$ROOT_DIR/apps/macos/Resources/AppIcon.png" ]; then
  cp "$ROOT_DIR/apps/macos/Resources/AppIcon.png" "$APP_DIR/Contents/Resources/AppIcon.png"
fi
if [ -f "$ROOT_DIR/apps/macos/Resources/BrandMark.png" ]; then
  cp "$ROOT_DIR/apps/macos/Resources/BrandMark.png" "$APP_DIR/Contents/Resources/BrandMark.png"
fi

cat > "$APP_DIR/Contents/Resources/zh-Hans.lproj/InfoPlist.strings" << 'EOF'
"CFBundleDisplayName" = "OpenUU";
"CFBundleName" = "OpenUU";
"NSLocalNetworkUsageDescription" = "OpenUU 需要在局域网内自动发现并连接你的另一台 Mac。";
"NSScreenCaptureUsageDescription" = "OpenUU 需要屏幕录制权限以实时捕获你选择的单个应用窗口。";
"NSAudioCaptureUsageDescription" = "OpenUU 需要系统音频采集权限，以便在远控时将应用声音传到控制端并自动静音被控电脑外放。";
EOF

cat > "$APP_DIR/Contents/Resources/zh-Hant.lproj/InfoPlist.strings" << 'EOF'
"CFBundleDisplayName" = "OpenUU";
"CFBundleName" = "OpenUU";
"NSLocalNetworkUsageDescription" = "OpenUU 需要在區域網路內自動發現並連接你的另一台 Mac。";
"NSScreenCaptureUsageDescription" = "OpenUU 需要螢幕錄製權限以即時擷取你選擇的單個應用程式視窗。";
"NSAudioCaptureUsageDescription" = "OpenUU 需要系統音訊擷取權限，以便在遠端控制時將應用程式聲音傳至控制端並自動靜音被控電腦喇叭。";
EOF

cat > "$APP_DIR/Contents/Resources/en.lproj/InfoPlist.strings" << 'EOF'
"CFBundleDisplayName" = "OpenUU";
"CFBundleName" = "OpenUU";
"NSLocalNetworkUsageDescription" = "OpenUU needs local network access to discover and connect to your other Mac.";
"NSScreenCaptureUsageDescription" = "OpenUU needs Screen Recording permission to stream the application windows you select.";
"NSAudioCaptureUsageDescription" = "OpenUU needs System Audio Recording permission to stream remote app audio and mute the host speaker while connected.";
EOF

cat > "$APP_DIR/Contents/Resources/ja.lproj/InfoPlist.strings" << 'EOF'
"CFBundleDisplayName" = "OpenUU";
"CFBundleName" = "OpenUU";
"NSLocalNetworkUsageDescription" = "OpenUU が同一ネットワーク上の他の Mac を自動検出し接続するために、ローカルネットワークへのアクセスが必要です。";
"NSScreenCaptureUsageDescription" = "OpenUU が選択した単一アプリウィンドウをリアルタイムにキャプチャするため、画面収録権限が必要です。";
"NSAudioCaptureUsageDescription" = "リモート操作中にアプリの音声を操作側へ送信し、ホスト側のスピーカーを自動ミュートするため、システムオーディオ録音権限が必要です。";
EOF

cat > "$APP_DIR/Contents/Resources/ko.lproj/InfoPlist.strings" << 'EOF'
"CFBundleDisplayName" = "OpenUU";
"CFBundleName" = "OpenUU";
"NSLocalNetworkUsageDescription" = "OpenUU가 로컬 네트워크에서 다른 Mac을 자동으로 찾고 연결하려면 로컬 네트워크 접근 권한이 필요합니다.";
"NSScreenCaptureUsageDescription" = "OpenUU가 선택한 개별 앱 창을 실시간으로 전송하려면 화면 기록 권한이 필요합니다.";
"NSAudioCaptureUsageDescription" = "원격 제어 중 앱 오디오를 컨트롤러로 전송하고 호스트 스피커를 자동 음소거하려면 시스템 오디오 녹음 권한이 필요합니다.";
EOF

cat > "$APP_DIR/Contents/Resources/de.lproj/InfoPlist.strings" << 'EOF'
"CFBundleDisplayName" = "OpenUU";
"CFBundleName" = "OpenUU";
"NSLocalNetworkUsageDescription" = "OpenUU benötigt Zugriff auf das lokale Netzwerk, um deinen anderen Mac zu finden und zu verbinden.";
"NSScreenCaptureUsageDescription" = "OpenUU benötigt die Berechtigung „Bildschirmaufnahme“, um ausgewählte App-Fenster live zu übertragen.";
"NSAudioCaptureUsageDescription" = "OpenUU benötigt die Berechtigung „Systemaudioaufnahme“, um App-Audio zu übertragen und den Host-Lautsprecher während der Verbindung stummzuschalten.";
EOF

cat > "$APP_DIR/Contents/Resources/es.lproj/InfoPlist.strings" << 'EOF'
"CFBundleDisplayName" = "OpenUU";
"CFBundleName" = "OpenUU";
"NSLocalNetworkUsageDescription" = "OpenUU necesita acceso a la red local para detectar y conectarse a tu otro Mac.";
"NSScreenCaptureUsageDescription" = "OpenUU necesita permiso de Grabación de pantalla para transmitir las ventanas de aplicaciones que selecciones.";
"NSAudioCaptureUsageDescription" = "OpenUU necesita permiso de Grabación de audio del sistema para transmitir el sonido remoto y silenciar el altavoz del anfitrión mientras está conectado.";
EOF

cat > "$APP_DIR/Contents/Resources/fr.lproj/InfoPlist.strings" << 'EOF'
"CFBundleDisplayName" = "OpenUU";
"CFBundleName" = "OpenUU";
"NSLocalNetworkUsageDescription" = "OpenUU a besoin d'accéder au réseau local pour découvrir et se connecter à votre autre Mac.";
"NSScreenCaptureUsageDescription" = "OpenUU a besoin de l'autorisation d'enregistrement de l'écran pour diffuser les fenêtres d'applications que vous sélectionnez.";
"NSAudioCaptureUsageDescription" = "OpenUU a besoin de l'autorisation d'enregistrement audio système pour diffuser le son des applications à distance et couper le haut-parleur de l'hôte pendant la connexion.";
EOF

cat > "$APP_DIR/Contents/Resources/pt-BR.lproj/InfoPlist.strings" << 'EOF'
"CFBundleDisplayName" = "OpenUU";
"CFBundleName" = "OpenUU";
"NSLocalNetworkUsageDescription" = "O OpenUU precisa de acesso à rede local para descobrir e conectar-se ao seu outro Mac.";
"NSScreenCaptureUsageDescription" = "O OpenUU precisa da permissão de Gravação de Tela para transmitir as janelas de aplicativos selecionadas.";
"NSAudioCaptureUsageDescription" = "O OpenUU precisa da permissão de Gravação de Áudio do Sistema para transmitir o áudio remoto do app e silenciar o alto-falante do host durante a conexão.";
EOF

cat > "$APP_DIR/Contents/Resources/ru.lproj/InfoPlist.strings" << 'EOF'
"CFBundleDisplayName" = "OpenUU";
"CFBundleName" = "OpenUU";
"NSLocalNetworkUsageDescription" = "OpenUU требуется доступ к локальной сети для обнаружения и подключения к другим вашим Mac.";
"NSScreenCaptureUsageDescription" = "OpenUU требуется разрешение на запись экрана для трансляции выбранных окон приложений.";
"NSAudioCaptureUsageDescription" = "OpenUU требуется доступ к системному аудио, чтобы передавать звук приложений и отключать динамики хоста во время сеанса.";
EOF

cat > "$APP_DIR/Contents/Info.plist" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleLocalizations</key>
    <array>
        <string>en</string>
        <string>zh-Hans</string>
        <string>zh-Hant</string>
        <string>ja</string>
        <string>ko</string>
        <string>de</string>
        <string>es</string>
        <string>fr</string>
        <string>pt-BR</string>
        <string>ru</string>
    </array>
    <key>CFBundleExecutable</key>
    <string>OpenUU</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>LSHasLocalizedDisplayName</key>
    <true/>
    <key>CFBundleIdentifier</key>
    <string>ren.onekb.openuu</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>OpenUU</string>
    <key>CFBundleDisplayName</key>
    <string>OpenUU</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>${APP_VERSION}</string>
    <key>CFBundleVersion</key>
    <string>${APP_BUILD}</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSLocalNetworkUsageDescription</key>
    <string>OpenUU needs local network access to discover and connect to your other Mac.</string>
    <key>NSBonjourServices</key>
    <array>
        <string>_openuu._udp</string>
    </array>
    <key>NSScreenCaptureUsageDescription</key>
    <string>OpenUU needs Screen Recording permission to stream the application windows you select.</string>
    <key>NSAudioCaptureUsageDescription</key>
    <string>OpenUU needs System Audio Recording permission to stream remote app audio and mute the host speaker while connected.</string>
</dict>
</plist>
EOF

SIGN_ID="${OPENUU_CODESIGN_IDENTITY:-}"
if [ -z "$SIGN_ID" ]; then
  IDENTITIES="$(security find-identity -v -p codesigning 2>/dev/null || true)"
  SIGN_ID="$(printf '%s\n' "$IDENTITIES" | sed -n 's/.*"\(Developer ID Application:[^"]*\)".*/\1/p' | head -n 1)"
  if [ -z "$SIGN_ID" ]; then
    SIGN_ID="$(printf '%s\n' "$IDENTITIES" | sed -n 's/.*"\(Apple Development:[^"]*\)".*/\1/p' | head -n 1)"
  fi
  if [ -z "$SIGN_ID" ] && printf '%s\n' "$IDENTITIES" | grep -q "OpenUU Local Signer"; then
    SIGN_ID="OpenUU Local Signer"
  fi
fi

if [ -n "$SIGN_ID" ]; then
  echo "==> Signing with persistent certificate: $SIGN_ID"
  codesign --force --deep --sign "$SIGN_ID" "$APP_DIR"
else
  echo "==> WARNING: No persistent code-signing certificate found; falling back to ad-hoc signing (TCC permissions will reset on rebuild)."
  codesign --force --deep --sign - "$APP_DIR"
fi

echo "==> Done! Standalone $OPENUU_MAC_ARCH app created at:"
echo "    $APP_DIR"
echo "    Double-click it in Finder, drag to /Applications, or copy to your other Mac."
