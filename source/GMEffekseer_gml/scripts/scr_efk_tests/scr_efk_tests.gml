// The autotest: every function, wrong input, where effects land on the screen (beside GameMaker's own drawing of the
// same point, in 2D and 3D), sounds, and the demo's pages to look at. All of it runs in the Draw event.

function EfkAutotest() constructor
{
    global.efk_run = self;
    only = "";
    for (var _i = 0; _i <= parameter_count(); _i++) if (string_pos("-only=", parameter_string(_i)) == 1) only = string_replace_all(string_delete(parameter_string(_i), 1, 6), "_", " ");
    web = os_browser != browser_not_a_browser;
    passed = 0; failed = 0; bad_here = 0; lines = []; part = "start";
    plan = []; at = 0; frames = 0; ended = false; before = 0; time = 0; demo = false;
    told = []; ends = []; heard = []; surface = -1; loaded = {}; handle = 0; shot_time = 0; rounds = 0; extra = [];
    middle = 0; missing = 0; other_handle = 0; square_size = 1; format = undefined; gone_at = -1;

    static log = function(_line)
    {
        array_push(lines, _line);
        show_debug_message("EFK: " + _line);
        // at once into a file as well: after a crash it says how far it came
        if (web) return;
        var _f = array_length(lines) == 1 ? file_text_open_write("gmeffekseer_autotest_trace.txt") : file_text_open_append("gmeffekseer_autotest_trace.txt");
        file_text_write_string(_f, _line + "\n");
        file_text_close(_f);
    };
    static ok = function(_good, _what)
    {
        if (_good) { passed++; return true; }
        failed++; bad_here++;
        if (bad_here <= 15) log($"  FAILED {part}: {_what}   [{effekseer_last_error()}]");
        return false;
    };
    static same = function(_a, _b, _what) { return ok(_a == _b, $"{_what}: {_a}, not {_b}"); };
    static near = function(_a, _b, _what, _by = 0.01) { return ok(is_real(_a) && abs(_a - _b) <= _by, $"{_what}: {_a}, not {_b}"); };
    static write = function(_end)
    {
        if (web) return;
        var _f = file_text_open_write("gmeffekseer_autotest_log.txt");
        for (var _i = 0; _i < array_length(lines); _i++) file_text_write_string(_f, lines[_i] + "\n");
        file_text_write_string(_f, _end);
        file_text_close(_f);
    };
    // each step of the plan is [name, function(frame)]: called every frame until it returns true
    static add = function(_name, _f, _always = false) { if (_always || only == "" || string_pos(only, _name) > 0) array_push(plan, [_name, _f]); };

    static step = function()
    {
        if (ended) return;
        if (at >= array_length(plan))
        {
            ended = true;
            var _result = failed == 0 && (passed > 250 || only != "") ? "PASS" : "FAIL";
            log($"{passed} passed, {failed} failed");
            write($"RESULT={_result}\n");
            show_debug_message($"EFK: RESULT={_result}");
            if (!web) game_end();
            return;
        }
        var _p = plan[at];
        if (frames == 0) { part = _p[0]; log(part + "..."); before = passed + failed; bad_here = 0; time = get_timer(); }
        frames++;
        var _f = _p[1], _over = false;
        // an error in one part is written down, and the next part goes on
        try { _over = _f(frames); }
        catch (_e) { ok(false, $"error: {_e.message} {_e.stacktrace} ({typeof(_f)} {_f})"); _over = true; }
        if (!_over)
        {
            if (frames < 1800) return;
            ok(false, "this never ended");
        }
        log($"{part}: {passed + failed - before} checks, {bad_here} failed, {(get_timer() - time) div 1000} ms");
        at++; frames = 0;
    };
    static draw = function()
    {
        for (var _i = max(0, array_length(lines) - 28), _y = 16; _i < array_length(lines); _i++) { efk_text(16, _y, lines[_i], #c9d6e2, 1); _y += 24; }
    };

    // --- helpers
    static on = function(_w, _h)
    {
        if (surface_exists(surface) && (surface_get_width(surface) != _w || surface_get_height(surface) != _h)) surface_free(surface);
        if (!surface_exists(surface)) surface = surface_create(_w, _h);
        return surface;
    };
    // where the bright pixels of a surface are: { n, x, y, r, g, b } (the middle of them, and their mean colour)
    static bright = function(_s, _limit = 60)
    {
        var _w = surface_get_width(_s), _h = surface_get_height(_s), _n = _w * _h * 4;
        var _b = buffer_create(_n, buffer_fixed, 1);
        buffer_get_surface(_b, _s, 0);
        var _c = 0, _sx = 0, _sy = 0, _r = 0, _g = 0, _bl = 0;
        for (var _i = 0; _i < _n; _i += 4)
        {
            if ((buffer_peek(_b, _i, buffer_u32) & 0xFFFFFF) == 0) continue;
            var _cr = buffer_peek(_b, _i, buffer_u8), _cg = buffer_peek(_b, _i + 1, buffer_u8), _cb = buffer_peek(_b, _i + 2, buffer_u8);
            if (max(_cr, _cg, _cb) < _limit) continue;
            var _p = _i div 4;
            _c++; _sx += _p mod _w; _sy += _p div _w; _r += _cr; _g += _cg; _bl += _cb;
        }
        buffer_delete(_b);
        if (_c == 0) return { n: 0, x: -1, y: -1, r: 0, g: 0, b: 0 };
        return { n: _c, x: _sx / _c, y: _sy / _c, r: _r / _c, g: _g / _c, b: _bl / _c };
    };
    // runs effects on by some frames
    static run = function(_frames) { same(effekseer_update(_frames), EffekseerError.Ok, "update"); };
    // draws the effects over black into a surface, with the surface's own camera (2D)
    static look2d = function(_w, _h)
    {
        var _s = on(_w, _h);
        surface_set_target(_s);
        draw_clear(c_black);
        var _r = effekseer_draw();
        surface_reset_target();
        return _r;
    };
    static cam3d = function() { return [matrix_build_lookat(0, -10, 2, 0, 0, 0, 0, 0, 1), matrix_build_projection_perspective_fov(60, 1, 0.1, 100)]; };
    // the same with a 3D camera; GameMaker's own little square at a 3D point is drawn in another surface to compare
    static look3d = function(_w, _h, _mark = undefined)
    {
        var _s = on(_w, _h), _c = cam3d();
        surface_set_target(_s);
        draw_clear(c_black);
        var _ov = matrix_get(matrix_view), _op = matrix_get(matrix_projection);
        matrix_set(matrix_view, _c[0]); matrix_set(matrix_projection, _c[1]);
        var _r = effekseer_draw();
        matrix_set(matrix_view, _ov); matrix_set(matrix_projection, _op);
        surface_reset_target();
        return _r;
    };
    // a flat square of GameMaker's own, at y (facing the camera, which looks along +y)
    static quad3d = function(_x, _y, _z, _half, _colour)
    {
        if (format == undefined) { vertex_format_begin(); vertex_format_add_position_3d(); vertex_format_add_colour(); format = vertex_format_end(); }
        var _vb = vertex_create_buffer();
        vertex_begin(_vb, format);
        var _p = [-1, -1, 1, -1, 1, 1, -1, -1, 1, 1, -1, 1];
        for (var _k = 0; _k < 12; _k += 2) { vertex_position_3d(_vb, _x + _p[_k] * _half, _y, _z + _p[_k + 1] * _half); vertex_colour(_vb, _colour, 1); }
        vertex_end(_vb);
        vertex_submit(_vb, pr_trianglelist, -1);
        vertex_delete_buffer(_vb);
    };
    static mark3d = function(_w, _h, _x, _y, _z)
    {
        var _s = surface_create(_w, _h), _c = cam3d();
        surface_set_target(_s);
        draw_clear(c_black);
        var _ov = matrix_get(matrix_view), _op = matrix_get(matrix_projection);
        matrix_set(matrix_view, _c[0]); matrix_set(matrix_projection, _c[1]);
        quad3d(_x, _y, _z, 0.2, c_white);
        matrix_set(matrix_view, _ov); matrix_set(matrix_projection, _op);
        surface_reset_target();
        var _b = bright(_s);
        surface_free(_s);
        return _b;
    };
    static load = function(_name, _file, _scale = 1)
    {
        var _e = effekseer_effect_load(_file, _scale, function(_effect, _good) { array_push(told, [_effect, _good]); });
        loaded[$ _name] = _e;
        return ok(_e > 0, $"load {_file}");
    };

    // ------------------------------------------------------------------------------------------------------- the plan
    add("start", function(_n)
    {
        if (_n == 1)
        {
            ok(string_length(effekseer_get_version()) > 0, "version");
            same(effekseer_get_runtime_version(), "1.80.8", "runtime version");
            same(effekseer_is_ready(), false, "ready before effekseer_init");
            same(effekseer_effect_load("effects/laser01.efkefc"), 0, "an effect before effekseer_init");
            same(effekseer_play(1, 0, 0, 0), 0, "play before effekseer_init");
            same(effekseer_exists(1), false, "handle 1");
            same(effekseer_update(1), EffekseerError.NotReady, "update before effekseer_init");
            same(effekseer_draw(), EffekseerError.NotReady, "draw before effekseer_init");
            same(effekseer_stop_all(), EffekseerError.NotReady, "stop all before effekseer_init");
            same(effekseer_get_total_instance_count(), 0, "particles before effekseer_init");
            same(effekseer_shutdown(), EffekseerError.Ok, "shutdown before effekseer_init");
            same(effekseer_init(-5, 0), EffekseerError.InvalidArgument, "effekseer_init with no room");
            if (!same(effekseer_init(), EffekseerError.Ok, "effekseer_init")) return true;
            same(effekseer_init(), EffekseerError.Ok, "effekseer_init again");
            told = [];
            // effects may be asked for at once, also where the runtime is still on its way (HTML5)
            var _l = efk_demo_effects();
            for (var _i = 0; _i < array_length(_l); _i++) load(_l[_i][0], _l[_i][1], _l[_i][2]);
            load("green", "effects/square_g.efkefc", 0.1);
            load("blue", "effects/square_b.efkefc", 0.1);
            same(array_length(told), 0, "the callbacks come later");
            return false;
        }
        var _names = variable_struct_get_names(loaded), _want = 0;
        for (var _i = 0; _i < array_length(_names); _i++) if (loaded[$ _names[_i]] > 0) _want++;
        if (array_length(told) < _want) return false;
        var _good = 0;
        for (var _i = 0; _i < array_length(told); _i++) if (told[_i][1]) _good++; else log($"  effect {told[_i][0]} failed: {effekseer_last_error()}");
        same(_good, _want, "every effect loaded");
        same(effekseer_is_ready(), true, "ready");
        for (var _i = 0; _i < array_length(_names); _i++) same(effekseer_effect_get_state(loaded[$ _names[_i]]), EffekseerEffectState.Ready, $"the state of {_names[_i]}");
        same(effekseer_effect_get_state(99999), EffekseerEffectState.None, "no effect's state");
        log($"  GMEffekseer {effekseer_get_version()}, Effekseer {effekseer_get_runtime_version()}, {effekseer_get_renderer()}");
        ok(string_length(effekseer_get_renderer()) > 0, "the renderer's name");
        return true;
    }, true);

    add("effect info", function(_n)
    {
        var _i = effekseer_effect_get_info(loaded.Laser);
        same(array_length(_i.textures), 3, "laser: pictures");
        ok(array_contains(_i.textures, "Texture/LaserMain01.png") || array_contains(_i.textures, "effects/Texture/LaserMain01.png"), $"laser: its picture is named ({_i.textures})");
        same(array_length(_i.sounds), 0, "laser: no sounds");
        near(_i.scale, 1, "laser: scale");
        var _m = effekseer_effect_get_info(loaded.Arrows);
        same(array_length(_m.models), 1, "arrows: a model");
        var _t = effekseer_effect_get_info(loaded[$ "Toon hit"]);
        same(array_length(_t.materials), 2, "toon hit: two materials");
        ok(array_length(_t.models) >= 1, "toon hit: models");
        var _s = effekseer_effect_get_info(loaded[$ "Sound ring"]);
        same(array_length(_s.sounds), 1, "sound ring: a sound");
        if (array_length(_s.sounds) > 0) ok(string_pos("laser.wav", string_lower(_s.sounds[0])) > 0, $"sound ring: the sound's file {_s.sounds[0]}");
        log($"  laser {json_stringify(_i)}");
        var _none = effekseer_effect_get_info(12345);
        same(array_length(_none.textures), 0, "no effect: nothing");
        return true;
    });

    add("damaged effects", function(_n)
    {
        if (_n == 1)
        {
            told = [];
            same(effekseer_effect_load("effects/no_such_effect.efkefc"), 0, "a file that isn't there");
            var _b = buffer_load("effects/laser01.efkefc");
            if (!buffer_exists(_b)) _b = buffer_load("effects/laser01.efkefc");
            if (!ok(buffer_exists(_b), "the laser's bytes")) return true;
            var _made = 0;
            // the effect cut short in 12 places: refused or loaded, never a crash
            for (var _i = 0; _i < 12; _i++)
            {
                var _size = floor(buffer_get_size(_b) * _i / 12);
                var _e = effekseer_effect_load_buffer(_b, "effects", 1, function(_effect, _good) { array_push(told, [_effect, _good]); }, 0, _size);
                if (_e != 0) { _made++; array_push(extra, _e); }
            }
            log($"  {_made} of 12 cut effects were taken");
            // random bytes, and random bytes with the right first four
            var _r = buffer_create(4000, buffer_fixed, 1);
            random_set_seed(7);
            for (var _i = 0; _i < 4000; _i++) buffer_poke(_r, _i, buffer_u8, irandom(255));
            same(effekseer_effect_load_buffer(_r, "", 1), 0, "random bytes");
            buffer_poke(_r, 0, buffer_u8, ord("S")); buffer_poke(_r, 1, buffer_u8, ord("K")); buffer_poke(_r, 2, buffer_u8, ord("F")); buffer_poke(_r, 3, buffer_u8, ord("E"));
            var _e2 = effekseer_effect_load_buffer(_r, "", 1);
            if (_e2 != 0) array_push(extra, _e2);
            log($"  random bytes that start with SKFE: {_e2 == 0 ? "refused" : "taken"}");
            buffer_delete(_r);
            // an offset in the middle of a bigger buffer
            var _c = buffer_create(buffer_get_size(_b) + 300, buffer_fixed, 1);
            buffer_copy(_b, 0, buffer_get_size(_b), _c, 123);
            middle = effekseer_effect_load_buffer(_c, "effects", 1, function(_effect, _good) { array_push(told, [_effect, _good]); }, 123, buffer_get_size(_b));
            ok(middle > 0, "an effect in the middle of a buffer");
            same(effekseer_effect_load_buffer(_c, "effects", 1, undefined, 100000, 10), 0, "an offset past the end");
            same(effekseer_effect_load_buffer(_c, "effects", 1, undefined, 0, 0), 0, "no bytes");
            buffer_delete(_c);
            buffer_delete(_b);
            // the effect's pictures missing: it loads, without them
            missing = effekseer_effect_load_buffer(buffer_load("effects/laser01.efkefc"), "nowhere", 1, function(_effect, _good) { array_push(told, [_effect, _good]); });
            ok(missing > 0, "an effect whose pictures are missing");
            return false;
        }
        if (_n < 10) return false;
        var _h = effekseer_play(middle, 10, 10, 0);
        ok(_h > 0, "the one from the middle of a buffer plays");
        var _h2 = effekseer_play(missing, 10, 10, 0);
        ok(_h2 > 0, "the one without pictures plays");
        // the taken ones are played and drawn too
        for (var _i = 0; _i < array_length(extra); _i++) effekseer_play(extra[_i], 50, 50, 0);
        run(10);
        same(look2d(64, 64), EffekseerError.Ok, "drawn");
        effekseer_stop_all();
        run(1);
        for (var _i = 0; _i < array_length(extra); _i++) same(effekseer_effect_destroy(extra[_i]), EffekseerError.Ok, "destroy a cut one");
        same(effekseer_effect_destroy(middle), EffekseerError.Ok, "destroy");
        same(effekseer_effect_destroy(middle), EffekseerError.InvalidHandle, "destroy twice");
        same(effekseer_effect_destroy(missing), EffekseerError.Ok, "destroy the one without pictures");
        extra = [];
        return true;
    });

    add("handles", function(_n)
    {
        effekseer_set_2d();
        var _h = effekseer_play(loaded.Fireworks, 100, 200, 0);
        ok(_h > 0, "play");
        same(effekseer_exists(_h), true, "it exists");
        same(effekseer_play(0, 0, 0, 0), 0, "play no effect");
        same(effekseer_play(99999, 0, 0, 0), 0, "play an effect that isn't there");
        near(effekseer_get_position(_h, 0), 100, "x", 0.01);
        near(effekseer_get_position(_h, 1), 200, "y", 0.01);
        near(effekseer_get_position(_h, 2), 0, "z", 0.01);
        same(effekseer_set_position(_h, -50.5, 1234.25, 7), EffekseerError.Ok, "move");
        near(effekseer_get_position(_h, 0), -50.5, "x after", 0.01);
        near(effekseer_get_position(_h, 1), 1234.25, "y after", 0.01);
        near(effekseer_get_position(_h, 2), 7, "z after", 0.01);
        same(effekseer_set_rotation(_h, 10, 20, 30), EffekseerError.Ok, "rotation");
        same(effekseer_set_scale(_h, 2, 2, 2), EffekseerError.Ok, "scale");
        same(effekseer_set_matrix(_h, matrix_build(300, 40, 0, 0, 0, 45, 1, 1, 1)), EffekseerError.Ok, "a matrix");
        near(effekseer_get_position(_h, 0), 300, "x from the matrix", 0.01);
        near(effekseer_get_position(_h, 1), 40, "y from the matrix", 0.01);
        same(effekseer_set_matrix(_h, [1, 2, 3]), EffekseerError.InvalidArgument, "a short matrix");
        same(effekseer_set_target(_h, 10, 10, 0), EffekseerError.Ok, "target");
        same(effekseer_set_color(_h, c_red, 0.5), EffekseerError.Ok, "colour");
        same(effekseer_set_speed(_h, 2), EffekseerError.Ok, "speed");
        near(effekseer_get_speed(_h), 2, "speed after");
        same(effekseer_set_paused(_h, true), EffekseerError.Ok, "pause");
        same(effekseer_get_paused(_h), true, "paused");
        same(effekseer_set_paused(_h, false), EffekseerError.Ok, "go on");
        same(effekseer_get_paused(_h), false, "not paused");
        same(effekseer_set_shown(_h, false), EffekseerError.Ok, "hide");
        same(effekseer_get_shown(_h), false, "hidden");
        same(effekseer_set_shown(_h, true), EffekseerError.Ok, "show");
        same(effekseer_get_shown(_h), true, "shown");
        for (var _i = 0; _i < 4; _i++)
        {
            same(effekseer_set_dynamic_input(_h, _i, _i * 1.5 + 0.25), EffekseerError.Ok, $"dynamic input {_i}");
            near(effekseer_get_dynamic_input(_h, _i), _i * 1.5 + 0.25, $"dynamic input {_i} after");
        }
        same(effekseer_set_dynamic_input(_h, 4, 1), EffekseerError.InvalidArgument, "dynamic input 4");
        same(effekseer_set_dynamic_input(_h, -1, 1), EffekseerError.InvalidArgument, "dynamic input -1");
        for (var _i = 0; _i < 4; _i++) same(effekseer_send_trigger(_h, _i), EffekseerError.Ok, $"trigger {_i}");
        same(effekseer_send_trigger(_h, 4), EffekseerError.InvalidArgument, "trigger 4");
        same(effekseer_set_layer(_h, 3), EffekseerError.Ok, "layer");
        same(effekseer_set_layer(_h, 32), EffekseerError.InvalidArgument, "layer 32");
        same(effekseer_set_random_seed(_h, 1234), EffekseerError.Ok, "random seed");
        same(effekseer_set_frame(_h, 20), EffekseerError.Ok, "go to frame 20");
        run(1);
        ok(effekseer_get_instance_count(_h) > 0, $"it has particles ({effekseer_get_instance_count(_h)})");
        ok(effekseer_get_total_instance_count() > 0, "particles in all");
        same(effekseer_stop_emitting(_h), EffekseerError.Ok, "stop emitting");
        same(effekseer_stop(_h), EffekseerError.Ok, "stop");
        run(1);
        same(effekseer_exists(_h), false, "gone after stop");
        // whatever is asked of a handle that isn't there
        var _bad = [_h, 0, -1, 99999];
        for (var _i = 0; _i < array_length(_bad); _i++)
        {
            var _b = _bad[_i];
            same(effekseer_exists(_b), false, $"handle {_b} exists");
            same(effekseer_stop(_b), EffekseerError.InvalidHandle, $"stop {_b}");
            same(effekseer_set_position(_b, 1, 2, 3), EffekseerError.InvalidHandle, $"move {_b}");
            same(effekseer_get_position(_b, 0), 0, $"x of {_b}");
            same(effekseer_set_speed(_b, 1), EffekseerError.InvalidHandle, $"speed of {_b}");
            same(effekseer_get_paused(_b), false, $"paused {_b}");
            same(effekseer_get_instance_count(_b), 0, $"particles of {_b}");
            same(effekseer_set_matrix(_b, matrix_build_identity()), EffekseerError.InvalidHandle, $"matrix of {_b}");
        }
        same(effekseer_get_position(_h, 5), 0, "axis 5");
        return true;
    });

    add("ends and pauses", function(_n)
    {
        if (_n == 1)
        {
            ends = [];
            handle = effekseer_play(loaded[$ "Toon hit"], 50, 50, 0);
            effekseer_set_end_callback(handle, function(_h) { array_push(ends, _h); });
            var _o = effekseer_play(loaded[$ "Toon hit"], 60, 60, 0);
            effekseer_set_end_callback(_o, function(_h) { array_push(ends, _h); });
            effekseer_set_end_callback(_o, undefined);   // taken back: never told
            other_handle = _o;
            // all paused: nothing goes on
            same(effekseer_set_paused_all(true), EffekseerError.Ok, "pause all");
            run(500);
            same(effekseer_exists(handle), true, "paused, it doesn't end");
            same(effekseer_set_paused_all(false), EffekseerError.Ok, "go on, all");
            return false;
        }
        run(10);
        if (effekseer_exists(handle) || effekseer_exists(other_handle))
        {
            if (_n > 400) { ok(false, "the toon hit never ends"); return true; }
            return false;
        }
        // the tells come between frames: wait for them
        if (gone_at < 0) gone_at = _n;
        if (_n < gone_at + 3) return false;
        gone_at = -1;
        same(array_length(ends), 1, "one end told");
        if (array_length(ends) > 0) same(ends[0], handle, "the end's handle");
        // stopping one tells too
        ends = [];
        var _h = effekseer_play(loaded.Fireworks, 0, 0, 0);
        effekseer_set_end_callback(_h, function(_h) { array_push(ends, _h); });
        effekseer_stop(_h);
        run(1);
        return true;
    });

    add("ends and pauses: told after stop", function(_n)
    {
        if (_n < 3) return false;
        same(array_length(ends), 1, "a stopped handle is told");
        var _hs = [];
        repeat (20) array_push(_hs, effekseer_play(loaded.Fireworks, 0, 0, 0));
        run(1);
        same(effekseer_stop_all(), EffekseerError.Ok, "stop all");
        run(1); run(1);
        var _left = 0;
        for (var _i = 0; _i < 20; _i++) if (effekseer_exists(_hs[_i])) _left++;
        same(_left, 0, "all stopped");
        same(effekseer_get_total_instance_count(), 0, "no particles");
        return true;
    });

    add("2D: where effects land", function(_n)
    {
        effekseer_set_2d(32);
        // the red square at places of a 256 x 192 surface: its middle is there, as GameMaker's own drawing would be
        var _spots = [[64, 48], [192, 48], [64, 150], [190, 140], [128, 96]];
        for (var _i = 0; _i < array_length(_spots); _i++)
        {
            effekseer_stop_all();
            run(1);
            var _h = effekseer_play(loaded[$ "Red square"], _spots[_i][0], _spots[_i][1], 0);
            run(5);
            same(look2d(256, 192), EffekseerError.Ok, "draw");
            var _b = bright(surface);
            if (_i == 0) log($"  the red square: {_b.n} pixels, from {_b.x},{_b.y}");
            ok(_b.n > 20, $"the square shows at {_spots[_i]}");
            near(_b.x, _spots[_i][0], $"its middle x at {_spots[_i]}", 2.5);
            near(_b.y, _spots[_i][1], $"its middle y at {_spots[_i]}", 2.5);
            var _c = surface_getpixel(surface, round(_b.x), round(_b.y));
            ok(color_get_red(_c) > 100 && color_get_red(_c) > color_get_green(_c) * 2 && color_get_red(_c) > color_get_blue(_c) * 2, $"it is red ({color_get_red(_c)},{color_get_green(_c)},{color_get_blue(_c)})");
            if (_i == 0) { square_size = _b.n; if (!web && os_type != os_android) surface_save(surface, "gmeffekseer_autotest_2d.png"); }
        }
        // twice the size, by the effect's scale or by pixels per unit
        effekseer_stop_all(); run(1);
        var _h = effekseer_play(loaded[$ "Red square"], 128, 96, 0);
        effekseer_set_scale(_h, 2, 2, 2);
        run(5);
        look2d(256, 192);
        near(bright(surface).n / square_size, 4, "scale 2 covers 4 times as much", 0.6);
        effekseer_stop_all(); run(1);
        effekseer_set_2d(16);
        effekseer_play(loaded[$ "Red square"], 128, 96, 0);
        run(5);
        look2d(256, 192);
        near(bright(surface).n / square_size, 0.25, "16 pixels a unit: a quarter", 0.1);
        effekseer_set_2d(32);
        // colours: green and blue squares, and the red one tinted
        effekseer_stop_all(); run(1);
        effekseer_play(loaded.green, 64, 96, 0);
        effekseer_play(loaded.blue, 192, 96, 0);
        run(5);
        look2d(256, 192);
        var _g = surface_getpixel(surface, 64, 96), _bl = surface_getpixel(surface, 192, 96);
        ok(color_get_green(_g) > 100 && color_get_red(_g) < 60 && color_get_blue(_g) < 60, $"green ({color_get_red(_g)},{color_get_green(_g)},{color_get_blue(_g)})");
        ok(color_get_blue(_bl) > 100 && color_get_red(_bl) < 60 && color_get_green(_bl) < 60, $"blue ({color_get_red(_bl)},{color_get_green(_bl)},{color_get_blue(_bl)})");
        effekseer_stop_all(); run(1);
        _h = effekseer_play(loaded[$ "Red square"], 128, 96, 0);
        effekseer_set_color(_h, c_black, 1);
        run(5);
        look2d(256, 192);
        ok(bright(surface).n < 10, "tinted black, it is gone");
        effekseer_set_color(_h, c_white, 1);
        effekseer_set_shown(_h, false);
        effekseer_update(0);   // Effekseer takes shown and layers at its next update
        look2d(256, 192);
        same(bright(surface).n, 0, "hidden: nothing");
        effekseer_set_shown(_h, true);
        // layers: only those asked for are drawn
        effekseer_set_layer(_h, 2);
        effekseer_update(0);
        var _s = on(256, 192);
        surface_set_target(_s); draw_clear(c_black); effekseer_draw(1 << 2); surface_reset_target();
        ok(bright(surface).n > 20, "layer 2 drawn");
        surface_set_target(_s); draw_clear(c_black); effekseer_draw(1); surface_reset_target();
        same(bright(surface).n, 0, "only layer 0: not drawn");
        effekseer_stop_all(); run(1);
        return true;
    });

    add("2D: over the game's drawing", function(_n)
    {
        // a game's drawing that is not flushed yet goes first; GameMaker's drawing after the effects is in front
        effekseer_stop_all(); run(1);
        effekseer_play(loaded[$ "Red square"], 128, 96, 0);
        run(5);
        var _s = on(256, 192);
        surface_set_target(_s);
        draw_clear(c_black);
        draw_set_colour(c_blue); draw_rectangle(0, 0, 255, 191, false);
        effekseer_draw();
        draw_set_colour(c_lime); draw_rectangle(0, 0, 40, 40, false);
        draw_set_colour(c_white);
        surface_reset_target();
        var _c = surface_getpixel(_s, 128, 96);
        ok(color_get_red(_c) > 100, $"the square is over the blue ({color_get_red(_c)},{color_get_green(_c)},{color_get_blue(_c)})");
        // (200,150): on the iOS simulator GameMaker's own rectangle doesn't reach the surface's far corner, Effekseer or not
        _c = surface_getpixel(_s, 200, 150);
        ok(color_get_blue(_c) > 200 && color_get_red(_c) < 40, $"blue around it ({color_get_red(_c)},{color_get_green(_c)},{color_get_blue(_c)})");
        _c = surface_getpixel(_s, 20, 20);
        ok(color_get_green(_c) > 200 && color_get_blue(_c) < 40, "GameMaker's drawing afterwards is there");
        // the game's settings are as they were
        same(gpu_get_blendenable(), true, "blending is on");
        same(gpu_get_ztestenable(), false, "no depth test");
        same(gpu_get_cullmode(), cull_noculling, "no culling");
        effekseer_stop_all(); run(1);
        return true;
    });

    add("3D: where effects land", function(_n)
    {
        effekseer_set_3d();
        var _spots = [[0, 0, 0], [2, 0, 0], [-2, 0, 1.5], [1, 3, -1]];
        for (var _i = 0; _i < array_length(_spots); _i++)
        {
            effekseer_stop_all(); run(1);
            var _p = _spots[_i];
            effekseer_play(loaded[$ "Red square"], _p[0], _p[1], _p[2]);
            run(5);
            same(look3d(256, 256), EffekseerError.Ok, "draw 3D");
            var _b = bright(surface), _m = mark3d(256, 256, _p[0], _p[1], _p[2]);
            ok(_b.n > 20, $"it shows at {_p}");
            near(_b.x, _m.x, $"x on screen at {_p} (GameMaker draws that point at {_m.x}, {_m.y})", 3);
            near(_b.y, _m.y, $"y on screen at {_p}", 3);
            if (_i == 1 && !web && os_type != os_android) surface_save(surface, "gmeffekseer_autotest_3d.png");
        }
        // farther away is smaller
        effekseer_stop_all(); run(1);
        effekseer_play(loaded[$ "Red square"], 0, 0, 0); run(5); look3d(256, 256);
        var _near = bright(surface).n;
        effekseer_stop_all(); run(1);
        effekseer_play(loaded[$ "Red square"], 0, 10, 0); run(5); look3d(256, 256);
        var _far = bright(surface).n;
        near(_far / max(_near, 1), 0.25, $"twice as far: a quarter ({_near} and {_far} pixels)", 0.08);
        effekseer_stop_all(); run(1);
        effekseer_set_2d();
        return true;
    });

    add("3D: depth", function(_n)
    {
        // GameMaker's wall in front hides an effect that tests depth (the toon hit's models), or not when it doesn't
        effekseer_set_3d();
        effekseer_stop_all(); run(1);
        var _h = effekseer_play(loaded[$ "Red square"], 0, 2, 0);
        run(5);
        var _s = on(256, 256), _c = cam3d();
        surface_set_target(_s);
        draw_clear(c_black);
        var _ov = matrix_get(matrix_view), _op = matrix_get(matrix_projection);
        matrix_set(matrix_view, _c[0]); matrix_set(matrix_projection, _c[1]);
        gpu_set_ztestenable(true); gpu_set_zwriteenable(true);
        quad3d(0, -2, 0, 3, c_blue);
        effekseer_draw();
        gpu_set_ztestenable(false); gpu_set_zwriteenable(false);
        matrix_set(matrix_view, _ov); matrix_set(matrix_projection, _op);
        surface_reset_target();
        var _px = surface_getpixel(_s, 128, 128);
        log($"  an effect behind a wall: {color_get_red(_px)},{color_get_green(_px)},{color_get_blue(_px)} in the middle");
        ok(color_get_blue(_px) > 100, "the wall is drawn");
        effekseer_stop_all(); run(1);
        effekseer_set_2d();
        return true;
    });

    add("effects with a sphere", function(_n)
    {
        // an effect can carry a sphere: outside the view it isn't drawn, inside it must be
        if (_n == 1) { array_resize(told, 0); load("Lances", "effects/spells/bloodlance.efk", 0.5); return false; }
        if (array_length(told) == 0) return false;
        ok(told[0][1], "it loaded");
        for (var _i = 0; _i < 3; _i++)
        {
            effekseer_stop_all(); run(1);
            if (_i == 0) effekseer_set_2d(); else effekseer_set_3d();
            effekseer_play(loaded[$ "Lances"], _i == 0 ? 128 : (_i == 1 ? 0 : 400), _i == 0 ? 128 : 0, 0);
            run(12);
            if (_i == 0) look2d(256, 256); else look3d(256, 256);
            var _b = bright(surface, 30);
            log($"  {["2D", "3D", "3D, far to the side"][_i]}: {_b.n} bright pixels");
            ok(_i == 2 ? _b.n == 0 : _b.n > 200, $"drawn when it is in view, case {_i} ({_b.n} pixels)");
        }
        effekseer_stop_all(); run(1);
        effekseer_effect_destroy(loaded[$ "Lances"]);
        effekseer_set_2d();
        return true;
    });

    add("pictures after loading", function(_n)
    {
        // what GameMaker draws right after an effect is loaded has its own picture
        var _red = surface_create(32, 32), _e = -1;
        surface_set_target(_red); draw_clear(c_red); surface_reset_target();
        surface_set_target(on(256, 192));
        draw_clear(c_black);
        draw_surface(_red, 10, 10);
        _e = effekseer_effect_load("effects/square_r.efkefc", 0.2);
        draw_surface(_red, 60, 10);
        surface_reset_target();
        for (var _i = 0; _i < 2; _i++)
        {
            var _c = surface_getpixel(surface, 26 + _i * 50, 26);
            ok(color_get_red(_c) > 240 && color_get_green(_c) < 10 && color_get_blue(_c) < 10, $"picture {_i} is red ({color_get_red(_c)},{color_get_green(_c)},{color_get_blue(_c)})");
        }
        effekseer_effect_destroy(_e);
        surface_free(_red);
        return true;
    });

    add("distortion", function(_n)
    {
        // it bends what the game has drawn: stripes with it are not the stripes without it, and no other colours come in
        if (_n == 1) { array_resize(told, 0); effekseer_set_2d(); load("Bend", "effects/simple_distortion.efkefc", 1); return false; }
        if (array_length(told) == 0) return false;
        ok(told[0][1], "it loaded");
        var _was = undefined, _size = 256 * 256 * 4;
        effekseer_stop_all(); run(1);
        for (var _i = 0; _i < 2; _i++)
        {
            if (_i == 1) { effekseer_play(loaded[$ "Bend"], 128, 128, 0); run(20); }
            surface_set_target(on(256, 256));
            draw_clear(c_black);
            draw_set_colour(c_lime);
            for (var _x = 0; _x < 256; _x += 16) draw_rectangle(_x, 0, _x + 7, 255, false);
            draw_set_colour(c_white);
            effekseer_draw();
            surface_reset_target();
            var _b = buffer_create(_size, buffer_fixed, 1);
            buffer_get_surface(_b, surface, 0);
            if (_i == 0) { _was = _b; continue; }
            // green that is gone: the effect's own glow only makes pixels brighter
            var _moved = 0;
            for (var _k = 0; _k < _size; _k += 4) if (buffer_peek(_was, _k + 1, buffer_u8) > 200 && buffer_peek(_b, _k + 1, buffer_u8) < 100) _moved++;
            log($"  {_moved} pixels of the stripes moved");
            if (!web) ok(_moved > 300, $"the stripes are bent ({_moved} pixels)");
            if (!web && os_type != os_android) surface_save(surface, "gmeffekseer_autotest_distortion.png");
            buffer_delete(_b);
        }
        buffer_delete(_was);
        effekseer_stop_all(); run(1);
        effekseer_effect_destroy(loaded[$ "Bend"]);
        return true;
    });

    add("sounds", function(_n)
    {
        if (_n == 1)
        {
            heard = [];
            // the game plays effect sounds itself here (and nothing is heard: a test makes no noise)
            effekseer_set_sound_callback(function(_h, _file, _info) { array_push(heard, [_h, _file, _info]); return -1; });
            handle = effekseer_play(loaded[$ "Sound ring"], 100, 100, 0);
            return false;
        }
        run(1);
        if (array_length(heard) == 0 && _n < 60 && !web) return false;
        // HTML5: Effekseer's web runtime plays them itself
        if (web) same(array_length(heard), 0, "HTML5: no sound asked of the game");
        else same(array_length(heard), 1, "one sound asked for");
        if (array_length(heard) > 0)
        {
            var _s = heard[0];
            same(_s[0], handle, "its handle");
            ok(string_pos("laser.wav", string_lower(_s[1])) > 0, $"its file ({_s[1]})");
            near(_s[2].volume, 0.8, "its volume", 0.01);
            near(_s[2].pitch, 0, "its pitch", 0.01);
            same(_s[2].mode3d, false, "2D sound");
            // the file as a GameMaker sound (made, not played)
            var _snd = __effekseer_sound_get(_s[1]);
            ok(_snd != -1, "the .wav as a GameMaker sound");
            if (_snd != -1) ok(audio_sound_length(_snd) > 0.1, $"its length {audio_sound_length(_snd)}");
            same(__effekseer_sound_get(_s[1]), _snd, "made once");
            same(__effekseer_sound_get("effects/sound/none.wav"), -1, "a sound that isn't there");
            // a sound of the project in its place
            effekseer_sound_map("Laser.wav", 12345);
            same(__effekseer_sound_get(_s[1]), 12345, "a mapped sound");
            effekseer_sound_map("Laser.wav", -1);
            same(__effekseer_sound_get(_s[1]), _snd, "mapped back");
        }
        // a sound with nobody to play it, and the volume at 0: nothing starts
        effekseer_set_sound_callback(undefined);
        effekseer_set_sound_volume(0);
        effekseer_play(loaded[$ "Sound ring"], 100, 100, 0);
        run(5);
        effekseer_set_sound_volume(1);
        effekseer_stop_all(); run(1);
        return true;
    });

    add("many of them", function(_n)
    {
        effekseer_stop_all(); run(1);
        var _t = get_timer();
        repeat (200) effekseer_play(loaded.Fireworks, random(1280), random(720), 0);
        var _play = (get_timer() - _t) / 1000;
        _t = get_timer();
        run(30);
        var _upd = (get_timer() - _t) / 1000;
        _t = get_timer();
        look2d(1280, 720);
        var _drw = (get_timer() - _t) / 1000;
        log($"  200 fireworks: {effekseer_get_total_instance_count()} particles. Play {string_format(_play, 0, 1)} ms, a 30-frame step {string_format(_upd, 0, 1)} ms, draw {string_format(_drw, 0, 1)} ms");
        ok(effekseer_get_total_instance_count() > 1000, "many particles");
        // more than room: refused, not a crash
        effekseer_stop_all(); run(1);
        var _made = 0;
        repeat (3000) if (effekseer_play(loaded.Glow, 10, 10, 0) != 0) _made++;
        run(2);
        log($"  {_made} of 3000 glows taken, {effekseer_get_total_instance_count()} particles");
        ok(effekseer_get_total_instance_count() <= 8000, "no more than the room");
        effekseer_stop_all(); run(1);
        return true;
    });

    add("fire ring", function(_n)
    {
        // the sample that HTML5 doesn't draw (textured ring); counted by its bright pixels
        effekseer_stop_all(); run(1);
        effekseer_play(loaded[$ "Fire ring"], 320, 180, 0);
        run(20);
        look2d(640, 360);
        var _b = bright(surface, 30);
        log($"  fire ring: {_b.n} bright pixels");
        if (web) log("  HTML5: the fire ring is known not to be drawn here");
        else ok(_b.n > 200, $"the fire ring is drawn ({_b.n} pixels)");
        effekseer_stop_all(); run(1);
        return true;
    });

    add("busy scene, per frame", function(_n)
    {
        // 200 fireworks over 20 frames, as a game would: an update and a draw a frame
        effekseer_stop_all(); run(1);
        repeat (200) effekseer_play(loaded.Fireworks, random(1280), random(720), 0);
        run(30);
        var _s = on(1280, 720), _up = 0, _dr = 0, _t0 = get_timer();
        for (var _i = 0; _i < 20; _i++)
        {
            var _t = get_timer();
            effekseer_update(1);
            _up += get_timer() - _t;
            _t = get_timer();
            surface_set_target(_s); draw_clear(c_black); effekseer_draw(); surface_reset_target();
            _dr += get_timer() - _t;
        }
        surface_getpixel(_s, 640, 360);   // waits for the graphics card
        var _all = (get_timer() - _t0) / 20000;
        log($"  busy scene: {effekseer_get_total_instance_count()} particles. A frame: update {string_format(_up / 20000, 0, 2)} ms, draw {string_format(_dr / 20000, 0, 2)} ms, {string_format(_all, 0, 2)} ms with the graphics card's work");
        ok(effekseer_get_total_instance_count() > 1000, "busy: many particles");
        effekseer_stop_all(); run(1);
        return true;
    });

    add("lost surfaces and odd sizes", function(_n)
    {
        effekseer_play(loaded[$ "Red square"], 1, 1, 0);
        run(2);
        var _sizes = [[1, 1], [3, 700], [2048, 16], [333, 77]];
        for (var _i = 0; _i < array_length(_sizes); _i++)
        {
            var _s = surface_create(_sizes[_i][0], _sizes[_i][1]);
            surface_set_target(_s); draw_clear(c_black);
            same(effekseer_draw(), EffekseerError.Ok, $"draw into {_sizes[_i]}");
            surface_reset_target();
            surface_free(_s);
        }
        // NaN and infinities are refused; big numbers are fine
        var _h = effekseer_play(loaded[$ "Red square"], 1000000000, -1000000000, 0);
        same(effekseer_set_position(_h, NaN, 0, 0), EffekseerError.InvalidArgument, "NaN");
        same(effekseer_set_position(_h, infinity, 0, 0), EffekseerError.InvalidArgument, "infinity");
        same(effekseer_play(loaded[$ "Red square"], NaN, 0, 0), 0, "play at NaN");
        same(effekseer_update(-1), EffekseerError.InvalidArgument, "update by -1");
        same(effekseer_update(NaN), EffekseerError.InvalidArgument, "update by NaN");
        same(effekseer_set_mode(5, 32), EffekseerError.InvalidArgument, "mode 5");
        same(effekseer_set_mode(EffekseerMode.Mode2D, 0), EffekseerError.InvalidArgument, "0 pixels a unit");
        run(1);
        same(look2d(64, 64), EffekseerError.Ok, "draw far away");
        effekseer_stop_all(); run(1);
        // an effect destroyed while it plays: the handle goes on, or goes, without a crash
        var _e = effekseer_effect_load("effects/simple_turbulence_fireworks.efkefc");
        _h = effekseer_play(_e, 50, 50, 0);
        run(3);
        same(effekseer_effect_destroy(_e), EffekseerError.Ok, "destroy while playing");
        run(3);
        same(look2d(64, 64), EffekseerError.Ok, "draw after");
        same(effekseer_play(_e, 1, 1, 1), 0, "a destroyed effect doesn't play");
        effekseer_stop_all(); run(1);
        return true;
    });

    add("start again", function(_n)
    {
        if (_n == 1) { rounds = 0; told = [[0, true]]; }
        if (array_length(told) < 1) return false;
        effekseer_set_2d();
        var _h = effekseer_play(loaded[$ "Red square"], 32, 32, 0);
        run(5);
        same(look2d(64, 64), EffekseerError.Ok, "draw");
        ok(bright(surface).n > 20, $"the square, round {rounds}");
        if (rounds == 3) { effekseer_stop_all(); return true; }
        rounds++;
        same(effekseer_end(), EffekseerError.Ok, "end");
        same(effekseer_exists(_h), false, "the handle is gone");
        same(effekseer_effect_get_state(loaded[$ "Red square"]), EffekseerEffectState.None, "the effect too");
        same(effekseer_play(loaded[$ "Red square"], 0, 0, 0), 0, "it can't be played");
        same(effekseer_draw(), EffekseerError.NotReady, "nothing to draw");
        same(effekseer_init(), EffekseerError.Ok, "start");
        told = [];
        load("Red square", "effects/square_r.efkefc", 0.1);
        return false;
    });

    add("the demo", function(_n)
    {
        // a page every 120 frames; every button is pressed once
        var _pages = ["menu", "seal", "2d", "3d", "sound", "many", "duel", "castle", "fountains", "wood"], _k = (_n - 1) div 120, _in = (_n - 1) mod 120, _d = obj_efk_demo;
        if (_n == 1) { if (surface_exists(surface)) surface_free(surface); effekseer_end(); _d.start(); _d.want = ""; demo = true; }
        if (_d.waiting > 0) { frames = 1; return false; }
        if (_k < array_length(_pages))
        {
            if (_in == 1) _d.want = _pages[_k];
            var _p = _d.page;
            if (_in > 4 && _p != undefined)
            {
                if (_in == 6) ok(_p.title != "", "page " + _pages[_k]);
                // the buttons other than "back" and the pages' own: once each
                if (_in == 10 && _pages[_k] != "menu") for (var _i = 1; _i < array_length(_p.buttons); _i++) { _p.buttons[_i].action(); }
                if (_k == 2 && _in > 12 && _in < 80 && _in mod 6 == 0) { _p.chosen = _p.buttons[1 + (_in div 6) mod 7].name; _p.play(120 + (_in * 37) mod 800, 150 + (_in * 53) mod 400); }
                if (_k == 2 && _in == 82) { _p.chosen = "Toon hit"; _p.play(500, 360); _p.chosen = "Laser"; _p.play(500, 200); }
                if (_k == 3 && _in == 60) { _p.hit(); _p.hit(); }
                if (_k == 4 && _in == 20) { _p.sound_on = false; _p.play(640, 360); }
                if (_k == 9 && (_in == 40 || _in == 70 || _in == 95)) { _p.act("water", 800, 560); _p.act("bolt", 900, 380); }
                if (_in == 100) { ok(effekseer_get_total_instance_count() > 0 || _pages[_k] == "sound", "particles on page " + _pages[_k]); _d.shot = _pages[_k]; shot_time = get_timer(); }
            }
            // browsers and phones: somebody outside takes the picture when the line "shot" comes
            if (_in == 103 && (web || os_type == os_android) && get_timer() - shot_time < 4000000) frames--;
            return false;
        }
        // "back to menu", pressed
        _d.page.buttons[0].action();
        same(_d.want, "menu", "back to menu");
        _d.want = "";
        _d.open("");
        demo = false;
        same(effekseer_end(), EffekseerError.Ok, "end");
        return true;
    });
}
