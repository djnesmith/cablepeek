#!/bin/zsh
set -e
cd "${0:h}"
# Fork: build output goes in build/cablepeek.noindex, which Spotlight and Alfred skip.
B=build/cablepeek.noindex; A=$B/CablePeek.app/Contents; mkdir -p $A/MacOS
cat > $A/Info.plist <<'P'
<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>com.djnesmith.cablepeek</string>
<key>CFBundleName</key><string>CablePeek</string><key>CFBundleExecutable</key><string>CablePeek</string>
<key>CFBundlePackageType</key><string>APPL</string><key>CFBundleShortVersionString</key><string>0.14</string>
<key>LSMinimumSystemVersion</key><string>14.0</string><key>CFBundleIconFile</key><string>AppIcon</string><key>NSHumanReadableCopyright</key><string>CablePeek</string><key>LSUIElement</key><true/></dict></plist>
P
mkdir -p $A/Resources; cp AppIcon.icns $A/Resources/
# The Command Line Tools lack the SwiftUI macro plugin that @State needs on newer SDKs; prefer Xcode when it is installed.
if [[ -z $DEVELOPER_DIR && $(xcode-select -p 2>/dev/null) == */CommandLineTools ]]; then
  X=$(mdfind "kMDItemCFBundleIdentifier == 'com.apple.dt.Xcode'" 2>/dev/null | head -1)
  [[ -z $X && -d /Applications/Xcode.app ]] && X=/Applications/Xcode.app
  [[ -n $X ]] && export DEVELOPER_DIR=$X/Contents/Developer && echo "Building with $X"
fi
swiftc -O -swift-version 5 -parse-as-library -target arm64-apple-macos14.0 Sources/*.swift -o $A/MacOS/CablePeek
# Fork: sign with $SIGN_IDENTITY, else this Mac's one "Apple Development" identity, with the hardened runtime.
# SIGN_IDENTITY=- gives an ad hoc build.
if [ -z "$SIGN_IDENTITY" ]; then
  SIGN_IDENTITY=$(security find-identity -v -p codesigning | sed -n 's/.*"\(Apple Development: .*\)"$/\1/p')
  n=$(printf '%s' "$SIGN_IDENTITY" | grep -c . || true)
  if [ "$n" -ne 1 ]; then echo "build.sh: found $n Apple Development identities; set SIGN_IDENTITY" >&2; exit 1; fi
fi
codesign --force --options runtime --timestamp=none --sign "$SIGN_IDENTITY" $B/CablePeek.app
