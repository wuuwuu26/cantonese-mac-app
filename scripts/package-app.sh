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
