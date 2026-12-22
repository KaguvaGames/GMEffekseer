# Where the parts come from

All of them were downloaded on 2026-12-21 from Effekseer's release 1.80.8 (github.com/effekseer/Effekseer/releases/tag/1808).

| Part | File | SHA-256 |
|---|---|---|
| Effekseer runtime and renderers (C++) | EffekseerForCpp1.80.8.zip | 4206c2b3…e190, as in the release's SHA256SUMS. `tools/vendor.sh` fetches it again and checks it |
| Effekseer's web runtime (HTML5: effekseer.min.js, effekseer.wasm) | EffekseerForWebGL1.80.8.zip | cf52e634…e57e. The release's SHA256SUMS doesn't list it |
| The editor, for its sample effects and to make `sound_ring.efkefc` | Effekseer1.80.8Win.zip | 99a61cd6…4c45, as in SHA256SUMS |

`tools/vendor.sh` copies from the C++ zip: `Effekseer`, `EffekseerRendererCommon`, `EffekseerRendererDX11`,
`EffekseerRendererGL`, the parts of `EffekseerMaterialCompiler` for HLSL and GLSL, `3rdParty/stb_effekseer` and
`LICENSE.txt`. Nothing in them is changed.
