#!/bin/bash
# Usage: extgen.sh <ssh name of the Mac with ~/tools/extgen>
set -e
cd "$(dirname "$0")/.."
python tools/gen_project.py
M=${1:?ssh name of the Mac}
E=source/GMEffekseer_gml/extensions/GMEffekseer
tar cf - --exclude=out --exclude=third_party --exclude=src --exclude='*.dll' --exclude='*.dylib' --exclude='*.so' --exclude='*.zip' --exclude='*.a' $E source/GMEffekseer_gml/scripts source/GMEffekseer_gml/extensions/ExtensionCore \
  | ssh $SSHOPT "$M" 'mkdir -p ~/gmx/gmeffekseer_gen/docs && cd ~/gmx/gmeffekseer_gen && rm -rf source && tar xf - && cd '$E'/source && mkdir -p src third_party && ~/tools/extgen/extgen --config config.json 2>&1 | tail -15 >&2 && cd ~/gmx/gmeffekseer_gen && tar cf - --exclude=src/CMakeLists.txt --exclude=third_party --exclude=src source' | tar xf -
# our changes to what extgen writes
python tools/patch_after_extgen.py
python tools/web/make_exports.py || echo "GMEffekseer.js: see above"
