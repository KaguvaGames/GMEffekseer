#!/bin/bash
# Fetches Effekseer's C++ runtime (the official release zip, checked by SHA-256), keeps the parts that GMEffekseer compiles and
# writes them to source/GMEffekseer_gml/extensions/GMEffekseer/source/third_party/effekseer. Nothing in them is changed.
# Usage: tools/vendor.sh [folder for downloads]        Needs: curl, unzip, sha256sum
set -e
cd "$(dirname "$0")/.."
ROOT=$PWD
W=${1:-${TEMP:-/tmp}/GMEffekseer_vendor}
V=1.80.8
SHA=4206c2b3704fee9f84331e18c7f80d061f7989910b1fada82c7857b2b5efc035
URL=https://github.com/effekseer/Effekseer/releases/download/1808/EffekseerForCpp$V.zip
mkdir -p "$W"
Z=$W/EffekseerForCpp$V.zip
[ -f "$Z" ] || curl -fsSL "$URL" -o "$Z"
echo "$SHA *$Z" | sha256sum -c --quiet
rm -rf "$W/x" && mkdir -p "$W/x" && unzip -q "$Z" -d "$W/x"
S=$W/x/EffekseerForCpp$V
T=$ROOT/source/GMEffekseer_gml/extensions/GMEffekseer/source/third_party/effekseer
rm -rf "$T" && mkdir -p "$T"
cp "$S/LICENSE.txt" "$T/LICENSE.txt"
cd "$S/src"
# the runtime, the common renderer, Direct3D 11 (Windows), OpenGL (the others), their material compilers, stb_image
tar cf - Effekseer EffekseerRendererCommon EffekseerRendererDX11 EffekseerRendererGL \
  EffekseerMaterialCompiler/Common EffekseerMaterialCompiler/HLSLGenerator EffekseerMaterialCompiler/GLSLGenerator \
  EffekseerMaterialCompiler/DirectX11 EffekseerMaterialCompiler/OpenGL 3rdParty/stb_effekseer | (cd "$T" && tar xf -)
# the original build files (third_party/CMakeLists.txt compiles them; it skips Effekseer/Network, the link to the editor)
find "$T" -name CMakeLists.txt -delete
find "$T" -name '*.cpp' | wc -l
echo "Effekseer $V -> $T"
