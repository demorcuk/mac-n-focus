#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VERSION="${1:-0.3.0}"
SDK="$(xcrun --sdk macosx --show-sdk-path)"
BUILD="$ROOT/.build/dmg"
APP="$BUILD/Mac-n-Focus.app"
STAGE="$BUILD/image"
DIST="$ROOT/dist"
ARM_BINARY="$BUILD/Mac-n-Focus-arm64"
INTEL_BINARY="$BUILD/Mac-n-Focus-x86_64"
APP_BINARY="$APP/Contents/MacOS/Mac-n-Focus"
ICONSET="$BUILD/AppIcon.iconset"
DMG="$DIST/Mac-n-Focus-$VERSION-universal.dmg"

rm -rf "$BUILD"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" "$STAGE" "$DIST" "$ICONSET"

swiftc -sdk "$SDK" -target arm64-apple-macos14.0 -parse-as-library \
    -framework SwiftUI -framework WidgetKit \
    "$ROOT"/Sources/FocusTimerCore/*.swift \
    "$ROOT/FocusTimerApp.swift" "$ROOT/FocusTimerView.swift" \
    -o "$ARM_BINARY"

swiftc -sdk "$SDK" -target x86_64-apple-macos14.0 -parse-as-library \
    -framework SwiftUI -framework WidgetKit \
    "$ROOT"/Sources/FocusTimerCore/*.swift \
    "$ROOT/FocusTimerApp.swift" "$ROOT/FocusTimerView.swift" \
    -o "$INTEL_BINARY"

lipo -create "$ARM_BINARY" "$INTEL_BINARY" -output "$APP_BINARY"

swift "$ROOT/Scripts/generate-icon.swift" "$ICONSET/icon_1024x1024.png"
cp "$ICONSET/icon_1024x1024.png" "$ROOT/assets/MacNFocusLogo.png"
for size in 16 32 128 256 512; do
    double_size=$((size * 2))
    sips -z "$size" "$size" "$ICONSET/icon_1024x1024.png" \
        --out "$ICONSET/icon_${size}x${size}.png" >/dev/null
    sips -z "$double_size" "$double_size" "$ICONSET/icon_1024x1024.png" \
        --out "$ICONSET/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil --convert icns --output "$APP/Contents/Resources/AppIcon.icns" "$ICONSET"

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleExecutable</key>
    <string>Mac-n-Focus</string>
    <key>CFBundleIdentifier</key>
    <string>com.demorcuk.MacNFocus</string>
    <key>CFBundleName</key>
    <string>Mac n' Focus</string>
    <key>CFBundleDisplayName</key>
    <string>Mac n' Focus</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>$VERSION</string>
    <key>CFBundleVersion</key>
    <string>$VERSION</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>LSApplicationCategoryType</key>
    <string>public.app-category.productivity</string>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
PLIST

codesign --force --deep --sign - "$APP"
cp "$ROOT/LICENSE" "$STAGE/LICENSE.txt"
cat > "$STAGE/Install.txt" <<'NOTICE'
Drag Mac n' Focus into Applications, then open it.

This universal developer build is ad-hoc signed and is not notarized.
The DMG contains the focus-timer companion app. The WidgetKit source is
included in the repository; building and signing its extension requires
Xcode and a configured App Group.
NOTICE
cp -R "$APP" "$STAGE/"
ln -s /Applications "$STAGE/Applications"

rm -f "$DMG"
hdiutil create -volname "Mac n' Focus" -srcfolder "$STAGE" \
    -format UDZO -ov "$DMG"
echo "Created $DMG"
