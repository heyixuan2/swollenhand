#!/bin/sh
# Builds DeskSlap.app next to this script, or in the folder given as $1.
#
# Without SIGN_AS the app is signed only for this Mac, and macOS asks for Accessibility again after
# every rebuild. With SIGN_AS="Apple Development: ..." the permission stays. Do not hand out a build
# signed that way: the signature contains the name on the certificate.
set -e
cd "$(dirname "$0")"
out="${1:-.}/DeskSlap.app"
new="$(mktemp -d)/DeskSlap.app"
mkdir -p "$new/Contents/MacOS"
cp -R Resources "$new/Contents/Resources"
cat > "$new/Contents/Info.plist" <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>${BUNDLE_ID:-local.deskslap}</string>
<key>CFBundleName</key><string>DeskSlap</string>
<key>CFBundleExecutable</key><string>DeskSlap</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>CFBundleShortVersionString</key><string>0.3</string>
<key>LSMinimumSystemVersion</key><string>15.0</string>
<key>LSUIElement</key><true/>
</dict></plist>
P
swift test --quiet
swift build -c release --product DeskSlap
cp "$(swift build -c release --show-bin-path)/DeskSlap" "$new/Contents/MacOS/DeskSlap"
codesign --force --sign "${SIGN_AS:--}" "$new"
rm -rf "$out"
mv "$new" "$out"
echo "Built $out"
