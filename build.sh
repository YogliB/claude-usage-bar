#!/bin/sh
set -e
cd "$(dirname "$0")"
APP=ClaudeUsageBar.app
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
for arch in arm64 x86_64; do
  swiftc -Osize -parse-as-library -target "$arch-apple-macos13" ClaudeUsageBar.swift -o "/tmp/ClaudeUsageBar-$arch"
  strip -x "/tmp/ClaudeUsageBar-$arch"
done
lipo -create /tmp/ClaudeUsageBar-arm64 /tmp/ClaudeUsageBar-x86_64 -output "$APP/Contents/MacOS/ClaudeUsageBar"
cat > "$APP/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>ClaudeUsageBar</string>
<key>CFBundleIdentifier</key><string>local.claude-usage-bar</string>
<key>CFBundleName</key><string>ClaudeUsageBar</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>LSUIElement</key><true/>
<key>LSMinimumSystemVersion</key><string>13.0</string>
</dict></plist>
EOF
codesign -s - --force "$APP"
rm -f ClaudeUsageBar.zip
ditto -c -k --keepParent "$APP" ClaudeUsageBar.zip
shasum -a 256 ClaudeUsageBar.zip
