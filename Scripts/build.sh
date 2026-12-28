#!/bin/sh
# Builds Swollen Hand.app in the top folder, or in the one given as $1. Needs Swift 6.2: Xcode 26, or only its
# Command Line Tools (xcode-select --install).
#
# Without SIGN_AS the app is signed only for this Mac, and macOS asks for Accessibility again after
# every rebuild. With SIGN_AS="Apple Development: ..." the permission stays. Do not hand out a build
# signed that way: the signature contains the name on the certificate.
set -e
cd "$(dirname "$0")/.."
stop() {
    echo "$1" >&2
    exit 1
}
# A terminal that runs under Rosetta says x86_64 on an Apple chip, too. Coding agents may not be allowed to ask sysctl.
[ "$(uname -m)" = arm64 ] || [ "$(sysctl -n sysctl.proc_translated 2>/dev/null)" = 1 ] ||
    stop "Swollen Hand needs a Mac with an Apple chip. This one has an Intel chip."
sdk=$(xcrun --sdk macosx --show-sdk-version) ||
    stop "Apple's Command Line Tools are missing or not ready. Run this, finish what it opens, and try again: xcode-select --install"
[ "${sdk%%.*}" -ge 26 ] ||
    stop "Apple's Command Line Tools are too old: they are for macOS $sdk, and it takes 26. Update them in System Settings > General > Software Update."
[ -w "${1:-.}" ] || stop "You may not write to $1. Run Scripts/build.sh without it, and drag Swollen Hand.app there yourself."
ioreg -c AppleSPUHIDDevice -r -d1 | grep -q '"PrimaryUsage" = 3$' ||
    echo "Note: this Mac has no motion sensor, so Swollen Hand will not feel a slap on it." >&2
out="${1:-.}/Swollen Hand.app"
new="$(mktemp -d)/Swollen Hand.app"
mkdir -p "$new/Contents/MacOS"
cp -R Resources "$new/Contents/Resources"
cat > "$new/Contents/Info.plist" <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>${BUNDLE_ID:-io.github.heyixuan2.swollenhand}</string>
<key>CFBundleName</key><string>Swollen Hand</string>
<key>CFBundleExecutable</key><string>SwollenHand</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>CFBundleShortVersionString</key><string>0.4</string>
<key>CFBundleDevelopmentRegion</key><string>en</string>
<key>CFBundleLocalizations</key><array><string>en</string><string>zh-Hans</string></array>
<key>LSMinimumSystemVersion</key><string>15.0</string>
<key>LSUIElement</key><true/>
</dict></plist>
P
# Calls the compiler itself, with what Package.swift says: the package manager does not run in the sandbox of a coding
# agent. For the same reason the module cache is in this folder.
find Sources -name "*.swift" -exec swiftc -O -swift-version 5 -target arm64-apple-macos15.0 \
    -module-name SwollenHand -module-cache-path .build/modules -o "$new/Contents/MacOS/SwollenHand" {} +
codesign --force --sign "${SIGN_AS:--}" "$new"
rm -rf "$out"
mv "$new" "$out"
echo "Built $out"
