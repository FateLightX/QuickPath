#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_DIR="$ROOT_DIR/build"
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"

xcodebuild \
  -project "$ROOT_DIR/QuickPath.xcodeproj" \
  -scheme QuickPath \
  -configuration Debug \
  -derivedDataPath "$BUILD_DIR" \
  -only-testing:QuickPathCoreTests \
  CODE_SIGNING_ALLOWED=NO \
  test
