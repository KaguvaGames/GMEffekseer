# How it works, and the traps

`docs/GUIDE.md` is for users of the extension. This is for whoever changes it.

## The parts

| | |
|---|---|
| `source/spec.gmidl` | the functions. `tools/extgen.sh` makes the glue code from it. Change nothing in `code_gen` by hand |
| `source/src/native/GMEffekseer_native.cpp` | every function: effects, handles, 2D/3D, sounds, the checks of what comes in |
| `source/src/draw` | `efk_draw.h` is where Effekseer's renderer meets GameMaker. `win/efk_d3d11.cpp` (Direct3D 11), `gl/efk_gl.cpp` (OpenGL, OpenGL ES) |
| `source/third_party/effekseer` | Effekseer 1.80.8 as it comes (`tools/vendor.sh`). Nothing in it is changed |
| `GMEffekseer.js` | the same functions for HTML5 on EffekseerForWebGL. `tools/web/make_exports.py` writes its last part |
| `GMEffekseer_Tools.gml` | the GML side: callbacks, matrices, sounds (reading .wav files into buffer sounds) |

## Effekseer

- **Its device is GameMaker's.** Windows: the D3D11 device and context of `os_get_info()`. GL: the context that is current
  in the Draw event. Effekseer's renderer keeps and restores GameMaker's state around its drawing (`RestorationOfStates`).
- **2D:** Effekseer works in units with y up. `set_2d(ppu)` puts the pixels-per-unit into the projection, turns y over
  in the view, and divides positions by ppu. So an effect is as big as in the editor at 32 pixels a unit.
- **No turning over for OpenGL surfaces.** GameMaker's matrices are already right for its surfaces, on OpenGL and
  WebGL too (the tests compare with GameMaker's own drawing). Flag 1 of `__effekseer_draw` (turn y and the winding)
  is kept but not used.
- **The web runtime is right-handed** (it calls `SetCoordinateSystem(RH)`), GameMaker is left-handed: GMEffekseer.js
  mirrors z (`S = diag(1,1,-1)`): a handle's matrix becomes S·M·S, a position's z is turned, the view S·V.
- **The web runtime plays sounds itself** with Emscripten's OpenAL, and has no layers and no particle count per handle.
  Layers are made by hiding the other handles and drawing with `update(0)`.
- **Culling:** an effect can carry a sphere, and Effekseer hides it outside the view. It works out the view's sides from
  `ViewProjectionMatrix`; in a mirrored view (GameMaker's on OpenGL) they face outwards and hide everything. `__effekseer_draw`
  mirrors that one matrix again when its determinant is negative.
- **Distortion:** Effekseer asks for the background through a `DistortingCallback` (`Behind` in both renderers): it copies the
  viewport of the current target.
- **Loading makes textures**, and on OpenGL GameMaker doesn't notice that another one is bound: `efk_draw::KeepBindings` puts
  the bindings back.
- Effekseer's sound pitch is in octaves: `power(2, pitch)` (as its own OpenAL player).
- Linux: Effekseer's GL renderer calls `gl*` directly, so the library links `libGL`. macOS uses `<OpenGL/gl.h>`.

## GameMaker

- **An argument's name can't be used again for a `var`** in the same function. The Mac's compiler says so in the
  log and leaves the whole function undefined ("Invalid callv target" at run time); Windows' IDE takes it.
  `tools/mac/efk_mac_run.sh` prints the compiler's errors.
- **All `static` functions of a constructor must stand together.**
- **iOS simulator:** GameMaker's own `draw_rectangle(0, 0, 255, 191)` into a 256 x 192 surface doesn't reach its far
  corner, with or without Effekseer. The test reads its colours nearer the middle.
- `1e9` is not a number to GameMaker's compiler: write it out.
- Included files are lower-case: Linux and real iPhones don't find `Effects/Fire.efkefc` as `effects/fire.efkefc`.
- HTML5: `surface_set_target` only writes down what to do. `effekseer_draw` makes GameMaker do it before WebGL draws
  (flag 2: GMEffekseer_Tools draws a pixel and reads one back; GMEffekseer.js skips the reading itself).

## Tests

`scr_efk_tests` runs with `-autotest`, `GMEFFEKSEER_AUTOTEST=1` or `?autotest=1`; `-only=<part of a name>` for one
group. It checks where effects land by drawing a red square effect into a surface and finding the middle of its red
pixels, beside a square that GameMaker draws at the same point with the same camera.
