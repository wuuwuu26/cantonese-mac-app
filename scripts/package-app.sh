#!/usr/bin/env bash
# Build a release binary and assemble a double-clickable CantoneseMac.app.
#
# Usage:
#   ./scripts/package-app.sh [output-directory]
#
# The script builds with SwiftPM, then creates a minimal .app bundle containing
# the executable, the SwiftPM-generated resource bundle (so the bundled word
# list and scenarios remain available), and an Info.plist.
set -euo pipefail

# Resolve the repository root regardless of where the script is invoked from.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$REPO_ROOT"

OUTPUT_DIR="${1:-$REPO_ROOT}"
APP_NAME="CantoneseMac"
APP_BUNDLE="$OUTPUT_DIR/$APP_NAME.app"
CONTENTS="$APP_BUNDLE/Contents"
MACOS_DIR="$CONTENTS/MacOS"
RESOURCES_DIR="$CONTENTS/Resources"
RESOURCE_BUNDLE_NAME="CantoneseMac_CantoneseCore.bundle"

echo "==> Building release binary..."
swift build -c release

RELEASE_BIN="$REPO_ROOT/.build/release/$APP_NAME"
if [[ ! -x "$RELEASE_BIN" ]]; then
    echo "error: expected release binary at $RELEASE_BIN" >&2
    exit 1
fi

echo "==> Assembling $APP_BUNDLE"
rm -rf "$APP_BUNDLE"
mkdir -p "$MACOS_DIR" "$RESOURCES_DIR"

# Copy the actual SwiftPM binary under a neutral name.
cp "$RELEASE_BIN" "$MACOS_DIR/${APP_NAME}-real"
chmod +x "$MACOS_DIR/${APP_NAME}-real"

# A tiny launcher makes Bundle.main.bundleURL resolve to the .app root, which
# is where the generated resource bundle (and Bundle.module) expects to find
# its data. It also sets a sensible bundle identifier for SwiftData storage.
cat > "$MACOS_DIR/$APP_NAME" <<EOF
#!/bin/sh
export BUNDLE_IDENTIFIER="com.cantonese.learning.mac"
SCRIPT_DIR="\$(cd "\$(dirname "\$0")" && pwd)"
exec "\$SCRIPT_DIR/${APP_NAME}-real" "\$@"
EOF
chmod +x "$MACOS_DIR/$APP_NAME"

# Copy the SwiftPM-generated resource bundle to the .app root. Bundle.module
# resolves from Bundle.main.bundleURL, so this keeps words.json and
# scenarios.json available even after the .app is moved elsewhere.
GENERATED_BUNDLE="$(find "$REPO_ROOT/.build" -type d -name "$RESOURCE_BUNDLE_NAME" -path "*release*" | head -n 1)"
if [[ -n "$GENERATED_BUNDLE" ]]; then
    cp -R "$GENERATED_BUNDLE" "$APP_BUNDLE/$RESOURCE_BUNDLE_NAME"
    echo "==> Copied resource bundle $RESOURCE_BUNDLE_NAME"
else
    echo "warning: generated resource bundle not found; app content may be empty" >&2
fi

# Copy the app icon (generate .icns from Assets/AppIcon.png if needed).
ICON_PNG="$REPO_ROOT/Assets/AppIcon.png"
ICON_ICNS="$REPO_ROOT/Assets/AppIcon.icns"
if [[ -f "$ICON_PNG" ]]; then
    if [[ ! -f "$ICON_ICNS" || "$ICON_PNG" -nt "$ICON_ICNS" ]]; then
        ICONSET="$(mktemp -d)/AppIcon.iconset"
        mkdir -p "$ICONSET"
        for s in 16 32 128 256 512; do
            sips -z "$s" "$s" "$ICON_PNG" --out "$ICONSET/icon_${s}x${s}.png" >/dev/null 2>&1
        done
        sips -z 32 32 "$ICON_PNG" --out "$ICONSET/icon_16x16@2x.png" >/dev/null 2>&1
        sips -z 64 64 "$ICON_PNG" --out "$ICONSET/icon_32x32@2x.png" >/dev/null 2>&1
        sips -z 256 256 "$ICON_PNG" --out "$ICONSET/icon_128x128@2x.png" >/dev/null 2>&1
        sips -z 512 512 "$ICON_PNG" --out "$ICONSET/icon_256x256@2x.png" >/dev/null 2>&1
        sips -z 1024 1024 "$ICON_PNG" --out "$ICONSET/icon_512x512@2x.png" >/dev/null 2>&1
        iconutil -c icns "$ICONSET" -o "$ICON_ICNS"
        rm -rf "$(dirname "$ICONSET")"
    fi
    mkdir -p "$CONTENTS/Resources"
    cp "$ICON_ICNS" "$CONTENTS/Resources/AppIcon.icns"
    echo "==> Copied app icon AppIcon.icns"
fi

cat > "$CONTENTS/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleIdentifier</key>
    <string>com.cantonese.learning.mac</string>
    <key>CFBundleName</key>
    <string>$APP_NAME</string>
    <key>CFBundleDisplayName</key>
    <string>粤语学习</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon.icns</string>
    <key>CFBundleExecutable</key>
    <string>$APP_NAME</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
</dict>
</plist>
EOF

echo "==> Done. App bundle: $APP_BUNDLE"
