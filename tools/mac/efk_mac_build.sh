#!/bin/bash
# Mac: builds libGMEffekseer.dylib for Apple's and Intel's processors.      bash tools/mac/efk_mac_build.sh
set -eu
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"; E="$ROOT/source/GMEffekseer_gml/extensions/GMEffekseer"
export PATH="$HOME/tools/bin:$PATH"; O="${TMPDIR:-/tmp}/gmeffekseer_mac"; [ -n "${KEEP:-}" ] || rm -rf "${O:?}"; mkdir -p "$O"   # KEEP=1: only what changed
for a in arm64 x86_64; do
  (cd "$E/source" && cmake --preset macos-release -B "$O/$a" -DCMAKE_OSX_ARCHITECTURES=$a > "$O/$a.log" 2>&1 && cmake --build "$O/$a" >> "$O/$a.log" 2>&1) \
    || { echo "BUILD FAILED ($a)"; grep -E "error|Undefined|referenced" "$O/$a.log" | head -20; tail -5 "$O/$a.log"; exit 1; }
  f=$(find "$O/$a" -name libGMEffekseer.dylib | head -1); [ -n "$f" ] || f="$E/libGMEffekseer.dylib"; cp "$f" "$O/$a.dylib"
done
lipo -create "$O/arm64.dylib" "$O/x86_64.dylib" -output "$E/libGMEffekseer.dylib"; codesign -f -s - "$E/libGMEffekseer.dylib" 2>/dev/null
lipo -info "$E/libGMEffekseer.dylib"; ls -l "$E/libGMEffekseer.dylib"; vtool -show-build "$O/arm64.dylib" | grep -E "minos"
echo "functions: $(nm -gU "$O/arm64.dylib" | grep -c EXT_NATIVE) $(nm -gU "$O/x86_64.dylib" | grep -c EXT_NATIVE), other: $(nm -gU "$O/arm64.dylib" | grep -vc EXT_NATIVE || true)"
echo "paths: $(strings -a "$E/libGMEffekseer.dylib" | grep -c "$HOME" || true)"
