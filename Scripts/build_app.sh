#!/bin/bash
# Build complet de GearSizer.app : release + bundle + icône + signature ad-hoc.
set -euo pipefail

cd "$(dirname "$0")/.."
APP="GearSizer.app"

echo "→ Build release…"
swift build -c release

echo "→ Création du bundle…"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp .build/release/GearSizer "$APP/Contents/MacOS/GearSizer"
cp Resources/GearSizer.icns "$APP/Contents/Resources/GearSizer.icns"

cat > "$APP/Contents/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleDevelopmentRegion</key>
	<string>fr</string>
	<key>CFBundleExecutable</key>
	<string>GearSizer</string>
	<key>CFBundleIconFile</key>
	<string>GearSizer</string>
	<key>CFBundleIdentifier</key>
	<string>com.gearsizer.app</string>
	<key>CFBundleInfoDictionaryVersion</key>
	<string>6.0</string>
	<key>CFBundleName</key>
	<string>Gear Sizer</string>
	<key>CFBundleDisplayName</key>
	<string>Gear Sizer</string>
	<key>CFBundlePackageType</key>
	<string>APPL</string>
	<key>CFBundleShortVersionString</key>
	<string>4.2</string>
	<key>CFBundleVersion</key>
	<string>2</string>
	<key>LSMinimumSystemVersion</key>
	<string>14.0</string>
	<key>NSPrincipalClass</key>
	<string>NSApplication</string>
	<key>NSHighResolutionCapable</key>
	<true/>
</dict>
</plist>
EOF

echo "→ Signature ad-hoc…"
codesign --force --deep --sign - "$APP"
codesign -v "$APP"

echo "✔ $APP prêt."
