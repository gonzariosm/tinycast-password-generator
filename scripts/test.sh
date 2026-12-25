#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ -z "${DEVELOPER_DIR:-}" && -d /Applications/Xcode.app ]]; then
    export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
fi
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
xcrun swiftc -swift-version 6 Sources/{Generator,Preferences,Clipboard}.swift Tests/main.swift -o "$work/tests"
"$work/tests"
(cd release && shasum -a 256 -c SHA256SUMS)
ditto -x -k "release/$(awk '{print $2}' release/SHA256SUMS)" "$work"
app="$work/Password Generator.app"
for name in "$app" "$app/Contents/Applications/Copy Random Password.app" "$app/Contents/Applications/Generate Memorable Password.app"; do
    codesign --verify --strict "$name"
    test -x "$name/Contents/MacOS/Generator"
    plutil -lint "$name/Contents/Info.plist"
done
cmp Resources/words.txt "$app/Contents/Resources/words.txt"
cmp Resources/words.txt "$app/Contents/Applications/Generate Memorable Password.app/Contents/Resources/words.txt"

# Launch from the real bundles so that defaults and resources use the shipping IDs.
for ui in "$app" "$app/Contents/Applications/Generate Memorable Password.app"; do
    "$ui/Contents/MacOS/Generator" &
    pid=$!
    sleep 1
    if ! kill -0 "$pid" 2>/dev/null; then
        echo "Window failed to open: $ui" >&2
        exit 1
    fi
    kill -TERM "$pid"
    wait "$pid" 2>/dev/null || true
done
echo "Both interactive windows launched."
