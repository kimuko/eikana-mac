#!/bin/zsh
# dist/英かな.app を作る。SIGN_ID に Developer ID を渡すと配布用の署名になる。
set -euo pipefail
cd "${0:A:h}/.."
BUNDLE_ID=${BUNDLE_ID:-io.github.kimuko.eikana}
VERSION=${VERSION:-1.0.0}
SIGN_ID=${SIGN_ID:--}
APP="dist/英かな.app"

swift build -c release
BIN=$(swift build -c release --show-bin-path)
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN/Eikana" "$APP/Contents/MacOS/Eikana"
"$BIN/MakeIcon" dist/AppIcon.iconset
iconutil -c icns dist/AppIcon.iconset -o "$APP/Contents/Resources/AppIcon.icns"
cat > "$APP/Contents/Info.plist" <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleDevelopmentRegion</key><string>ja</string>
<key>CFBundleIdentifier</key><string>$BUNDLE_ID</string>
<key>CFBundleName</key><string>英かな</string>
<key>CFBundleDisplayName</key><string>英かな</string>
<key>CFBundleExecutable</key><string>Eikana</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>$VERSION</string>
<key>CFBundleVersion</key><string>$VERSION</string>
<key>LSMinimumSystemVersion</key><string>14.0</string>
<key>LSUIElement</key><true/>
</dict></plist>
P
plutil -lint -s "$APP/Contents/Info.plist"
OPTS=(--force --options runtime --sign "$SIGN_ID")
[[ "$SIGN_ID" == - ]] || OPTS+=(--timestamp)
codesign $OPTS "$APP"
codesign --verify --strict "$APP"
echo "できました: $PWD/$APP"
