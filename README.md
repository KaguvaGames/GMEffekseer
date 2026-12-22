# GMEffekseer

Plays particle effects made in the free [Effekseer](https://effekseer.github.io) editor (.efkefc, .efk) in GameMaker, in
2D and 3D, drawn by Effekseer's own runtime with GameMaker's graphics device.

![The demo: effects in a 3D world](docs/pictures/demo.png)

**Not made, endorsed by or connected with the Effekseer project.**

- **Every kind of Effekseer particle:** sprites, ribbons, tracks, rings, models, materials made in the editor, curves.
- **2D and 3D:** in 2D, positions are room pixels and the effect is as big as in the editor at 32 pixels a unit. In 3D
  it follows GameMaker's camera (`matrix_view`, `matrix_projection`), with the depth buffer.
- **Control of each effect:** position, rotation, scale or a matrix, colour, speed, pause, frame, random seed, the
  effect's dynamic inputs and triggers, homing targets, layers, an end callback.
- **Sounds** of effects through GameMaker's audio: the .wav file, a Sound of the project, or your own code.
- **Many at once:** 8000 particles by default, and as many as you ask for.
- **Damaged files** are refused with an error.

```gml
// Create
effekseer_init();
fire = effekseer_effect_load("effects/fire.efkefc");

// Step
effekseer_step();
if (mouse_check_button_pressed(mb_left)) effekseer_play(fire, mouse_x, mouse_y, 0);

// Draw
effekseer_draw();

// Clean Up
effekseer_end();
```

The [guide](docs/GUIDE.md) has every function.

## Install

Copy `source/GMEffekseer_gml/extensions/GMEffekseer`, `extensions/ExtensionCore` and the scripts `GMEffekseer_API`,
`GMEffekseer_Tools`, `ExtensionCore_api` and `ExtensionCore_exports` into your project (in the IDE: Tools, Create Local
Package, from the demo project). For HTML5 also the Included Files `effekseer.min.js` and `effekseer.wasm`.

Put your effects in the Included Files with the files they use, in the same folders as beside the editor's project.

## What it can't do

- **GPU particles** of the editor (new in 1.80) are not drawn: they need compute shaders that GameMaker doesn't have.
- **Distortion** needs a copy of the picture behind the effect, which GameMaker doesn't give: it is not supported.
- **HTML5:** Effekseer's web runtime plays the sounds itself (not heard in a test); the sound functions and the sound
  callback do nothing there. One of the demo's effects, Fire ring (the editor's sample SimpleRingShape2), is not drawn
  there; why is not known yet. It has no layers (GMEffekseer hides the other handles while drawing) and no count of particles per handle.
- **Load only effects that you trust.** Cut and random files are refused (the tests try many), but Effekseer's
  runtime checks little of what is inside a file.
- Windows needs Direct3D 11, macOS and Linux OpenGL 2.1 or later, Android 6 and iOS 15 or later. HTML5 needs WebGL.

## Status

The self-test (2026-12-21) plays effects and reads the pixels back: where an effect lands in 2D and 3D is compared
with a square that GameMaker draws itself at the same point, with the same camera. It also tries wrong input, damaged
files, ends, pauses, layers, sounds, 3000 effects at once and starting again.

| | Checks passed, failed | On |
|---|---|---|
| Windows | 373, 0 | Intel HD Graphics 630, Direct3D 11 |
| Linux | 373, 0 | Ubuntu 24.04 in a virtual machine, Mesa's OpenGL 4.1 |
| HTML5 | 359, 0 | Edge without a window (WebGL). Sounds are the web runtime's, so fewer checks |
| macOS | not finished | the library was built (Apple Silicon and Intel), but is not in this repository yet: the Mac went offline. A first run before the last fixes passed 347 of 368: only the checks of where effects land failed, which the fixes since then put right on Linux and HTML5 |
| Android | not run | the libraries were built on the same Mac (arm64-v8a, armeabi-v7a, x86_64), not in this repository yet |
| iOS | not built | |

**Speed** (200 fireworks, 8000 particles): a step of 30 frames takes 100 ms on the Windows test PC, drawing them 6
ms.

### Never tried

- A real phone or tablet.
- Linux with a real graphics card.
- Firefox and Safari.
- Hearing a sound: the tests check what is asked of GameMaker's audio, with the volume at 0 or nothing played.
- Effects with GPU particles, distortion, or sounds in 3D.

## How it draws

Effekseer's renderer draws with GameMaker's own graphics device, straight into what GameMaker draws to (the screen or
a surface), between GameMaker's own drawing. It saves the states it changes and puts GameMaker's back.

| | Effekseer draws with |
|---|---|
| Windows | Direct3D 11, GameMaker's device and context |
| macOS, Linux | OpenGL, GameMaker's context |
| Android, iOS | OpenGL ES 3 (2), GameMaker's context |
| HTML5 | WebGL, Effekseer's web runtime (EffekseerForWebGL) in GameMaker's canvas |

## Research (2026-12-21)

- **YoYo Games** has no Effekseer extension for GameMaker, and none was found elsewhere. Effekseer has official
  plugins for Unity, Unreal and Godot.
- **The name.** The Effekseer project publishes no rules for its name or logo. This extension only says what it works
  with, does not use the logo, and carries the line above.
- **The runtime** is under the MIT License: Effekseer 1.80.8 (C++) and EffekseerForWebGL 1.80.8. It contains
  stb_image (public domain or MIT). [LICENSE-THIRD-PARTY.txt](LICENSE-THIRD-PARTY.txt) has them all.
- **The demo's effects** are samples of the Effekseer editor, under CC0, and examples of EffekseerForCpp (MIT). Thanks
  to the Effekseer project and to the samples' authors, AndrewFM and tktk.

## Build it yourself

| | |
|---|---|
| Fetch Effekseer | `tools/vendor.sh`; `docs/DOWNLOADS.md` has the files and their checksums |
| Change the functions | edit `source/spec.gmidl`, then `tools/extgen.sh <ssh name of a Mac>` |
| Windows | `tools/windows/efk_build.ps1`, test with `efk_task.ps1` |
| macOS | `tools/mac/efk_mac_build.sh`, test with `efk_mac_run.sh` |
| iOS | `tools/mac/efk_ios_build.sh`, test in the simulator with `efk_ios_sim.sh` |
| Linux | `tools/linux/efk_build.sh` (Ubuntu 22.04 or newer) |
| Android | `tools/mac/efk_android.sh` or `tools/windows/efk_android.ps1`, the demo's APK with `efk_apk.ps1` |
| HTML5 | `tools/web/run_web.sh` builds the demo and tests it in Edge |

[docs/HANDOFF.md](docs/HANDOFF.md) has the traps.

## Support

GMEffekseer is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva Games
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licence

Free, also in games that you sell. Your game's credits must have this line:

> Uses GMEffekseer by Kaguva Games

Give [LICENSE-THIRD-PARTY.txt](LICENSE-THIRD-PARTY.txt) with your game as well, or show its text. See [LICENSE](LICENSE).
