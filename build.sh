#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
PRODUCT_NAME="MatrixScreenSaver"
BUILD_DIR="$ROOT_DIR/build"
BUNDLE_DIR="$BUILD_DIR/$PRODUCT_NAME.saver"
CONTENTS_DIR="$BUNDLE_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"
SOURCE_DIR="$ROOT_DIR/Sources/$PRODUCT_NAME"
INPUT_RESOURCES_DIR="$ROOT_DIR/Resources"
VERSION_FILE="$ROOT_DIR/VERSION"

if [[ ! -s "$VERSION_FILE" ]]; then
  echo "VERSION file is missing or empty." >&2
  exit 1
fi

BUNDLE_VERSION="$(tr -d '[:space:]' < "$VERSION_FILE")"
if [[ ! "$BUNDLE_VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ || -L "$BUILD_DIR" ]]; then
  echo "Expected a semantic version and a local build directory." >&2
  exit 1
fi

rm -rf "$BUNDLE_DIR"
mkdir -p "$MACOS_DIR" "$RESOURCES_DIR"

swiftc \
  -target arm64-apple-macosx15.0 -O \
  -parse-as-library \
  -module-name "$PRODUCT_NAME" \
  -emit-library \
  -Xlinker -bundle \
  -o "$MACOS_DIR/$PRODUCT_NAME" \
  -framework Foundation \
  -framework AppKit \
  -framework ScreenSaver \
  "$SOURCE_DIR/TerminalSupport.swift" \
  "$SOURCE_DIR/MatrixScreenSaverOptions.swift" \
  "$SOURCE_DIR/Xorshift64.swift" \
  "$SOURCE_DIR/NeoMessageScene.swift" \
  "$SOURCE_DIR/MatrixRendererLimits.swift" \
  "$SOURCE_DIR/NativeMatrixRenderer.swift" \
  "$SOURCE_DIR/ScreenSyncCoordinator.swift" \
  "$SOURCE_DIR/MetalGlyphRasterizer.swift" \
  "$SOURCE_DIR/MatrixScreenSaverView.swift"

cp "$INPUT_RESOURCES_DIR/Info.plist" "$CONTENTS_DIR/Info.plist"
cp -R "$INPUT_RESOURCES_DIR/Fonts" "$RESOURCES_DIR/Fonts"
# System Settings looks for these names; missing artwork must fail packaging.
cp "$INPUT_RESOURCES_DIR/thumbnail.png" "$INPUT_RESOURCES_DIR/thumbnail@2x.png" "$RESOURCES_DIR/"
if command -v /usr/libexec/PlistBuddy >/dev/null 2>&1; then
  /usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $BUNDLE_VERSION" "$CONTENTS_DIR/Info.plist"
  /usr/libexec/PlistBuddy -c "Set :CFBundleVersion $BUNDLE_VERSION" "$CONTENTS_DIR/Info.plist"
fi

chmod +x "$MACOS_DIR/$PRODUCT_NAME"

if command -v plutil >/dev/null 2>&1; then
  plutil -lint "$CONTENTS_DIR/Info.plist" >/dev/null
fi

codesign --force --sign - "$BUNDLE_DIR"
codesign --verify --deep --strict "$BUNDLE_DIR"

/bin/bash "$ROOT_DIR/Tests/standalone.sh"
echo "Built $BUNDLE_DIR"
