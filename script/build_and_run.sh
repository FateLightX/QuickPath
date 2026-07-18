#!/usr/bin/env bash
set -euo pipefail

MODE="${1:-run}"
APP_NAME="QuickPath"
BUNDLE_ID="wang.jianing.app.QuickPath"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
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

find "$APP_BUNDLE" -type d -name '*.lproj' ! -name 'zh-Hans.lproj' -prune \
  -exec rm -rf {} +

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

open_app() {
  /usr/bin/open -n "$APP_BUNDLE"
}

case "$MODE" in
  run)
    open_app
    ;;
  --debug|debug)
    lldb -- "$APP_BUNDLE/Contents/MacOS/$APP_NAME"
    ;;
  --logs|logs)
    open_app
    /usr/bin/log stream --info --style compact --predicate "process == \"$APP_NAME\""
    ;;
  --telemetry|telemetry)
    open_app
    /usr/bin/log stream --info --style compact --predicate "subsystem == \"$BUNDLE_ID\""
    ;;
  --verify|verify)
    open_app
    sleep 2
    pgrep -x "$APP_NAME" >/dev/null
    ;;
  *)
    echo "usage: $0 [run|--debug|--logs|--telemetry|--verify]" >&2
    exit 2
    ;;
esac
