#!/bin/bash
# Build the native AppleScript app locally; does not modify the desktop.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$ROOT/build"
APP="$OUT/桌面整理.app"
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
mkdir -p "$OUT"
sed 's/^on run argv$/on run\n    set argv to {}/' "$ROOT/src/organizer.applescript" > "$STAGE/App.applescript"
osacompile -o "$STAGE/桌面整理.app" "$STAGE/App.applescript"
BUNDLE="$STAGE/桌面整理.app"
PLIST="$BUNDLE/Contents/Info.plist"
PB=/usr/libexec/PlistBuddy
set_plist() {
  "$PB" -c "Set :$1 $2" "$PLIST" >/dev/null 2>&1 || "$PB" -c "Add :$1 string $2" "$PLIST"
}
set_plist CFBundleIdentifier com.yimo.desktoporganizer
set_plist CFBundleDisplayName 桌面整理
set_plist CFBundleName 桌面整理
set_plist CFBundleVersion 3.1
set_plist NSAppleEventsUsageDescription '仅通过访达调整桌面图标位置，不移动文件。'
set_plist CFBundleIconFile Organizer
# Use the included full-resolution icon. Remove the template icon asset name so it
# cannot take priority over the custom ICNS.
"$PB" -c 'Delete :CFBundleIconName' "$PLIST" >/dev/null 2>&1 || true
cp "$ROOT/assets/Organizer.icns" "$BUNDLE/Contents/Resources/Organizer.icns"
# Compile the app icon asset catalog for current macOS when the full Xcode toolchain is available.
if xcrun --find actool >/dev/null 2>&1 && xcrun --find python3 >/dev/null 2>&1; then
  CATALOG="$STAGE/Assets.xcassets"
  ICONSET="$CATALOG/Organizer.appiconset"
  mkdir -p "$ICONSET" "$STAGE/compiled"
  for n in 16 32 128 256 512; do
    sips -z "$n" "$n" "$ROOT/assets/Organizer.png" --out "$ICONSET/icon_${n}x${n}.png" >/dev/null
    m=$((n*2))
    sips -z "$m" "$m" "$ROOT/assets/Organizer.png" --out "$ICONSET/icon_${n}x${n}@2x.png" >/dev/null
  done
  xcrun python3 - "$CATALOG" <<'PY'
import json, sys
from pathlib import Path
p = Path(sys.argv[1])
(p / "Contents.json").write_text(json.dumps({"info":{"author":"xcode","version":1}}))
icons = [{"size":f"{n}x{n}","idiom":"mac","scale":f"{s}x","filename":f"icon_{n}x{n}{'@2x' if s==2 else ''}.png"} for n in (16,32,128,256,512) for s in (1,2)]
(p / "Organizer.appiconset" / "Contents.json").write_text(json.dumps({"info":{"author":"xcode","version":1},"images":icons}))
PY
  if xcrun actool "$CATALOG" --compile "$STAGE/compiled" --platform macosx --minimum-deployment-target 13.0 --app-icon Organizer --output-partial-info-plist "$STAGE/partial.plist" --output-format human-readable-text >/dev/null 2>&1 && [ -f "$STAGE/compiled/Assets.car" ]; then
    cp "$STAGE/compiled/Assets.car" "$BUNDLE/Contents/Resources/Assets.car"
    set_plist CFBundleIconName Organizer
  fi
fi
plutil -lint "$PLIST" >/dev/null
codesign --force --sign - "$BUNDLE"
codesign --verify --strict "$BUNDLE"
if [ -e "$APP" ]; then
  echo "Build already exists: $APP. Remove or rename it before rebuilding." >&2
  exit 1
fi
ditto "$BUNDLE" "$APP"
echo "Built: $APP"
echo "Drag this app into Applications to install. Run once to allow Finder automation."
