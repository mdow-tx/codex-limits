#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ZIP="$ROOT/dist/Codex Limits.zip"
mkdir -p "$ROOT/.build/verification.noindex"
STAGING="$(mktemp -d "$ROOT/.build/verification.noindex/check.XXXXXX")"
trap 'rm -rf "$STAGING"' EXIT

unzip -tq "$ZIP"
ditto -x -k "$ZIP" "$STAGING"
APP="$STAGING/Codex Limits.app"
test -x "$APP/Contents/MacOS/Codex Limits"
codesign --verify --deep --strict "$APP"
EXPECTED=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$ROOT/Sources/CodexLimitsApp/Info.plist")
ACTUAL=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$APP/Contents/Info.plist")
test "$EXPECTED" = "$ACTUAL"
test "$(/usr/libexec/PlistBuddy -c 'Print :LSUIElement' "$APP/Contents/Info.plist")" = true

# Packaging must not leave launchable release copies behind.
test -z "$(find "$ROOT/dist" "$ROOT/.build/packaging.noindex" -name '*.app' -prune -print)"
printf 'Package verified: version %s; signature valid; no leftover release bundles.\n' "$ACTUAL"
