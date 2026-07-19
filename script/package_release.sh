#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_NAME="QuickPath"
BUILD_DIR="$ROOT_DIR/build"
BUILT_APP="$BUILD_DIR/Build/Products/Release/$APP_NAME.app"
DIST_DIR="$ROOT_DIR/dist"
APP_BUNDLE="$DIST_DIR/$APP_NAME.app"

export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"

pkill -x "$APP_NAME" >/dev/null 2>&1 || true

xcodebuild \
  -project "$ROOT_DIR/QuickPath.xcodeproj" \
  -scheme "$APP_NAME" \
  -configuration Release \
  -derivedDataPath "$BUILD_DIR" \
  CODE_SIGNING_ALLOWED=NO \
  build

mkdir -p "$DIST_DIR"
rm -rf "$APP_BUNDLE"
ditto "$BUILT_APP" "$APP_BUNDLE"

# Preserve dependency resource bundles; only strip top-level app lproj.
if [[ -d "$APP_BUNDLE/Contents/Resources" ]]; then
  find "$APP_BUNDLE/Contents/Resources" \
    -maxdepth 1 \
    -type d \
    -name '*.lproj' \
    ! -name 'zh-Hans.lproj' \
    -exec rm -rf {} +
fi

find "$APP_BUNDLE/Contents/Frameworks" -mindepth 1 -maxdepth 1 -print0 2>/dev/null \
  | xargs -0 -I{} codesign --force --sign - "{}"

if [[ -d "$APP_BUNDLE/Contents/PlugIns/QuickPathFinderExtension.appex" ]]; then
  find "$APP_BUNDLE/Contents/PlugIns/QuickPathFinderExtension.appex/Contents/Frameworks" \
    -mindepth 1 -maxdepth 1 -print0 2>/dev/null \
    | xargs -0 -I{} codesign --force --sign - "{}"
  find "$APP_BUNDLE/Contents/PlugIns/QuickPathFinderExtension.appex/Contents/MacOS" \
    -type f -name '*.dylib' -print0 2>/dev/null \
    | xargs -0 -I{} codesign --force --sign - "{}"
  codesign --force --sign - \
    --entitlements "$ROOT_DIR/QuickPathFinderExtension/QuickPathFinderExtension.entitlements" \
    "$APP_BUNDLE/Contents/PlugIns/QuickPathFinderExtension.appex"
fi

find "$APP_BUNDLE/Contents/MacOS" -type f -name '*.dylib' -print0 2>/dev/null \
  | xargs -0 -I{} codesign --force --sign - "{}"

codesign --force --sign - \
  --entitlements "$ROOT_DIR/QuickPath/QuickPath.entitlements" \
  "$APP_BUNDLE"

if [[ ! -d "$APP_BUNDLE/Contents/Resources/ShortcutRecorder_ShortcutRecorder.bundle" ]]; then
  echo "error: ShortcutRecorder resource bundle missing" >&2
  exit 1
fi

VERSION="$(
  /usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' \
    "$APP_BUNDLE/Contents/Info.plist"
)"
BUILD="$(
  /usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' \
    "$APP_BUNDLE/Contents/Info.plist"
)"

ZIP_NAME="QuickPath-${VERSION}-macOS.zip"
(
  cd "$DIST_DIR"
  rm -f "$ZIP_NAME"
  ditto -c -k --sequesterRsrc --keepParent "$APP_NAME.app" "$ZIP_NAME"
)

echo "Packed dist/${ZIP_NAME} (version ${VERSION}, build ${BUILD})"
shasum -a 256 "$DIST_DIR/$ZIP_NAME"
