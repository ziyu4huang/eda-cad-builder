#!/usr/bin/env bash
# Build the llama-bar menu bar app and install it as a login item (launchd agent).
#   bin/build-bar.sh            build + install as ~/Applications/llama-bar.app + start now
#   bin/build-bar.sh --build    build only into _builds/llama-bar/llama-bar.app (no install)
#   bin/build-bar.sh --remove   stop and uninstall the login item
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
label="com.dsh.llama-bar"
plist="$HOME/Library/LaunchAgents/$label.plist"
log_dir="$HOME/Library/Logs/llama-srvd"
app_dir="$HOME/Applications"
case "${1:-}" in --remove) launchctl bootout "gui/$(id -u)/$label" 2>/dev/null || true; rm -f "$plist"; echo "removed $label"; exit 0 ;; esac

swiftc="${SWIFTC:-$(xcrun --find swiftc 2>/dev/null || true)}"
[ -n "$swiftc" ] || { echo "swiftc not found (Xcode command line tools required)"; exit 1; }
# The host may be newer than the toolchain's implicit target knows (seen: macOS 27.0.1 -> "unable to
# load standard library for target arm64-apple-macosx27.0.0"); pin SDK + deployment target explicitly.
sdk="$(xcrun --sdk macosx --show-sdk-path)"
target="${LLAMA_BAR_TARGET:-arm64-apple-macosx15.0}"
version="$(python3 -c 'import json;print(json.load(open("'"$here"'/package.json"))["version"])' 2>/dev/null || echo 0.1.0)"

bundle="$here/../../_builds/llama-bar/llama-bar.app"
rm -rf "$bundle"; mkdir -p "$bundle/Contents/MacOS"
"$swiftc" -O -sdk "$sdk" -target "$target" -framework AppKit "$here/bar/main.swift" -o "$bundle/Contents/MacOS/llama-bar"
cat > "$bundle/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>llama-bar</string>
  <key>CFBundleDisplayName</key><string>llama-bar</string>
  <key>CFBundleIdentifier</key><string>$label</string>
  <key>CFBundleVersion</key><string>$version</string>
  <key>CFBundleShortVersionString</key><string>$version</string>
  <key>CFBundleExecutable</key><string>llama-bar</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>LSMinimumSystemVersion</key><string>15.0</string>
  <key>LSUIElement</key><true/>
  <key>NSHighResolutionCapable</key><true/>
</dict></plist>
EOF
if [ -f "$here/icon.svg" ] && command -v rsvg-convert >/dev/null 2>&1; then   # optional icon
  mkdir -p "$bundle/Contents/Resources"
  rsvg-convert -w 512 -h 512 "$here/icon.svg" -o "$bundle/Contents/Resources/icon.png" \
    && { mkdir -p "$bundle/Contents/Resources/icon.iconset"; for s in 16 32 128 256 512; do sips -z $s $s "$bundle/Contents/Resources/icon.png" --out "$bundle/Contents/Resources/icon.iconset/icon_${s}x${s}.png" >/dev/null; done; iconutil -c icns "$bundle/Contents/Resources/icon.iconset" -o "$bundle/Contents/Resources/icon.icns" 2>/dev/null; }
fi
plutil -lint "$bundle/Contents/Info.plist" >/dev/null
echo "built $bundle/Contents/MacOS/llama-bar ($(stat -f '%z bytes' "$bundle/Contents/MacOS/llama-bar"))"   # never execute it here: it has no CLI mode, it just runs the app
[ "${1:-}" = "--build" ] && exit 0

mkdir -p "$app_dir" "$log_dir" "$(dirname "$plist")"
launchctl bootout "gui/$(id -u)/$label" 2>/dev/null || true   # stop first: a running binary cannot be overwritten
sleep 1
rm -rf "$app_dir/llama-bar.app"; cp -R "$bundle" "$app_dir/llama-bar.app"
cat > "$plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$label</string>
  <key>ProgramArguments</key><array><string>$app_dir/llama-bar.app/Contents/MacOS/llama-bar</string></array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
  <key>ThrottleInterval</key><integer>10</integer>
  <key>ProcessType</key><string>Interactive</string>
  <key>StandardOutPath</key><string>$log_dir/bar.log</string>
  <key>StandardErrorPath</key><string>$log_dir/bar.log</string>
</dict></plist>
EOF
plutil -lint "$plist" >/dev/null
launchctl bootstrap "gui/$(id -u)" "$plist"
echo "installed $label -> $app_dir/llama-bar.app (login item $plist)"
