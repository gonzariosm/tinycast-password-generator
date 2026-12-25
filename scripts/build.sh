#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ -z "${DEVELOPER_DIR:-}" && -d /Applications/Xcode.app ]]; then
    export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
fi
version=1.0.0
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p release
xcrun swiftc -O -swift-version 6 -target arm64-apple-macosx14.0 \
    -file-prefix-map "$PWD"=. Sources/*.swift -o "$work/Generator"

icons="$work/Generator.iconset"
mkdir "$icons"
for size in 16 32 128 256 512; do
    base="$icons/icon_${size}x${size}"
    sips -z "$size" "$size" Resources/Icon.png --out "$base.png" >/dev/null
    if (( size < 512 )); then
        sips -z "$((size*2))" "$((size*2))" Resources/Icon.png --out "$base@2x.png" >/dev/null
    fi
done
iconutil -c icns "$icons" -o "$work/Icon.icns"

bundle() {
    local app="$1" suffix="$2" aliases="$3"
    local title info
    title=$(basename "$app" .app)
    mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
    install -m 755 "$work/Generator" "$app/Contents/MacOS/Generator"
    cp "$work/Icon.icns" LICENSE "$app/Contents/Resources/"
    if [[ "$suffix" != ".copy" ]]; then cp Resources/words.txt "$app/Contents/Resources/"; fi
    info="$app/Contents/Info.plist"
    plutil -create xml1 "$info"
    plutil -insert CFBundleIdentifier -string "com.github.gonzariosm.tinycast-password-generator$suffix" "$info"
    plutil -insert CFBundleName -string "$title" "$info"
    plutil -insert CFBundleAlternateNames -json "$aliases" "$info"
    plutil -insert CFBundlePackageType -string APPL "$info"
    plutil -insert CFBundleExecutable -string Generator "$info"
    plutil -insert CFBundleIconFile -string Icon.icns "$info"
    plutil -insert CFBundleVersion -string "$version" "$info"
    plutil -insert CFBundleShortVersionString -string "$version" "$info"
    plutil -insert LSMinimumSystemVersion -string 14.0 "$info"
    if [[ "$suffix" == ".copy" ]]; then plutil -insert LSUIElement -bool YES "$info"; fi
    codesign --force --sign - "$app"
    codesign --verify --strict "$app"
}

# Tinycast also indexes applications in Contents/Applications.
root="$work/Password Generator.app"
embedded="$root/Contents/Applications"
bundle "$embedded/Copy Random Password.app" .copy '["Copiar contraseña aleatoria","Password Generator Quick Copy"]'
bundle "$embedded/Generate Memorable Password.app" .memorable '["Generar contraseña memorable","Password Generator Memorable"]'
bundle "$root" "" '["Generate Random Password","Generar contraseña aleatoria","Generador de contraseñas"]'
archive="Password-Generator-v$version.zip"
ditto -c -k --norsrc --keepParent "$root" "$work/$archive"
mv "$work/$archive" release/
(cd release && shasum -a 256 "$archive" > SHA256SUMS)
echo "Built release/$archive"
