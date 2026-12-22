#!/bin/bash
# Builds libGMEffekseer.so on Ubuntu, inside the 22.04 area (jammy), so it loads on 22.04 and newer.
# Needs clang, libgl-dev and libx11-dev there.
cd ~/Github/GMEffekseer/source/GMEffekseer_gml/extensions/GMEffekseer/source || exit 1
rm -rf out
jammy cmake --preset linux-clang-x64-release 2>&1 | tail -5
jammy cmake --build --preset linux-clang-x64-release -j 3 > ~/gmeffekseer_build.log 2>&1; echo "build exit $?"
grep -E "warning|error|undefined" ~/gmeffekseer_build.log | sort | uniq -c | head -30
tail -2 ~/gmeffekseer_build.log
ls -l ../*.so && ldd ../*.so
objdump -T ../*.so | grep -oE "(GLIBC|GLIBCXX|CXXABI)_[0-9.]+" | sort -Vu | tail -4
objdump -T ../*.so | grep -c "__EXT_NATIVE__"
objdump -T ../*.so | grep -v "UND\|__EXT_NATIVE__" | head
