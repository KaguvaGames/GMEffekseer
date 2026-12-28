# GMEffekseer: every function

Effects are made in the free [Effekseer](https://effekseer.github.io) editor and saved as `.efkefc` (or exported as
`.efk`). Put the effect and the files it names (pictures, models, materials, curves, sounds) in the Included Files, in
the same folders as beside the editor's project.

```gml
// Create (one instance, for example a controller that stays all game)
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

Every function that can fail returns an `EffekseerError` (`Ok` is 0). `effekseer_last_error()` says why in words.

## Starting and ending

| Function | |
|---|---|
| `effekseer_init([max_instances], [max_squares], [folder])` | Starts Effekseer. `max_instances`: particles of all effects together (8000). `max_squares`: sprites drawn in one go (8000). `folder`, HTML5 only: where `effekseer.min.js` and `effekseer.wasm` are ("" is next to the game). On HTML5 the runtime is fetched first: `effekseer_is_ready()` says when it is there, but effects can be loaded at once, they wait for it. |
| `effekseer_end()` | Ends everything: effects, handles and their sounds. All of them become invalid. `effekseer_init` can start it again |
| `effekseer_is_ready()` | true when effects can be played |
| `effekseer_get_version()` | GMEffekseer's version, "1.0.0" |
| `effekseer_get_runtime_version()` | Effekseer's, "1.80.8" |
| `effekseer_get_renderer()` | what draws: "Direct3D 11", "OpenGL 3", "OpenGL ES 3", "WebGL 2 (Effekseer's web runtime)" |
| `effekseer_last_error()` | why the last call failed |

## Effects

| Function | |
|---|---|
| `effekseer_effect_load(filename, [scale], [callback])` | Loads an effect and the files it names, from the effect's folder. Returns the effect (0 when it can't be read). `scale`: 1 is as in the editor. `callback(effect, ok)` is called one step later (HTML5: when its pictures are there). A file that the effect names and that is missing is skipped: the effect plays without it, and the output log names it |
| `effekseer_effect_load_buffer(buffer, folder, [scale], [callback], [offset], [size])` | The same from a buffer. `folder`: where the files it names are |
| `effekseer_effect_destroy(effect)` | Frees it. Its handles stop |
| `effekseer_effect_get_state(effect)` | `EffekseerEffectState.None` (no such effect), `Loading`, `Ready`, `Failed` |
| `effekseer_effect_get_info(effect)` | `{ textures, normal_textures, distortion_textures, models, materials, sounds, curves, folder, scale }`: the files it uses |

## The world: 2D or 3D

| Function | |
|---|---|
| `effekseer_set_2d([pixels_per_unit])` | The default. Positions are room pixels, y down, and the effect's "up" is up on the screen. One unit of the editor's grid is `pixels_per_unit` pixels (32) |
| `effekseer_set_3d()` | Positions are GameMaker's 3D space, one unit of the editor is one unit. Effects are made with y up: in a z-up world turn them with `effekseer_set_rotation(h, 90, 0, 0)` |

Change it before playing: handles that play already are moved to the new world.

## Playing

| Function | |
|---|---|
| `effekseer_step([speed])` | Moves every effect on by the time of this step (`delta_time`). Once a step, in one instance |
| `effekseer_update(frames)` | The same by a number of frames of 1/60 s (0 to 600): for games with their own clock |
| `effekseer_play(effect, x, y, z)` | Plays it there. Returns a handle, 0 when it can't (`Full`: more particles than `max_instances`) |
| `effekseer_stop(handle)` | Stops it at once |
| `effekseer_stop_emitting(handle)` | No new particles; the ones there end their lives |
| `effekseer_stop_all()` | Stops every handle |
| `effekseer_exists(handle)` | true while it plays |
| `effekseer_set_end_callback(handle, callback)` | `callback(handle)`, once, when it ends by itself or is stopped. It comes a frame later, not inside the call that ended it. `undefined`: none |
| `effekseer_set_paused(handle, paused)`, `effekseer_get_paused(handle)` | |
| `effekseer_set_paused_all(paused)` | every handle |
| `effekseer_set_shown(handle, shown)`, `effekseer_get_shown(handle)` | A hidden handle goes on playing. Seen from the next `effekseer_step` (or `effekseer_update(0)`) |
| `effekseer_set_speed(handle, speed)`, `effekseer_get_speed(handle)` | 1 is normal, 0 to 1000 |
| `effekseer_set_frame(handle, frame)` | Jumps to that frame of the effect |
| `effekseer_set_random_seed(handle, seed)` | The same seed, the same particles |
| `effekseer_get_instance_count(handle)` | its particles (HTML5: 1 while it plays) |
| `effekseer_get_total_instance_count()` | the particles of all handles |

## Where it is

| Function | |
|---|---|
| `effekseer_set_position(handle, x, y, z)` | |
| `effekseer_get_position(handle, axis)` | axis 0, 1 or 2: x, y or z |
| `effekseer_set_rotation(handle, x, y, z)` | degrees around x, y and z |
| `effekseer_set_scale(handle, x, y, z)` | |
| `effekseer_set_matrix(handle, matrix)` | a matrix of `matrix_build` (16 numbers) in place of position, rotation and scale |
| `effekseer_set_target(handle, x, y, z)` | the point that effects with a "target" (homing particles) go to |

## The effect's own controls

| Function | |
|---|---|
| `effekseer_set_color(handle, colour, alpha)` | multiplies every particle's colour, as `image_blend` |
| `effekseer_set_dynamic_input(handle, index, value)`, `effekseer_get_dynamic_input(handle, index)` | the effect's dynamic inputs 0 to 3 (the editor's "Dynamic parameters") |
| `effekseer_send_trigger(handle, index)` | triggers 0 to 3 of the effect |
| `effekseer_set_layer(handle, layer)` | 0 to 31, for `effekseer_draw`'s `layer_mask`. Seen from the next step, as `set_shown` |

## Drawing

| Function | |
|---|---|
| `effekseer_draw([layer_mask])` | Draws the effects into the current target, with the current camera (`matrix_get(matrix_view)` and `matrix_projection`): in a Draw event that is the room's view, or the 3D camera that you set. They go over what was drawn before, and test against the depth buffer where the effect asks for it. `layer_mask`: bit 0 is layer 0; all when left out |

Draw them where they belong: in the Draw event of an object at the right depth, or into a surface. Several calls a frame
are fine (for example one per layer, or per view).

## Sounds

Effekseer says when an effect plays a sound; GameMaker's audio plays it. By default GMEffekseer reads the `.wav` file
(8 or 16-bit PCM) from the effect's folder the first time.

| Function | |
|---|---|
| `effekseer_sound_map(file, sound)` | plays a Sound asset of the project where an effect plays `file` ("Sound/Laser.wav", or only "Laser.wav" for that file in any folder). `sound` -1: the file again |
| `effekseer_set_sound_callback(callback)` | `callback(handle, file, info)` plays the sounds itself and returns the sound instance (or -1). `info`: `{ volume, pitch, pan, mode3d, x, y, z, distance }`, `pitch` in octaves. `undefined`: GMEffekseer plays them |
| `effekseer_set_sound_volume(volume)` | 0 to 1 for every effect sound. 0 starts none |

**HTML5:** Effekseer's web runtime plays the sounds itself (Web Audio). The three functions above do nothing there.

## HTML5

- Add the Included Files `effekseer.min.js` and `effekseer.wasm` (set to HTML5 only, as in the demo).
- The runtime comes after `effekseer_init`: wait for `effekseer_is_ready()`, or for the effects' callbacks.
- The effect's files are fetched from the server. A name is tried as it is, then in small letters.
- No layers there: `effekseer_draw`'s mask hides the other handles while it draws.
- WebGL must be Required in the game's HTML5 options.
- See "3D cameras" below.

## 3D cameras

GameMaker draws a perspective camera upside down with OpenGL and WebGL (seen on Linux and HTML5) compared with
Direct3D on Windows, its own models too. The demo turns its projection there:

```gml
var _p = matrix_build_projection_perspective_fov(50, width / height, 0.1, 200);
if (os_type != os_windows || os_browser != browser_not_a_browser) _p[5] = -_p[5];
```

Effects always follow GameMaker's matrices, so they stay with your models either way.

### Worlds with z up

Effects are made with y up. If z is up in your game, turn the view for them instead of each effect. Pictures that face the
camera stay upright that way; with `effekseer_set_rotation(handle, 90, 0, 0)` flares and falling sparks come out crooked.

```gml
// an effect's x, y, z are your x, z, -y
var _upright = [1, 0, 0, 0,  0, 0, 1, 0,  0, -1, 0, 0,  0, 0, 0, 1], _view = matrix_get(matrix_view);
matrix_set(matrix_view, matrix_multiply(_upright, _view));
effekseer_draw();
matrix_set(matrix_view, _view);

effekseer_play(fire, x, z, -y);   // positions the same way
```

### Smoke that ends in a straight line

Smoke is flat pictures, and where one goes into the floor you see a line. Draw the floor with `gpu_set_zwriteenable(false)`,
before everything else: walls and models still hide effects, and the floor no longer cuts them.

### Distortion

Effects that bend the background use what is in the target at that moment. Draw the world first, then the effects.

## Platforms

Effekseer draws with GameMaker's own graphics device: Direct3D 11 on Windows, OpenGL on macOS and Linux, OpenGL ES on
Android and iOS, WebGL on HTML5. Not supported: the editor's GPU particles, and on HTML5 distortion.
