// GMEffekseer: the functions that need GameMaker itself (files, the camera, sounds). The others are in GMEffekseer_API.
//
//   Create:   effekseer_init();
//             fire = effekseer_effect_load("effects/Fire.efkefc");
//   Step:     effekseer_step();                       // once a step, in one instance
//             if (mouse_check_button_pressed(mb_left)) effekseer_play(fire, mouse_x, mouse_y, 0);
//   Draw:     effekseer_draw();                       // with the room's camera, over what was drawn before
//   Clean Up: effekseer_end();

/// @ignore
function __effekseer()
{
    static _g = { loads: {}, ends: {}, listening: false, matrices: -1, sounds: {}, playing: {}, sound_map: {}, sound_callback: undefined,
                  sound_volume: 1, sound_on: true, mode: EffekseerMode.Mode2D };
    return _g;
}

/// @func effekseer_init([max_instances], [max_squares], [folder])
/// @desc Starts Effekseer. Call it once, in a Create event or later, before the other functions.
///       HTML5: Effekseer's web runtime is fetched, which takes a moment. Effects can be loaded right away, they wait for it.
/// @param {Real} [max_instances] particles of all effects together (8000)
/// @param {Real} [max_squares] sprites drawn in one go (8000)
/// @param {String} [folder] HTML5: where effekseer.min.js and effekseer.wasm are ("" is html5game's Included Files)
/// @returns {Real} an EffekseerError: Ok is 0
function effekseer_init(_max_instances = 8000, _max_squares = 8000, _folder = "")
{
    var _g = __effekseer();
    if (!_g.listening) { __effekseer_set_listener(__effekseer_told); _g.listening = true; }
    if (os_type == os_windows && os_browser == browser_not_a_browser)
    {
        var _info = os_get_info();
        __effekseer_set_graphics(int64(_info[? "video_d3d11_device"]), int64(_info[? "video_d3d11_context"]));
        ds_map_destroy(_info);
    }
    return __effekseer_init(_max_instances, _max_squares, _folder);
}

/// @func effekseer_end()
/// @desc Ends everything: effects, handles, the sounds that they play. All effects and handles become invalid.
/// @returns {Real} an EffekseerError
function effekseer_end()
{
    var _g = __effekseer();
    __effekseer_sounds_stop_all();
    var _n = variable_struct_get_names(_g.sounds);
    for (var _i = 0; _i < array_length(_n); _i++)
    {
        var _s = _g.sounds[$ _n[_i]];
        if (_s.sound != -1 && _s.made) audio_free_buffer_sound(_s.sound);
        if (buffer_exists(_s.buffer)) buffer_delete(_s.buffer);
    }
    _g.sounds = {};
    _g.loads = {};
    _g.ends = {};
    if (buffer_exists(_g.matrices)) buffer_delete(_g.matrices);
    _g.matrices = -1;
    return effekseer_shutdown();
}

// everything that Effekseer tells comes in here
/// @ignore
function __effekseer_told(_what, _id, _name, _json)
{
    var _g = __effekseer(), _key = string(_id);
    switch (_what)
    {
        case 0:   // an effect: loaded, or a text that says why not
            var _f = _g.loads[$ _key];
            if (_f == undefined) return;
            variable_struct_remove(_g.loads, _key);
            if (_f != -1) _f(_id, _name == "");
            return;
        case 1:   // a handle ended
            var _e = _g.ends[$ _key];
            if (_e == undefined) return;
            variable_struct_remove(_g.ends, _key);
            _e(_id);
            return;
    }
    __effekseer_sound_event(_what, _id, _name, json_parse(_json));
}

// --------------------------------------------------------------------------------------------------------------------
// Effects
// --------------------------------------------------------------------------------------------------------------------

/// @ignore
function __effekseer_bytes(_filename)
{
    if (!file_exists(_filename) && !file_exists(string_lower(_filename)) && os_browser == browser_not_a_browser) return -1;
    var _b = buffer_load(_filename);
    // Linux, iPhone: Included Files have small letters there
    if (!buffer_exists(_b)) _b = buffer_load(string_lower(_filename));
    return _b;
}

/// @ignore
function __effekseer_folder(_filename)
{
    var _f = string_replace_all(_filename, "\\", "/"), _at = 0;
    for (var _i = string_length(_f); _i > 0; _i--) if (string_char_at(_f, _i) == "/") { _at = _i; break; }
    return _at > 0 ? string_copy(_f, 1, _at - 1) : "";
}

/// @func effekseer_effect_load(filename, [scale], [callback])
/// @desc Loads an effect (.efkefc or .efk) and the pictures, models, materials and curves that it names, from the same
///       folder as in the editor's project (an Included File, or any file that the game can read). Its sounds are
///       loaded when they first play (see effekseer_sound_map).
/// @param {String} filename
/// @param {Real} [scale] size of the effect: 1 is as in the editor
/// @param {Function} [callback] function(effect, ok), called one step later (HTML5: when its pictures are loaded)
/// @returns {Real} the effect, 0 when it can't be read (effekseer_last_error says why)
function effekseer_effect_load(_filename, _scale = 1, _callback = undefined)
{
    var _b = __effekseer_bytes(_filename);
    if (!buffer_exists(_b)) { show_debug_message($"GMEffekseer: no file \"{_filename}\""); return 0; }
    var _e = effekseer_effect_load_buffer(_b, __effekseer_folder(_filename), _scale, _callback);
    buffer_delete(_b);
    return _e;
}

/// @func effekseer_effect_load_buffer(buffer, folder, [scale], [callback], [offset], [size])
/// @desc Loads an effect that is in a buffer. folder: where the files that it names are ("" the game's folder). The
///       buffer can be deleted right after.
/// @returns {Real} the effect, 0 when it is damaged
function effekseer_effect_load_buffer(_buffer, _folder, _scale = 1, _callback = undefined, _offset = 0, _size = -1)
{
    if (_size < 0) _size = buffer_get_size(_buffer) - _offset;
    // the files that it names: given to Effekseer from here, so that they come out of an APK too
    var _need = json_parse(__effekseer_effect_needs(_buffer, _offset, _size, _folder));
    if (is_array(_need)) for (var _i = 0; _i < array_length(_need); _i++)
    {
        var _f = __effekseer_bytes(_need[_i]);
        if (!buffer_exists(_f)) { show_debug_message($"GMEffekseer: the effect needs \"{_need[_i]}\", which is not there"); continue; }
        __effekseer_file_put(_need[_i], _f, 0, buffer_get_size(_f));
        buffer_delete(_f);
    }
    var _e = __effekseer_effect_open(_buffer, _offset, _size, _folder, _scale);
    __effekseer_file_clear();
    if (_e != 0) __effekseer().loads[$ string(_e)] = _callback ?? -1;
    return _e;
}

/// @func effekseer_effect_get_info(effect)
/// @desc What the effect uses: { textures, normal_textures, distortion_textures, models, materials, sounds, curves,
///       folder, scale }. The lists hold file names as the effect names them.
/// @returns {Struct}
function effekseer_effect_get_info(_effect)
{
    var _s = json_parse(__effekseer_effect_describe(_effect));
    var _k = ["textures", "normal_textures", "distortion_textures", "models", "materials", "sounds", "curves"];
    for (var _i = 0; _i < array_length(_k); _i++) _s[$ _k[_i]] ??= [];
    return _s;
}

// --------------------------------------------------------------------------------------------------------------------
// Playing
// --------------------------------------------------------------------------------------------------------------------

/// @func effekseer_step([speed])
/// @desc Moves every effect on by the time of this step (delta_time). Call it once a step, in one instance only.
/// @param {Real} [speed] 1 is normal, 0.5 half as fast
/// @returns {Real} an EffekseerError
function effekseer_step(_speed = 1)
{
    // at most a quarter of a second at once: a game that was stopped (a window being dragged) doesn't jump
    return effekseer_update(min(delta_time / 1000000, 0.25) * 60 * max(_speed, 0));
}

/// @func effekseer_set_end_callback(handle, callback)
/// @desc callback: function(handle), called once when the handle ends by itself or is stopped. undefined: none.
function effekseer_set_end_callback(_handle, _callback)
{
    var _g = __effekseer();
    if (_callback == undefined) variable_struct_remove(_g.ends, string(_handle));
    else _g.ends[$ string(_handle)] = _callback;
}

/// @func effekseer_set_matrix(handle, matrix)
/// @desc Puts the handle where a matrix of matrix_build puts things (in room pixels in 2D, GameMaker's space in 3D). It
///       replaces position, rotation and scale until effekseer_set_rotation or effekseer_set_scale.
/// @param {Real} handle
/// @param {Array<Real>} matrix 16 numbers
/// @returns {Real} an EffekseerError
function effekseer_set_matrix(_handle, _matrix)
{
    static _b = buffer_create(64, buffer_fixed, 4);
    if (!is_array(_matrix) || array_length(_matrix) < 16) return EffekseerError.InvalidArgument;
    buffer_seek(_b, buffer_seek_start, 0);
    for (var _i = 0; _i < 16; _i++) buffer_write(_b, buffer_f32, _matrix[_i]);
    return __effekseer_set_matrix(_handle, _b);
}

/// @func effekseer_set_2d([pixels_per_unit])
/// @desc 2D (the default): positions are room pixels, y down; the effect's "up" is up on the screen. One unit of the
///       editor's grid is pixels_per_unit pixels. Call it before playing.
function effekseer_set_2d(_pixels_per_unit = 32)
{
    __effekseer().mode = EffekseerMode.Mode2D;
    return effekseer_set_mode(EffekseerMode.Mode2D, _pixels_per_unit);
}

/// @func effekseer_set_3d()
/// @desc 3D: positions are GameMaker's 3D space, and one unit of the editor is one unit there (scale effects with
///       effekseer_effect_load's scale). Effects are made with y up: turn them with effekseer_set_rotation in a z-up world.
function effekseer_set_3d()
{
    __effekseer().mode = EffekseerMode.Mode3D;
    return effekseer_set_mode(EffekseerMode.Mode3D, 1);
}

// --------------------------------------------------------------------------------------------------------------------
// Drawing
// --------------------------------------------------------------------------------------------------------------------

/// @func effekseer_draw([layer_mask])
/// @desc Draws the effects into the current target, with the current view and projection (matrix_get): the room's
///       camera in a Draw event, or the 3D camera that you set. Call it in a Draw event, where the effects should be
///       in front of what was drawn before. Effects test against the depth buffer when they were made so.
/// @param {Real} [layer_mask] which layers (effekseer_set_layer) to draw: bit 0 is layer 0. All of them when left out
/// @returns {Real} an EffekseerError
function effekseer_draw(_layer_mask = -1)
{
    var _g = __effekseer();
    if (!buffer_exists(_g.matrices)) _g.matrices = buffer_create(128, buffer_fixed, 4);
    var _b = _g.matrices, _v = matrix_get(matrix_view), _p = matrix_get(matrix_projection);
    buffer_seek(_b, buffer_seek_start, 0);
    for (var _i = 0; _i < 16; _i++) buffer_write(_b, buffer_f32, _v[_i]);
    for (var _i = 0; _i < 16; _i++) buffer_write(_b, buffer_f32, _p[_i]);
    var _target = surface_get_target();
    // what GameMaker still has to draw goes first. Its matrices are the right way up for every target and platform:
    // flag 1 (turn the picture over) is not needed
    draw_flush();
    var _flags = 0;
    if (os_browser != browser_not_a_browser)
    {
        // HTML5 only writes down what to draw: reading a pixel makes it draw now (GMEffekseer.js skips the reading)
        __effekseer_draw(_b, 0, 2);
        if (_target != -1) surface_getpixel(_target, 0, 0); else draw_getpixel(0, 0);
    }
    return __effekseer_draw(_b, _layer_mask, _flags);
}

// --------------------------------------------------------------------------------------------------------------------
// Sounds. Effekseer only says when a sound plays; GameMaker's audio plays it. By default the .wav file is read from
// the effect's folder (16-bit or 8-bit PCM). effekseer_sound_map gives a sound of the project instead.
// --------------------------------------------------------------------------------------------------------------------

/// @func effekseer_sound_map(file, sound)
/// @desc Plays a sound of the project (a Sound asset) where an effect plays a file: "Sound/Laser.wav", or only
///       "Laser.wav" for that file in any folder. sound -1: back to reading the file.
function effekseer_sound_map(_file, _sound)
{
    var _m = __effekseer().sound_map, _k = string_lower(string_replace_all(_file, "\\", "/"));
    if (_sound == -1) variable_struct_remove(_m, _k); else _m[$ _k] = _sound;
}

/// @func effekseer_set_sound_callback(callback)
/// @desc callback: function(handle, file, info) plays sounds itself instead of GMEffekseer, and returns the sound instance it
///       started (or -1) so that GMEffekseer can stop and pause it with the effect. info: { sound, volume, pitch, pan,
///       mode3d, x, y, z, distance }. undefined: GMEffekseer plays them.
function effekseer_set_sound_callback(_callback) { __effekseer().sound_callback = _callback; }

/// @func effekseer_set_sound_volume(volume)
/// @desc Gain of every effect sound, 0 to 1. 0 also keeps them from starting.
function effekseer_set_sound_volume(_volume) { __effekseer().sound_volume = clamp(_volume, 0, 1); }

/// @ignore
function __effekseer_sound_event(_what, _handle, _file, _info)
{
    var _g = __effekseer();
    if (!is_struct(_info)) return;
    var _key = string(_info[$ "sound"] ?? 0);
    if (_what == 2)
    {
        if (_g.sound_volume <= 0) return;
        var _inst = -1;
        if (_g.sound_callback != undefined) _inst = _g.sound_callback(_handle, _file, _info);
        else
        {
            var _snd = __effekseer_sound_get(_file);
            if (_snd == -1) return;
            var _gain = clamp(_info.volume, 0, 1) * _g.sound_volume, _pitch = max(power(2, _info.pitch), 0.05);
            if (_info.mode3d)
            {
                var _d = max(_info.distance, 1);
                _inst = audio_play_sound_at(_snd, _info.x, _info.y, _info.z, _d * 0.25, _d, 1, false, 0, _gain, 0, _pitch);
            }
            else _inst = audio_play_sound(_snd, 0, false, _gain, 0, _pitch);
        }
        if (_inst != undefined && _inst != -1) _g.playing[$ _key] = _inst;
        return;
    }
    var _i = _g.playing[$ _key];
    if (_i == undefined) return;
    if (_what == 3) { audio_stop_sound(_i); variable_struct_remove(_g.playing, _key); }
    else if (_what == 4) audio_pause_sound(_i);
    else if (_what == 5) audio_resume_sound(_i);
}

/// @ignore
function __effekseer_sounds_stop_all()
{
    var _g = __effekseer(), _n = variable_struct_get_names(_g.playing);
    for (var _i = 0; _i < array_length(_n); _i++) audio_stop_sound(_g.playing[$ _n[_i]]);
    _g.playing = {};
}

/// @ignore
function __effekseer_sound_get(_file)
{
    var _g = __effekseer(), _k = string_lower(_file);
    var _m = _g.sound_map[$ _k];
    if (_m == undefined)
    {
        var _short = _k, _at = 0;
        for (var _i = string_length(_k); _i > 0; _i--) if (string_char_at(_k, _i) == "/") { _at = _i; break; }
        if (_at > 0) _short = string_delete(_k, 1, _at);
        _m = _g.sound_map[$ _short];
    }
    if (_m != undefined) return _m;
    var _s = _g.sounds[$ _k];
    if (_s == undefined)
    {
        _s = __effekseer_wav(_file);
        _g.sounds[$ _k] = _s;
        if (_s.sound == -1) show_debug_message($"GMEffekseer: the sound \"{_file}\" can't be played (no file, or not 8/16-bit PCM WAV): map it with effekseer_sound_map");
    }
    return _s.sound;
}

// A PCM WAV file as a GameMaker buffer sound
/// @ignore
function __effekseer_wav(_file)
{
    var _r = { sound: -1, buffer: -1, made: false };
    var _b = __effekseer_bytes(_file);
    if (!buffer_exists(_b)) return _r;
    var _n = buffer_get_size(_b), _fmt = -1, _rate = 0, _ch = 0, _bits = 0, _data = -1, _len = 0;
    if (_n >= 12 && buffer_peek(_b, 0, buffer_u32) == 0x46464952 && buffer_peek(_b, 8, buffer_u32) == 0x45564157)   // RIFF, WAVE
    {
        var _at = 12;
        for (var _guard = 0; _guard < 256 && _at + 8 <= _n; _guard++)
        {
            var _id = buffer_peek(_b, _at, buffer_u32), _sz = buffer_peek(_b, _at + 4, buffer_u32);
            if (_id == 0x20746D66 && _at + 24 <= _n)   // "fmt "
            {
                _fmt = buffer_peek(_b, _at + 8, buffer_u16);
                _ch = buffer_peek(_b, _at + 10, buffer_u16);
                _rate = buffer_peek(_b, _at + 12, buffer_u32);
                _bits = buffer_peek(_b, _at + 22, buffer_u16);
            }
            else if (_id == 0x61746164) { _data = _at + 8; _len = min(_sz, _n - _data); break; }   // "data"
            _at += 8 + _sz + (_sz & 1);
        }
    }
    if ((_fmt == 1 || _fmt == 0xFFFE) && (_bits == 16 || _bits == 8) && (_ch == 1 || _ch == 2) && _rate >= 1000 && _rate <= 192000 && _data > 0 && _len > 0)
    {
        // a fixed buffer of its own: audio_create_buffer_sound refuses grow buffers on some platforms
        var _fb = buffer_create(_len, buffer_fixed, 1);
        buffer_copy(_b, _data, _len, _fb, 0);
        var _bytes = _bits / 8 * _ch;
        _len -= _len mod _bytes;
        if (_len > 0)
        {
            _r.sound = audio_create_buffer_sound(_fb, _bits == 16 ? buffer_s16 : buffer_u8, _rate, 0, _len, _ch == 2 ? audio_stereo : audio_mono);
            _r.made = _r.sound != -1;
        }
        _r.buffer = _fb;
        if (!_r.made) { buffer_delete(_fb); _r.buffer = -1; }
    }
    buffer_delete(_b);
    return _r;
}
