#!/usr/bin/env bash
# Builds the program and puts it in build/Bloodisk.app, for this Mac only: signed ad hoc, not
# notarized. As an app of its own it can be given Full Disk Access without giving it to a terminal.
# macOS ties that access to the exact build, so a new build has to be added to the list again.
set -euo pipefail
cd "$(dirname "$0")/.."
PATH="$HOME/.blood/bin:$PATH"
APP=build/Bloodisk.app
VERSION="$(sed -n 's/^pub const VERSION: str = "\(.*\)"$/\1/p' cli.blood)"
mkdir -p build
blood build bloodisk.main -o build/bloodisk
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources/fonts"
cp build/bloodisk "$APP/Contents/MacOS/Bloodisk"
cp assets/icon/Bloodisk.icns "$APP/Contents/Resources/"
cp assets/fonts/* "$APP/Contents/Resources/fonts/"
cp LICENSE "$APP/Contents/Resources/"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>Bloodisk</string>
  <key>CFBundleDisplayName</key><string>Bloodisk</string>
  <key>CFBundleIdentifier</key><string>com.bloodisk.app</string>
  <key>CFBundleVersion</key><string>$VERSION</string>
  <key>CFBundleShortVersionString</key><string>$VERSION</string>
  <key>CFBundleExecutable</key><string>Bloodisk</string>
  <key>CFBundleIconFile</key><string>Bloodisk</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>LSMinimumSystemVersion</key><string>15.0</string>
  <key>NSHighResolutionCapable</key><true/>
  <key>LSApplicationCategoryType</key><string>public.app-category.utilities</string>
</dict>
</plist>
PLIST
codesign --force --sign - "$APP"
echo "$PWD/$APP"
