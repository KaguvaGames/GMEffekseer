"""Writes the last part of GMEffekseer.js: one function for each export of the C++, after a change of spec.gmidl (tools/extgen.sh calls it)"""
import pathlib, re
X = pathlib.Path(__file__).resolve().parents[2] / 'source/GMEffekseer_gml/extensions/GMEffekseer'
MARK = '(made by tools/web/make_exports.py)\n'
names = re.findall(r'^GMEXPORT \S+ __EXT_NATIVE__(\w+)\(', (X / 'source/code_gen/native/GMEffekseerInternal_exports.h').read_text(encoding='utf-8'), re.M)
p = X / 'GMEffekseer.js'
t = p.read_text(encoding='utf-8')
t = t[:t.index(MARK) + len(MARK)] + ''.join(f"function __EXT_NATIVE__{n}() {{ return GMEffekseer_web('{n}', arguments); }}\n" for n in names)
p.write_text(t, encoding='utf-8', newline='\n')
missing = [n for n in names if not re.search(r'api\.' + n + r' = ', t)]
if missing: raise SystemExit('GMEffekseer.js lacks ' + ', '.join(missing))
print('GMEffekseer.js:', len(names), 'functions')
