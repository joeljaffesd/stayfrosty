#!/bin/sh
# Builds stayfrosty.app next to this script. Usage: ./build.sh && open stayfrosty.app
set -e
cd "$(dirname "$0")"
APP=stayfrosty.app
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
swiftc -O -swift-version 5 main.swift -framework IOKit -o "$APP/Contents/MacOS/stayfrosty"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleExecutable</key><string>stayfrosty</string>
  <key>CFBundleIdentifier</key><string>local.stayfrosty</string>
  <key>CFBundleName</key><string>stayfrosty</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>0.1</string>
  <key>LSMinimumSystemVersion</key><string>13.0</string>
  <key>LSUIElement</key><true/>
</dict></plist>
PLIST
codesign -s - --force "$APP" >/dev/null 2>&1
echo "built $APP"
