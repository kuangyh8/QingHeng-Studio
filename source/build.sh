#!/bin/zsh
set -eu
cd "$(dirname "$0")/.."
app="青珩湖月.app/Contents"
mkdir -p "$app/MacOS" "$app/Resources/web"
cp web/{motion.js,lake.js,blink.png,jade.png} "$app/Resources/web/"
cp stage.html "$app/Resources/"
tmp=$(mktemp -d)
mkdir "$tmp/Jade.iconset"
swift -module-cache-path /private/tmp/qh-swift-cache source/Icon.swift "$tmp/Jade.iconset"
iconutil -c icns "$tmp/Jade.iconset" -o "$app/Resources/Jade.icns"
cat > "$app/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>studio.qingheng.lake</string>
<key>CFBundleIconFile</key><string>Jade</string>
<key>CFBundleName</key><string>青珩湖月</string>
<key>CFBundleExecutable</key><string>Lake</string>
<key>CFBundleVersion</key><string>5</string>
<key>CFBundleShortVersionString</key><string>3.0.2</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>NSAccessibilityUsageDescription</key><string>可选。仅查看 ChatGPT 的发送和停止按钮状态以切换青珩的表情。</string>
</dict></plist>
PLIST
swiftc -swift-version 5 -O -module-cache-path /private/tmp/qh-swift-cache source/Studio.swift -o "$app/MacOS/Lake"
codesign --force --sign - "青珩湖月.app"
codesign --verify --strict "青珩湖月.app"
"$app/MacOS/Lake" --self-test
"$app/MacOS/Lake" --test
