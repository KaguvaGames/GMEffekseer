"""Writes LICENSE-THIRD-PARTY.txt from the licence files of third_party (tools/vendor.sh puts them there)"""
import pathlib
R = pathlib.Path(__file__).resolve().parents[1]
T = R / 'source/GMEffekseer_gml/extensions/GMEffekseer/source/third_party/effekseer'
stb = (T / '3rdParty/stb_effekseer/stb_image_effekseer.h').read_text(encoding='utf-8')
stb = stb[stb.index('This software is available under 2 licenses'):].rstrip().rstrip('*/').rstrip('-\n ')
effekseer = (T / 'LICENSE.txt').read_text(encoding='utf-8')
parts = [
    ('Effekseer 1.80.8: its runtime and renderers (C++); and EffekseerForWebGL 1.80.8 (HTML5: effekseer.min.js, effekseer.wasm), '
     'whose WebAssembly holds the same runtime', 'https://github.com/effekseer/Effekseer, https://github.com/effekseer/EffekseerForWebGL', effekseer),
    ('stb_image 2.25 (Effekseer\'s copy, stb_image_effekseer.h)', 'https://github.com/nothings/stb', stb),
    ('Emscripten\'s runtime code inside effekseer.min.js (HTML5 only)', 'https://github.com/emscripten-core/emscripten',
     'Emscripten is available under 2 licenses, the MIT license and the University of Illinois/NCSA Open Source License.\n\n'
     'Copyright (c) 2010-2014 Emscripten authors, see AUTHORS file.\n\n'
     'Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files '
     '(the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, '
     'merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished '
     'to do so, subject to the following conditions:\n\nThe above copyright notice and this permission notice shall be included in all '
     'copies or substantial portions of the Software.\n\nTHE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, '
     'INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL '
     'THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR '
     'OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.'),
    ('The demo\'s effects (datafiles/effects): samples of the Effekseer editor 1.80.8 (Sample/00_Basic, by the Effekseer project; '
     'Sample/01_Pierre01 and 01_Pierre02, by Pierre; Sample/02_Tktk03 ToonHit and ToonWater, by tktk). Only in the demo, not in your game', 'https://github.com/effekseer/Effekseer/releases/tag/1808',
     'From the samples\' readme: "All the licenses of these effects are CC-0. We\'d appreciate it if you could credit Effekseer and the '
     'contributor somewhere in your works."\nCC0 1.0: https://creativecommons.org/publicdomain/zero/1.0/\n\n'
     'square_r/g/b.efkefc and sound/laser.wav are from EffekseerForCpp 1.80.8 (Examples/Resources), under Effekseer\'s MIT License above. '
     'sound_ring.efkefc is the editor sample actionLines_shockwave (by AndrewFM, CC0) with that sound added, made with the Effekseer editor.'),
]
line = '=' * 100
o = 'GMEffekseer contains the work of others. Give this file with your game, or show its text.\n\nGMEffekseer itself: see LICENSE.\n'
for name, url, text in parts: o += f'\n{line}\n{name}\n{url}\n{line}\n\n{text.strip()}\n'
(R / 'LICENSE-THIRD-PARTY.txt').write_text(o, encoding='utf-8', newline='\n')
print(len(o), 'characters')
