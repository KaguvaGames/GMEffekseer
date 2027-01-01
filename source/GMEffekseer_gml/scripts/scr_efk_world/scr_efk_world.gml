// Places by the water at night, for the effects: a duel, a castle with fireworks, and coloured fountains. The places, their light, the mirror
// and the glow are this demo's own shaders (shd_efk_world, shd_efk_glow), not part of the extension. Every spell, firework and fountain is an effect.

/// A film of one page: GMEFFEKSEER_SHOW=<name> with GMEFFEKSEER_SECONDS=<how long> (60 pictures a second) or GMEFFEKSEER_STILLS=<second,second...>.
/// The pictures go into the folder "effekseer_show" of the save folder
function efk_film()
{
    static _f = undefined;
    if (_f != undefined) return _f;
    _f = { name: "", seconds: 10, stills: [], frame: 0 };
    if (os_browser != browser_not_a_browser || os_type == os_android || os_type == os_ios) return _f;
    _f.name = environment_get_variable("GMEFFEKSEER_SHOW");
    if (environment_get_variable("GMEFFEKSEER_SECONDS") != "") _f.seconds = real(environment_get_variable("GMEFFEKSEER_SECONDS"));
    var _s = environment_get_variable("GMEFFEKSEER_STILLS");
    if (_s != "") _f.stills = string_split(_s, ",", true);
    return _f;
}
/// The page of a film: seal, lances, swords, strike, light are films of the first page
function efk_film_page()
{
    var _n = efk_film().name;
    return _n == "duel" || _n == "castle" || _n == "fountains" || _n == "wood" ? _n : "seal";
}
function efk_film_save(_surface)
{
    var _f = efk_film(), _last = _f.seconds * 60, _save = true;
    _f.frame++;
    if (array_length(_f.stills) > 0)
    {
        _save = false;
        for (var _i = 0; _i < array_length(_f.stills); _i++)
        {
            var _at = round(real(_f.stills[_i]) * 60);
            _last = _i == 0 ? _at : max(_last, _at);
            if (_at == _f.frame) _save = true;
        }
    }
    if (_save)
    {
        // no part of the saved picture is see-through
        surface_set_target(_surface);
        gpu_set_colorwriteenable(false, false, false, true);
        gpu_set_blendenable(false);
        draw_set_alpha(1);
        draw_rectangle_colour(-1, -1, surface_get_width(_surface) + 1, surface_get_height(_surface) + 1, c_white, c_white, c_white, c_white, false);
        gpu_set_blendenable(true);
        gpu_set_colorwriteenable(true, true, true, true);
        surface_reset_target();
    }
    if (_save) surface_save(_surface, $"effekseer_show/{_f.name}_{string_replace_all(string_format(_f.frame, 4, 0), " ", "0")}.png");
    if (_f.frame >= _last) game_end();
}

/// How strong a light is: _keys is [second, strength, second, strength...]
function efk_strength(_keys, _t)
{
    for (var _i = 2; _i < array_length(_keys); _i += 2) if (_t < _keys[_i]) return lerp(_keys[_i - 1], _keys[_i + 1], clamp((_t - _keys[_i - 2]) / (_keys[_i] - _keys[_i - 2]), 0, 1));
    return 0;
}

/// The model in datafiles/mage.bin, made by tools/make_mage.py: a place, a normal, what it is and how open it is for each corner
function efk_mage(_file, _format)
{
    var _b = buffer_decompress(_file);
    if (_b < 0 || buffer_peek(_b, 0, buffer_u32) != 0x3147414D) return -1;
    var _n = buffer_peek(_b, 4, buffer_u32), _f = buffer_peek(_b, 8, buffer_u32), _lo = [], _size = [];
    for (var _i = 0; _i < 3; _i++)
    {
        _lo[_i] = buffer_peek(_b, 12 + _i * 4, buffer_f32);
        _size[_i] = (buffer_peek(_b, 24 + _i * 4, buffer_f32) - _lo[_i]) / 65535;
    }
    var _at = 36, _normals = _at + _n * 6, _looks = _normals + _n * 3, _index = _looks + _n, _out = buffer_create(_f * 84, buffer_fixed, 1);
    for (var _i = 0; _i < _f * 3; _i++)
    {
        var _c = buffer_peek(_b, _index + _i * 2, buffer_u16), _first = buffer_peek(_b, _index + (_i div 3) * 6, buffer_u16);
        for (var _k = 0; _k < 3; _k++) buffer_write(_out, buffer_f32, _lo[_k] + buffer_peek(_b, _at + _c * 6 + _k * 2, buffer_u16) * _size[_k]);
        for (var _k = 0; _k < 3; _k++) buffer_write(_out, buffer_f32, buffer_peek(_b, _normals + _c * 3 + _k, buffer_s8) / 127);
        buffer_write(_out, buffer_u32, $ff000000 | ((buffer_peek(_b, _looks + _first, buffer_u8) & 7) * 31) | (((buffer_peek(_b, _looks + _c, buffer_u8) >> 3) * 8) << 8));
    }
    var _v = vertex_create_buffer_from_buffer(_out, _format);
    buffer_delete(_out);
    buffer_delete(_b);
    return _v;
}

function EfkWorld(_title) : EfkPage(_title) constructor
{
    film = efk_film().name != "";
    up = 1;
    mirrored = 0;
    phone = os_type == os_android || os_type == os_ios || os_browser != browser_not_a_browser;
    time = 0;
    pace = 1;               // how fast the effects and this page go
    surfaces = array_create(5, -1);
    effects = {};
    waiting = 0;
    lights = [];            // { x, y, z, colour, keys: [second, strength...], time, size }
    casts = [];             // { handle, time, life, colour }
    stones = array_create(48, 0);
    moon = [0.06, 0.968, 0.245];
    low = [0.16, 0.20, 0.36];
    high = [0.010, 0.016, 0.050];
    eye = [0, -12, 2];
    to = [0, 0, 3];
    fov = 50;
    glow_from = 0.62;
    glow_much = 1;
    shake = 0;
    mage = -1;
    upright = [1, 0, 0, 0,  0, 0, 1, 0,  0, -1, 0, 0,  0, 0, 0, 1]; // x, y, z of an effect are x, z, -y here
    effekseer_set_3d();
    vertex_format_begin();
    vertex_format_add_position_3d();
    vertex_format_add_normal();
    vertex_format_add_colour();
    format = vertex_format_end();
    handles = {};
    var _l = ["u_kind", "u_eye", "u_light", "u_colour", "u_stone", "u_moon", "u_low", "u_high", "u_cloth", "u_wind"];
    for (var _i = 0; _i < array_length(_l); _i++) { var _name = _l[_i]; variable_struct_set(handles, _name, shader_get_uniform(shd_efk_world, _name)); }
    old_seed = random_get_seed();

    /// An effect of this page, and how large it is played
    static need = function(_name, _file, _size = 1)
    {
        waiting++;
        effects[$ _name] = effekseer_effect_load("effects/" + _file, _size, method(self, function(_effect, _ok) { waiting--; if (!_ok) show_debug_message("EFK: " + effekseer_last_error()); }));
    };
    // ----- models
    static triangle = function(_b, _a, _c, _d, _colour = c_black)
    {
        var _ux = _c[0] - _a[0], _uy = _c[1] - _a[1], _uz = _c[2] - _a[2], _vx = _d[0] - _a[0], _vy = _d[1] - _a[1], _vz = _d[2] - _a[2];
        var _nx = _uy * _vz - _uz * _vy, _ny = _uz * _vx - _ux * _vz, _nz = _ux * _vy - _uy * _vx, _l = max(0.0001, sqrt(_nx * _nx + _ny * _ny + _nz * _nz)), _p = [_a, _c, _d];
        for (var _i = 0; _i < 3; _i++) { vertex_position_3d(_b, _p[_i][0], _p[_i][1], _p[_i][2]); vertex_normal(_b, _nx / _l, _ny / _l, _nz / _l); vertex_colour(_b, _colour, 1); }
    };
    /// A stone: rings of 12 corners, each ring [height, how wide]. _power: 2 is round, 6 nearly square. _wild: how uneven
    static stone = function(_b, _x, _y, _rings, _wide, _deep, _angle, _power, _wild, _seed, _colour = c_black)
    {
        var _rows = [], _levels = array_length(_rings) - 1;
        random_set_seed(_seed);
        for (var _k = 0; _k <= _levels; _k++)
        {
            var _row = [];
            for (var _i = 0; _i < 12; _i++)
            {
                var _a = _i * 30 + 15, _c = dcos(_a), _s = dsin(_a), _m = _rings[_k][1] / power(power(abs(_c), _power) + power(abs(_s), _power), 1 / _power) * (1 + random_range(-_wild, _wild));
                var _px = _c * _m * _wide, _py = _s * _m * _deep;
                array_push(_row, [_x + _px * dcos(_angle) - _py * dsin(_angle), _y + _px * dsin(_angle) + _py * dcos(_angle), _rings[_k][0] + (_k == 0 ? 0 : random_range(-1, 1) * _wild)]);
            }
            array_push(_rows, _row);
        }
        for (var _k = 0; _k < _levels; _k++) for (var _i = 0; _i < 12; _i++)
        {
            var _n = (_i + 1) mod 12;
            triangle(_b, _rows[_k][_i], _rows[_k][_n], _rows[_k + 1][_n], _colour);
            triangle(_b, _rows[_k][_i], _rows[_k + 1][_n], _rows[_k + 1][_i], _colour);
        }
        var _r = _rows[_levels], _mid = [0, 0, 0];
        for (var _i = 0; _i < 12; _i++) for (var _c = 0; _c < 3; _c++) _mid[_c] += _r[_i][_c] / 12;
        for (var _i = 0; _i < 12; _i++) triangle(_b, _mid, _r[_i], _r[(_i + 1) mod 12], _colour);
    };
    static column = function(_b, _x, _y, _high, _seed, _whole = true)
    {
        stone(_b, _x, _y, [[-0.5, 1.5], [0.5, 1.5], [0.55, 1.2], [0.9, 1.15], [1.0, 0.95]], 0.72, 0.72, 0, 7, 0.02, _seed, c_red);
        var _rings = [];
        for (var _z = 1.0; _z < _high - 0.01; _z += 1.1) { array_push(_rings, [_z, 0.94 - _z * 0.012]); array_push(_rings, [_z + 0.05, 0.90 - _z * 0.012]); array_push(_rings, [_z + 1.0, 0.90 - _z * 0.012]); }
        stone(_b, _x, _y, _rings, 0.72, 0.72, 0, 2, _whole ? 0.012 : 0.03, _seed + 1);
        if (_whole) stone(_b, _x, _y, [[_high - 0.1, 0.9], [_high + 0.25, 1.35], [_high + 0.6, 1.4]], 0.72, 0.72, 0, 7, 0.02, _seed + 2);
    };
    /// Level ground for the water, and the sky's ball
    static round_things = function()
    {
        water = vertex_create_buffer();
        vertex_begin(water, format);
        for (var _i = 0; _i < 48; _i++) triangle(water, [0, 0, 0], [dcos(_i * 7.5) * 600, dsin(_i * 7.5) * 600, 0], [dcos(_i * 7.5 + 7.5) * 600, dsin(_i * 7.5 + 7.5) * 600, 0]);
        vertex_end(water);
        vertex_freeze(water);
        dome = vertex_create_buffer();
        vertex_begin(dome, format);
        for (var _i = 0; _i < 24; _i++) for (var _k = -2; _k < 6; _k++)
        {
            var _p = [];
            for (var _c = 0; _c < 4; _c++) { var _u = (_i + (_c & 1)) * 15, _v = (_k + (_c >> 1)) * 15; array_push(_p, [dcos(_u) * dcos(_v) * 800, dsin(_u) * dcos(_v) * 800, dsin(_v) * 800]); }
            triangle(dome, _p[0], _p[1], _p[2]);
            triangle(dome, _p[1], _p[3], _p[2]);
        }
        vertex_end(dome);
        vertex_freeze(dome);
    };
    round_things();

    // ----- effects
    /// Plays an effect at a place of this world (z up). _o: { turn: degrees around the upright, scale, colour, life: seconds until it fades out, pace, light: [r, g, b], keys: [second, strength...] }
    static cast = function(_name, _x, _y, _z, _o = {})
    {
        if (waiting > 0) return -1;
        var _h = effekseer_play(effects[$ _name], _x, _z, -_y), _s = _o[$ "scale"] ?? 1, _c = _o[$ "colour"] ?? c_white;
        if (_h <= 0) return -1;
        effekseer_set_rotation(_h, _o[$ "lean"] ?? 0, _o[$ "turn"] ?? 0, _o[$ "roll"] ?? 0);
        effekseer_set_scale(_h, _s, _s, _s);
        if (_c != c_white) effekseer_set_color(_h, _c, 255);
        if (_o[$ "pace"] != undefined) effekseer_set_speed(_h, _o.pace);
        array_push(casts, { handle: _h, time: 0, life: _o[$ "life"] ?? 20, colour: _c });
        if (_o[$ "light"] != undefined) shine(_x, _y, _z + (_o[$ "above"] ?? 0), _o.light, _o.keys);
        return _h;
    };
    static shine = function(_x, _y, _z, _colour, _keys) { array_push(lights, { x: _x, y: _y, z: _z, colour: _colour, keys: _keys, time: 0, now: 0 }); };
    static world_step = function(_dt)
    {
        time += _dt;
        shake = max(0, shake - _dt * 1.5);
        for (var _i = array_length(casts) - 1; _i >= 0; _i--)
        {
            var _c = casts[_i], _left = clamp((_c.life - _c.time) * 3, 0, 1);
            _c.time += _dt;
            if (_left < 1) effekseer_set_color(_c.handle, _c.colour, _left * 255);
            if (_left <= 0) effekseer_stop(_c.handle);
            if (_left <= 0 || !effekseer_exists(_c.handle)) array_delete(casts, _i, 1);
        }
        for (var _i = array_length(lights) - 1; _i >= 0; _i--)
        {
            var _l = lights[_i];
            _l.time += _dt;
            _l.now = efk_strength(_l.keys, _l.time) * (0.93 + 0.07 * dsin(_l.time * 2900 + _i * 90));
            if (_l.time > _l.keys[array_length(_l.keys) - 2]) array_delete(lights, _i, 1);
        }
    };
    static clock = function(_seconds) { return (film ? 1 / 60 : _seconds) * pace; };

    // ----- drawing
    static canvas = function(_i, _w, _h)
    {
        if (surface_exists(surfaces[_i]) && (surface_get_width(surfaces[_i]) != _w || surface_get_height(surfaces[_i]) != _h)) surface_free(surfaces[_i]);
        if (!surface_exists(surfaces[_i])) surfaces[_i] = surface_create(_w, _h);
        return surfaces[_i];
    };
    /// What is drawn now: 1 stone, 3 a mage, 4 a castle
    static look = function(_kind, _cloth = 0, _still = 1) { shader_set_uniform_f(handles.u_kind, _kind, time, up, mirrored); shader_set_uniform_f(handles.u_wind, time, _cloth, _still, 0); };
    static draw_mage = function(_x, _y, _z, _turn, _size, _cloth)
    {
        if (mage == -1)
        {
            if (obj_efk_demo.mage_file == -1) return;
            mage = efk_mage(obj_efk_demo.mage_file, format);
        }
        if (mage == -1) return;
        look(3, 0.16, 1.9);
        shader_set_uniform_f(handles.u_cloth, _cloth[0], _cloth[1], _cloth[2]);
        matrix_set(matrix_world, matrix_build(_x, _y, _z, 0, 0, _turn, _size, _size, _size));
        vertex_submit(mage, pr_trianglelist, -1);
        matrix_set(matrix_world, matrix_build_identity());
    };
    static things = function() {};  // each page's own
    static world = function(_eye, _lights)
    {
        gpu_set_ztestenable(true); gpu_set_zwriteenable(true); gpu_set_blendenable(false);
        shader_set(shd_efk_world);
        shader_set_uniform_f(handles.u_eye, _eye[0], _eye[1], _eye[2]);
        shader_set_uniform_f_array(handles.u_light, _lights[0]);
        shader_set_uniform_f_array(handles.u_colour, _lights[1]);
        shader_set_uniform_f_array(handles.u_stone, stones);
        shader_set_uniform_f_array(handles.u_moon, moon);
        shader_set_uniform_f_array(handles.u_low, low);
        shader_set_uniform_f_array(handles.u_high, high);
        // never the surface that is drawn on now: browsers would draw nothing
        texture_set_stage(shader_get_sampler_index(shd_efk_world, "u_mirror"), surface_get_texture(surfaces[mirrored]));
        gpu_set_zwriteenable(false);
        look(2);
        matrix_set(matrix_world, matrix_build(_eye[0], _eye[1], 0, 0, 0, 0, 1, 1, 1));
        vertex_submit(dome, pr_trianglelist, -1);
        matrix_set(matrix_world, matrix_build_identity());
        // the water leaves no depth: smoke that reaches it would end in a straight line
        if (!mirrored) { look(0); vertex_submit(water, pr_trianglelist, -1); }
        gpu_set_zwriteenable(true);
        things();
        shader_reset();
        gpu_set_blendenable(true);
        // effects have y up. Turning the whole view for them is better than turning each effect: pictures that face the camera stay upright
        matrix_set(matrix_view, matrix_multiply(upright, matrix_get(matrix_view)));
        effekseer_draw();
        gpu_set_ztestenable(false); gpu_set_zwriteenable(false);
    };
    static draw = function()
    {
        var _w = film ? 3840 : EFK_W, _h = film ? 2160 : EFK_H, _ow = film ? 1920 : EFK_W, _oh = film ? 1080 : EFK_H, _t = get_timer(), _old = [matrix_get(matrix_view), matrix_get(matrix_projection), matrix_get(matrix_world)];
        // the strongest lights
        var _place = array_create(16, 0), _colour = array_create(12, 0), _list = [];
        for (var _i = 0; _i < array_length(lights); _i++) if (lights[_i].now > 0.003) array_push(_list, lights[_i]);
        array_sort(_list, function(_a, _b) { return sign(_b.now - _a.now); });
        for (var _i = 0; _i < min(phone ? 2 : 4, array_length(_list)); _i++)
        {
            var _l = _list[_i];
            _place[_i * 4] = _l.x; _place[_i * 4 + 1] = _l.y; _place[_i * 4 + 2] = _l.z; _place[_i * 4 + 3] = _l.now;
            for (var _k = 0; _k < 3; _k++) _colour[_i * 3 + _k] = _l.colour[_k];
        }
        // Direct3D and OpenGL draw surfaces the other way round
        up = os_type == os_windows && os_browser == browser_not_a_browser ? 1 : -1;
        var _s = shake * shake * 0.10, _eye = [eye[0] + _s * dsin(time * 3700), eye[1], eye[2] + _s * dsin(time * 4300)];
        var _lens = matrix_build_projection_perspective_fov(up * fov, up * _w / _h, 0.3, 1800);
        gpu_set_cullmode(cull_noculling);
        // the world upside down, for the water
        mirrored = 1;
        canvas(1, _w, _h);
        surface_set_target(canvas(0, _w div 2, _h div 2));
        draw_clear_alpha(c_black, 1);
        matrix_set(matrix_projection, _lens);
        matrix_set(matrix_view, matrix_multiply(matrix_build(0, 0, 0, 0, 0, 0, 1, 1, -1), matrix_build_lookat(_eye[0], _eye[1], _eye[2], to[0], to[1], to[2], 0, 0, 1)));
        world([_eye[0], _eye[1], -_eye[2]], [_place, _colour]);
        surface_reset_target();
        mirrored = 0;
        surface_set_target(canvas(1, _w, _h));
        draw_clear_alpha(c_black, 1);
        matrix_set(matrix_projection, _lens);
        matrix_set(matrix_view, matrix_build_lookat(_eye[0], _eye[1], _eye[2], to[0], to[1], to[2], 0, 0, 1));
        world(_eye, [_place, _colour]);
        surface_reset_target();
        matrix_set(matrix_world, _old[2]);
        // the glow
        var _gw = _ow div 4, _gh = _oh div 4, _way = shader_get_uniform(shd_efk_glow, "u_way");
        gpu_set_blendenable(false);
        gpu_set_tex_filter(true);
        canvas(2, _gw, _gh); canvas(3, _gw, _gh); canvas(4, _ow, _oh);
        surface_set_target(surfaces[4]);
        draw_surface_stretched(surfaces[1], 0, 0, _ow, _oh);
        surface_reset_target();
        for (var _i = 0; _i < 3; _i++)
        {
            surface_set_target(surfaces[_i == 1 ? 3 : 2]);
            if (_i > 0) { shader_set(shd_efk_glow); shader_set_uniform_f(_way, _i == 1 ? 1.6 / _gw : 0, _i == 1 ? 0 : 1.6 / _gh, _i == 1 ? glow_from : 0); }
            draw_surface_stretched(_i == 0 ? surfaces[4] : (_i == 1 ? surfaces[2] : surfaces[3]), 0, 0, _gw, _gh);
            if (_i > 0) shader_reset();
            surface_reset_target();
        }
        surface_set_target(surfaces[4]);
        gpu_set_blendenable(true);
        gpu_set_blendmode_ext_sepalpha(bm_one, bm_inv_src_color, bm_zero, bm_one);
        draw_surface_stretched_ext(surfaces[2], 0, 0, _ow, _oh, merge_colour(c_black, c_white, glow_much), 1);
        gpu_set_blendmode(bm_normal);
        surface_reset_target();
        matrix_set(matrix_view, _old[0]);
        matrix_set(matrix_projection, _old[1]);
        gpu_set_blendenable(false);
        draw_surface_stretched(surfaces[4], 0, 0, EFK_W, EFK_H);
        gpu_set_blendenable(true);
        gpu_set_tex_filter(false);
        draw_ms = (get_timer() - _t) / 1000;
        if (film && waiting <= 0) efk_film_save(surfaces[4]);
    };
    static gui = function()
    {
        if (film) return;
        base_gui();
        efk_text(20, 700, $"{effekseer_get_total_instance_count()} particles, {fps} frames per second", #9fb0c0, 1.1);
    };
    static world_clean = function()
    {
        base_clean();
        var _n = struct_get_names(effects);
        for (var _i = 0; _i < array_length(_n); _i++) effekseer_effect_destroy(effects[$ _n[_i]]);
        effekseer_set_2d();
        vertex_delete_buffer(water); vertex_delete_buffer(dome);
        if (mage != -1) vertex_delete_buffer(mage);
        vertex_format_delete(format);
        // browsers complain in every later frame when a freed surface is still set as a texture
        texture_set_stage(shader_get_sampler_index(shd_efk_world, "u_mirror"), surface_get_texture(application_surface));
        for (var _i = 0; _i < 5; _i++) if (surface_exists(surfaces[_i])) surface_free(surfaces[_i]);
    };
}

// ---------------------------------------------------------------------------------------------------------------------
/// Two mages on an old bridge. Left and right each have a beam; the left one a shield and lightning, the right one lances
function EfkDuel() : EfkWorld("A duel") constructor
{
    #macro EFK_HAND 4.05
    need("green", "laser01.efkefc", 0.42);
    need("blue", "laser02.efkefc", 0.34);
    need("sparks", "simple_sprite_billboard.efkefc", 0.30);
    need("hit", "toonhit.efkefc", 0.40);
    need("shield", "spells/benediction.efk", 0.36);
    need("lances", "spells/bloodlance.efk", 0.34);
    need("lightning", "strike/lightningstrike.efk", 0.34);
    need("mist", "spells/cosmicmist.efk", 0.3);
    done = 0;
    meet = 0;
    // second, what, from the left
    plan = [[0, "beams"], [0.55, "beams"], [1.1, "beams"], [1.65, "beams"], [2.2, "beams"], [2.9, "lances"], [3.1, "shield"], [6.3, "lightning"], [9.0, "mist"]];
    length = 11;
    var _names = ["Beams", "Lances", "Lightning"];
    for (var _i = 0; _i < 3; _i++) array_push(buttons, new EfkButton(1040, 90 + _i * 70, 224, 58, _names[_i], undefined));
    for (var _i = 1; _i < 4; _i++) buttons[_i].action = method(buttons[_i], function() { obj_efk_demo.page.act(string_lower(label)); });

    rocks = vertex_create_buffer();
    vertex_begin(rocks, format);
    for (var _i = -12; _i <= 12; _i++) stone(rocks, _i * 2.9, 0, [[-1, 1.03], [0.5, 1.0], [0.55, 1.05], [1.12, 1.04], [1.2, 1.0]], 1.47, 1.9, 0, 9, 0.02, 30 + _i);
    var _cols = [[-13.5, 6, 8.7, true], [-7.6, 6, 8.7, true], [7.6, 6, 8.7, true], [13.5, 6, 6.5, false], [-20, 6, 4.3, false], [20, 6, 8.7, true], [-10.5, -5.2, 2.1, false], [11.5, -5.6, 2.1, false]];
    for (var _i = 0; _i < array_length(_cols); _i++)
    {
        column(rocks, _cols[_i][0], _cols[_i][1], _cols[_i][2], 60 + _i * 5, _cols[_i][3]);
        stones[_i * 4] = _cols[_i][0]; stones[_i * 4 + 1] = _cols[_i][1]; stones[_i * 4 + 2] = 0.66; stones[_i * 4 + 3] = _cols[_i][2];
    }
    stone(rocks, -10.55, 6, [[9.25, 1], [9.9, 1.0], [9.95, 1.06], [10.3, 1.06]], 4.1, 0.75, 0, 9, 0.02, 90, c_red);
    for (var _i = 0; _i < 30; _i++)
    {
        random_set_seed(300 + _i);
        var _x = random_range(-26, 26), _y = choose(random_range(3, 14), random_range(-6, -3)), _s = random_range(0.25, 0.9), _a = random(360);
        if (abs(_x) < 8 && _y < 0) continue;
        stone(rocks, _x, _y, [[-0.6, 1], [_s * 0.5, 0.9], [_s * 0.9, 0.5]], _s, _s * 0.8, _a, 3, 0.13, 400 + _i);
    }
    vertex_end(rocks);
    vertex_freeze(rocks);
    random_set_seed(old_seed);
    for (var _s = 0; _s < 2; _s++) { stones[32 + _s * 4] = _s == 0 ? -5.2 : 5.2; stones[33 + _s * 4] = 0; stones[34 + _s * 4] = 0.46; stones[35 + _s * 4] = 3.9; }

    static act = function(_what)
    {
        switch (_what)
        {
            case "beams":
                cast("green", -EFK_HAND, 0, 3.1, { turn: -90, scale: 0.75, light: [0.25, 1, 0.45], keys: [0, 0.3, 0.3, 1.4, 0.8, 0.2, 1.1, 0], life: 1.1 });
                cast("blue", EFK_HAND, 0, 3.1, { turn: 90, scale: 0.5, colour: #9098b8, light: [0.35, 0.40, 1], keys: [0, 0.2, 0.3, 0.9, 0.9, 0.2, 1.2, 0], life: 1.2 });
                cast("hit", meet, 0, 3.1, { scale: 1.4 });
                cast("sparks", meet, 0, 3.1, { light: [0.85, 0.95, 1], keys: [0, 0.2, 0.15, 2.4, 0.5, 0.9, 0.9, 0] });
                shake = max(shake, 0.6);
                break;
            case "shield": cast("shield", -5.2, 0, 2.8, { light: [1, 0.72, 0.28], keys: [0, 0, 0.12, 2.2, 0.5, 1.5, 1.0, 1.8, 1.6, 0.9, 2.4, 0], life: 3 }); break;
            case "lances": cast("lances", -4.6, 0, 1.25, { light: [1, 0.10, 0.07], keys: [0, 0, 0.15, 1.7, 0.6, 0.8, 2.1, 1.0, 2.35, 2.4, 3.2, 0.8, 3.6, 0], above: 1.5, life: 3.6 }); break;
            case "lightning":
                cast("lightning", 5.2, 0, 1.3, { light: [0.74, 0.46, 1], keys: [0, 0, 0.2, 0.7, 0.42, 3.4, 0.7, 1.6, 1.2, 0.8, 2.4, 0], above: 3.5, colour: #b4b4c0, life: 3.4 });
                shake = 1;
                break;
            case "mist": cast("mist", 0, 0, 3.2, { light: [0.28, 1, 0.78], keys: [0, 0, 0.12, 2.0, 0.6, 1.6, 1.4, 1.5, 2.0, 0.8, 3.0, 0], life: 4 }); break;
        }
    };
    static step = function(_seconds)
    {
        base_step();
        if (waiting > 0) return;
        world_step(clock(_seconds));
        meet = 0.9 * dsin(time * 130);
        while (time - floor(done / array_length(plan)) * length >= plan[done mod array_length(plan)][0]) { act(plan[done mod array_length(plan)][1]); done++; }
        var _a = time * 360 / 44;
        eye = [-4.6 * dcos(_a * 1.0), -12.6 + 1.2 * dsin(_a), 1.7 + 0.5 * dsin(_a * 2)];
        to = [-0.6 * dcos(_a), 0, 3.35];
    };
    static things = function()
    {
        look(1);
        vertex_submit(rocks, pr_trianglelist, -1);
        draw_mage(-5.2, 0, 1.2, 0, 0.86, [0.035, 0.10, 0.20]);
        draw_mage(5.2, 0, 1.2, 180, 0.86, [0.22, 0.025, 0.04]);
    };
    static clean = function() { world_clean(); vertex_delete_buffer(rocks); };
}

// ---------------------------------------------------------------------------------------------------------------------
/// Hundreds of effects over a castle. One effect makes all the large bursts: their colours and sizes come from code
function EfkCastle() : EfkWorld("Fireworks: one effect, every colour") constructor
{
    need("burst", "simple_sprite_billboard.efkefc", 1);
    need("star", "toonhit.efkefc", 1);
    need("rain", "simple_turbulence_fireworks.efkefc", 1);
    moon = [-0.62, 0.74, 0.26];
    low = [0.13, 0.13, 0.27];
    high = [0.008, 0.010, 0.036];
    fov = 46;
    glow_from = 0.55;
    timer = 0;
    shot = 0;
    castle = vertex_create_buffer();
    vertex_begin(castle, format);
    static tower = function(_x, _y, _r, _h, _n)
    {
        stone(castle, _x, _y, [[-1, 1.1], [2, 1.02], [_h - 1.6, 0.96], [_h - 0.9, 1.22], [_h, 1.22]], _r, _r, 0, 2, 0.004, _n, make_colour_rgb(_n, 0, 0));
        stone(castle, _x, _y, [[_h, 1.34], [_h + _r * 1.6, 0.66], [_h + _r * 3.9, 0.02]], _r, _r, 0, 2, 0.003, _n, make_colour_rgb(_n, 255, 0));
    };
    static wall = function(_x, _y, _w, _d, _h, _n) { stone(castle, _x, _y, [[-1, 1], [_h, 1]], _w, _d, 0, 24, 0.002, _n, make_colour_rgb(_n, 0, 0)); };
    stone(castle, 0, 66, [[-1, 1.12], [0.8, 1.08], [1.4, 0.98], [2.8, 0.95], [3.4, 0.86], [4.2, 0.82]], 32, 15, 0, 2, 0.085, 7, #02ff00);
    wall(0, 66, 17, 6, 10, 11); wall(0, 69, 9, 5, 19, 12); wall(-12, 64, 6, 4, 14, 13); wall(13, 65, 5, 4, 13, 14);
    var _list = [[-18, 61, 2.6, 15], [18, 61, 2.6, 16], [-7.5, 60, 2.2, 18], [7.5, 60, 2.2, 18], [-9, 69, 2.5, 27], [9, 69, 2.3, 25], [0, 70, 3.4, 35], [-23, 66, 2.0, 11], [23, 66, 2.1, 12], [3.5, 64, 1.5, 24], [-13.5, 67, 1.6, 21], [14, 68, 1.7, 22]];
    for (var _i = 0; _i < array_length(_list); _i++) tower(_list[_i][0], _list[_i][1], _list[_i][2], _list[_i][3], 20 + _i);
    vertex_end(castle);
    vertex_freeze(castle);
    rocks = vertex_create_buffer();
    vertex_begin(rocks, format);
    for (var _i = 0; _i < 8; _i++) stone(rocks, -3.6, -_i * 2.9 + 2.5, [[-1, 1.03], [0.35, 1.0], [0.4, 1.05], [0.72, 1.04], [0.8, 1.0]], 1.7, 1.47, 0, 9, 0.02, 30 + _i);
    column(rocks, -6.6, 2.2, 3.2, 70, true);
    column(rocks, -0.6, 2.2, 3.2, 77, true);
    vertex_end(rocks);
    vertex_freeze(rocks);
    random_set_seed(film ? 5 : old_seed);

    static burst = function(_x, _y, _z, _size, _colour, _kind = "burst")
    {
        cast(_kind, _x, _y, _z, { scale: _size, colour: _colour, pace: _kind == "burst" ? 0.62 : 0.8 });
        shine(_x, _y, _z, [colour_get_red(_colour) / 255, colour_get_green(_colour) / 255, colour_get_blue(_colour) / 255], [0, 0.4, 0.12, _size * 0.55, 0.5, _size * 0.2, 1.0, 0]);
    };
    static step = function(_seconds)
    {
        base_step();
        if (waiting > 0) return;
        var _dt = clock(_seconds);
        world_step(_dt);
        timer -= _dt;
        var _way = (time mod 12) / 12;
        static _colours = [ #ff5a4a, #ffb03a, #fff0a0, #5cff8a, #54c8ff, #8a7aff, #ff6ad8, #ffffff];
        while (timer <= 0)
        {
            timer += lerp(0.20, 0.055, _way);
            shot++;
            var _c = _colours[irandom(7)], _x = (frac(shot * 0.618) * 2 - 1) * 40 + random_range(-4, 4), _z = random_range(21, 38) + 8 * (abs(_x) < 12);
            burst(_x, random_range(56, 84), _z, random_range(1.9, 3.7), _c);
            if (shot mod 5 == 0) burst(_x, 78, _z, random_range(2.2, 3.6), _c, "star");
            if (shot mod 4 == 0) cast("rain", _x, 74, _z, { scale: 3.5, colour: _c, life: 2.4 });
        }
        eye = [-5.4 + 1.9 * dsin(time * 13 - 40), -15 + time mod 60 * 0.14, 2.3 + 0.03 * (time mod 60)];
        to = [0.4, 60, 18.5];
    };
    static things = function()
    {
        look(4);
        vertex_submit(castle, pr_trianglelist, -1);
        look(1);
        vertex_submit(rocks, pr_trianglelist, -1);
        draw_mage(-3.7, 2.4, 0.8, -84, 0.72, [0.16, 0.05, 0.22]);
    };
    static clean = function() { world_clean(); vertex_delete_buffer(castle); vertex_delete_buffer(rocks); };
}

// ---------------------------------------------------------------------------------------------------------------------
/// One effect, a column of water, in many sizes and places: a mage conducts it
function EfkFountains() : EfkWorld("Fountains: one effect, many sizes") constructor
{
    need("water", "toonwater.efkefc", 1);
    need("ring", "simple_ring_shape2.efkefc", 1);
    moon = [0.42, 0.88, 0.22];
    low = [0.46, 0.22, 0.34];
    high = [0.035, 0.030, 0.13];
    fov = 48;
    glow_from = 0.66;
    done = 0;
    rocks = vertex_create_buffer();
    vertex_begin(rocks, format);
    stone(rocks, 0, 0, [[-1, 1.1], [0.25, 1.08], [0.3, 0.96], [0.55, 0.95], [0.6, 0.8], [0.9, 0.79]], 2.3, 2.3, 0, 2, 0.008, 5);
    for (var _i = 0; _i < 12; _i++)
    {
        var _a = _i * 30 + 15, _x = dcos(_a) * 17, _y = dsin(_a) * 17 + 3, _high = _i == 7 || _i == 10 ? 2.1 : 6.5;
        if (_i == 8 || _i == 9) continue;
        column(rocks, _x, _y, _high, 200 + _i * 4, _high > 3);
        if (_i != 6 && _i != 7 && _i != 10 && _i != 11) stone(rocks, dcos(_a + 15) * 16.6, dsin(_a + 15) * 16.6 + 3, [[7.1, 1], [7.7, 1.02], [8.0, 1.06]], 4.9, 0.8, _a + 105, 9, 0.015, 260 + _i);
    }
    vertex_end(rocks);
    vertex_freeze(rocks);
    random_set_seed(old_seed);
    stones[2] = 0.5; stones[3] = 4.5;

    static jet = function(_angle, _far, _size)
    {
        var _x = dcos(_angle) * _far, _y = dsin(_angle) * _far;
        cast("water", _x, _y, 0.05, { scale: _size, turn: _angle });
        shine(_x, _y, 1.6, [0.20, 0.72, 1], [0, 0, 0.4, 0.5, 0.9, 5 * _size, 1.6, 1.0, 2.3, 0.2, 2.6, 0]);
    };
    static step = function(_seconds)
    {
        base_step();
        if (waiting > 0) return;
        world_step(clock(_seconds));
        // a wave around the mage, then all at once
        while (time >= done * 0.15)
        {
            var _k = done mod 40;
            if (_k < 21) jet(-90 + _k * 360 / 7 * 3, 6.0 + 2.6 * (_k mod 2), 0.13 + 0.035 * (_k mod 3));
            else if (_k == 26) for (var _i = 0; _i < 14; _i++) jet(_i * 360 / 14 + 12, 9.5, 0.15);
            done++;
        }
        var _a = -100 + time * 5;
        eye = [dcos(_a) * 16.5, dsin(_a) * 16.5, 3.4 + 0.9 * dsin(time * 20)];
        to = [0, 0, 2.9];
    };
    static things = function()
    {
        look(1);
        vertex_submit(rocks, pr_trianglelist, -1);
        draw_mage(0, 0, 0.9, 90 + 25 * dsin(time * 60), 1.15, [0.22, 0.09, 0.22]);
    };
    static clean = function() { world_clean(); vertex_delete_buffer(rocks); };
}

// ---------------------------------------------------------------------------------------------------------------------
/// 2D: the same effects in room pixels. A mage walks through a wood and its spells meet the spirits there. Click: a spell to that place
function EfkWood() : EfkPage("2D: a walk in the wood") constructor
{
    film = efk_film().name != "";
    time = 0;
    pace = 1;
    go = 0;
    waiting = 0;
    effects = {};
    lights = [];        // { x, y, wide, colour, keys, time, now }
    spirits = [];       // { x, y, size, seed, life, hit: seconds since it was hit, or -1 }
    bolts = [];         // { handle, x, y, to, time }
    surfaces = array_create(4, -1);
    mage = -1;
    calm = 0;
    timer = 1;
    glow_from = 0.60;
    hand = [352, 428];
    effekseer_set_2d();
    vertex_format_begin();
    vertex_format_add_position_3d();
    vertex_format_add_normal();
    vertex_format_add_colour();
    format = vertex_format_end();
    static need = function(_name, _file, _size = 1)
    {
        waiting++;
        effects[$ _name] = effekseer_effect_load("effects/" + _file, _size, method(self, function(_effect, _ok) { waiting--; if (!_ok) show_debug_message("EFK: " + effekseer_last_error()); }));
    };
    need("hit", "toonhit.efkefc", 1.0);
    need("sparks", "simple_sprite_billboard.efkefc", 1.0);
    need("beam", "laser01.efkefc", 1.3);
    need("thunder", "laser02.efkefc", 1.0);
    need("water", "toonwater.efkefc", 0.5);
    need("light", "spells/benediction.efk", 0.5);
    need("strike", "strike/lightningstrike.efk", 0.55);
    // the film: second, what, where
    plan = film ? [[0.0, "bolt", 760, 380], [0.3, "bolt", 930, 300], [0.6, "bolt", 1060, 430], [1.25, "water", 800, 560], [1.5, "water", 960, 560], [1.75, "water", 1120, 560], [3.3, "bolt", 900, 350], [3.9, "beam", 1000, 428], [5.5, "strike", 860, 560], [5.85, "strike", 1080, 560], [7.2, "bolt", 760, 330], [7.45, "bolt", 900, 420], [7.7, "bolt", 1040, 300], [8.4, "water", 900, 560], [8.65, "water", 1080, 560]] : [];

    static shine = function(_x, _y, _wide, _colour, _keys) { array_push(lights, { x: _x, y: _y, wide: _wide, colour: _colour, keys: _keys, time: 0, now: 0 }); };
    static spirit = function(_x, _y) { array_push(spirits, { x: _x, y: _y, size: random_range(120, 175), seed: random(9), life: 0, hit: -1 }); };
    /// Every spirit near a place goes
    static burst = function(_x, _y, _wide, _high = 0)
    {
        if (_high == 0) _high = _wide;
        for (var _i = 0; _i < array_length(spirits); _i++) if (spirits[_i].hit < 0 && abs(spirits[_i].x - _x) < _wide && abs(spirits[_i].y - _y) < _high)
        {
            spirits[_i].hit = 0;
            effekseer_set_color(effekseer_play(effects.sparks, spirits[_i].x, spirits[_i].y, 0), #6a48b0, 255);
        }
    };
    static act = function(_what, _x, _y)
    {
        var _h;
        switch (_what)
        {
            case "bolt":
                _h = effekseer_play(effects.sparks, hand[0], hand[1], 0);
                effekseer_set_scale(_h, 0.3, 0.3, 0.3);
                var _orb = effekseer_play(effects.light, hand[0], hand[1], 0);
                effekseer_set_scale(_orb, 0.15, 0.15, 0.15);
                effekseer_set_speed(_orb, 0.6);
                effekseer_set_color(_orb, #90ffb0, 255);
                array_push(bolts, { handle: _orb, x: _x, y: _y, time: 0, spark: 0 });
                shine(hand[0], hand[1], 260, [0.5, 1, 0.7], [0, 1.2, 0.5, 0]);
                break;
            case "water":
                effekseer_play(effects.water, _x, _y, 0);
                shine(_x, _y - 150, 420, [0.2, 0.65, 1], [0, 0, 0.5, 1.0, 1.3, 1.2, 2.2, 0.5, 3, 0]);
                array_push(bolts, { handle: -1, x: _x, y: 380, time: -0.15, spark: 0 });
                break;
            case "beam":
                effekseer_play(effects.beam, hand[0] + 20, hand[1], 0);
                shine(hand[0] + 300, hand[1], 620, [0.3, 1, 0.4], [0, 0.3, 0.3, 0.6, 0.4, 1.3, 0.9, 1.0, 1.2, 0]);
                array_push(bolts, { handle: -1, x: _x, y: -1, time: 0, spark: 0 });
                break;
            case "strike":
                effekseer_set_color(effekseer_play(effects.strike, _x, _y, 0), #383840, 255);
                shine(_x, _y - 180, 760, [0.72, 0.5, 1], [0, 0, 0.2, 0.5, 0.42, 0.8, 0.8, 0.5, 1.3, 0.3, 2.2, 0]);
                array_push(bolts, { handle: -1, x: _x, y: 380, time: -0.05, spark: 0 });
                break;
            case "light":
                effekseer_play(effects.light, _x, _y, 0);
                shine(_x, _y, 700, [1, 0.75, 0.35], [0, 0, 0.15, 0.9, 0.6, 0.7, 1.5, 0.6, 2.4, 0]);
                break;
        }
    };
    static step = function(_seconds)
    {
        if (waiting > 0) { base_step(); return; }
        var _dt = film ? 1 / 60 : _seconds;
        time += _dt;
        go += _dt * 62;
        if (!base_step() && !film && device_mouse_check_button_pressed(0, mb_left) && device_mouse_y_to_gui(0) > 80)
        {
            static _next = 0;
            var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0), _all = ["bolt", "bolt", "water", "bolt", "beam", "strike"], _what = _all[_next mod 6];
            _next++;
            act(_what, _mx, _what == "water" || _what == "strike" ? 560 : _my);
        }
        while (array_length(plan) > 0 && time >= plan[0][0]) { act(plan[0][1], plan[0][2], plan[0][3]); array_delete(plan, 0, 1); }
        timer -= _dt;
        if (timer <= 0 && array_length(spirits) < 8) { timer = film ? 0.3 : 0.9; spirit(random_range(1330, 1420), random_range(260, 470)); }
        if (film && time < 0.05 && array_length(spirits) < 6) for (var _i = 0; _i < 7; _i++) spirit(700 + _i * 88, 300 + 150 * frac(_i * 0.618));
        for (var _i = array_length(spirits) - 1; _i >= 0; _i--)
        {
            var _s = spirits[_i];
            _s.life = min(1, _s.life + _dt * 2 + (film && time < 0.1));
            _s.x -= _dt * (film ? 130 : 74);
            _s.y += _dt * 22 * dsin(time * 90 + _s.seed * 90);
            if (_s.hit >= 0) _s.hit += _dt;
            if (_s.hit > 0.35 || _s.x < 440) _s.life -= _dt * 5;
            if (_s.life <= 0) array_delete(spirits, _i, 1);
        }
        for (var _i = array_length(bolts) - 1; _i >= 0; _i--)
        {
            var _b = bolts[_i], _t;
            _b.time += _dt;
            _t = _b.time / 0.42;
            if (_b.handle != -1) // a handle that moves
            {
                var _u = min(1, _t), _x = lerp(hand[0], _b.x, _u), _y = lerp(hand[1], _b.y, _u) - 90 * _u * (1 - _u);
                effekseer_set_position(_b.handle, _x, _y, 0);
                if (floor(_b.time * 30) > _b.spark)
                {
                    _b.spark = floor(_b.time * 30);
                    var _h = effekseer_play(effects.sparks, _x, _y, 0);
                    effekseer_set_scale(_h, 0.22, 0.22, 0.22);
                    effekseer_set_color(_h, #80ffb0, 255);
                }
            }
            if (_t < 1) continue;
            if (_b.y == -1) burst(_b.x, hand[1], 640, 75);
            else
            {
                burst(_b.x, _b.y, 130, _b.handle == -1 ? 260 : 130);
                if (_b.handle != -1) { effekseer_play(effects.hit, _b.x, _b.y, 0); effekseer_stop(_b.handle); shine(_b.x, _b.y, 380, [1, 0.6, 0.25], [0, 0.3, 0.25, 0.9, 0.7, 0]); }
            }
            array_delete(bolts, _i, 1);
        }
        for (var _i = array_length(lights) - 1; _i >= 0; _i--)
        {
            var _l = lights[_i];
            _l.time += _dt;
            _l.now = efk_strength(_l.keys, _l.time);
            if (_l.time > _l.keys[array_length(_l.keys) - 2]) array_delete(lights, _i, 1);
        }
    };
    static canvas = function(_i, _w, _h)
    {
        if (surface_exists(surfaces[_i]) && surface_get_width(surfaces[_i]) != _w) surface_free(surfaces[_i]);
        if (!surface_exists(surfaces[_i])) surfaces[_i] = surface_create(_w, _h);
        return surfaces[_i];
    };
    /// A picture over the place, with the wood's shader
    static sheet = function(_kind, _x, _y, _w, _h, _place, _colour, _third, _fourth)
    {
        shader_set(shd_efk_wood);
        shader_set_uniform_f(shader_get_uniform(shd_efk_wood, "u_kind"), _kind, time, _third, _fourth);
        shader_set_uniform_f_array(shader_get_uniform(shd_efk_wood, "u_light"), _place);
        shader_set_uniform_f_array(shader_get_uniform(shd_efk_wood, "u_colour"), _colour);
        draw_primitive_begin_texture(pr_trianglestrip, -1);
        draw_vertex_texture(_x, _y, 0, 0);
        draw_vertex_texture(_x + _w, _y, 1, 0);
        draw_vertex_texture(_x, _y + _h, 0, 1);
        draw_vertex_texture(_x + _w, _y + _h, 1, 1);
        draw_primitive_end();
        shader_reset();
    };
    static draw_mage = function(_place, _colour)
    {
        if (mage == -1)
        {
            if (obj_efk_demo.mage_file == -1) return;
            mage = efk_mage(obj_efk_demo.mage_file, format);
        }
        if (mage == -1) return;
        // 70 pixels are 1 here; the model looks to the right
        var _up = os_type == os_windows && os_browser == browser_not_a_browser ? 1 : -1, _s = shd_efk_world, _l = array_create(16, 0), _c = array_create(12, 0), _u = function(_n) { return shader_get_uniform(shd_efk_world, _n); };
        for (var _i = 0; _i < 4; _i++)
        {
            _l[_i * 4] = (640 - _place[_i * 4]) / 70; _l[_i * 4 + 1] = -1.2; _l[_i * 4 + 2] = (360 - _place[_i * 4 + 1]) / 70; _l[_i * 4 + 3] = _place[_i * 4 + 3] * 0.8;
            for (var _k = 0; _k < 3; _k++) _c[_i * 3 + _k] = _colour[_i * 3 + _k];
        }
        matrix_set(matrix_view, matrix_build_lookat(0, -60, 0, 0, 0, 0, 0, 0, 1));
        matrix_set(matrix_projection, matrix_build_projection_ortho(1280 / 70, _up * 720 / 70, 1, 200));
        matrix_set(matrix_world, matrix_build(5.35, 0, -2.95 + 0.05 * dsin(time * 230), 0, 3 * dsin(time * 115), 162, 1, 1, 1));
        gpu_set_ztestenable(true); gpu_set_zwriteenable(true);
        shader_set(_s);
        shader_set_uniform_f(_u("u_kind"), 3, time, 1, 0);
        shader_set_uniform_f(_u("u_wind"), time * 1.6, 0.28, 2.0, 0);
        shader_set_uniform_f(_u("u_eye"), -3, -60, 2);
        shader_set_uniform_f(_u("u_moon"), -0.55, 0.45, 0.70);
        shader_set_uniform_f(_u("u_low"), 0.22, 0.42, 0.46);
        shader_set_uniform_f(_u("u_high"), 0.03, 0.08, 0.12);
        shader_set_uniform_f(_u("u_cloth"), 0.20, 0.07, 0.26);
        shader_set_uniform_f_array(_u("u_light"), _l);
        shader_set_uniform_f_array(_u("u_colour"), _c);
        shader_set_uniform_f_array(_u("u_stone"), array_create(48, 0));
        vertex_submit(mage, pr_trianglelist, -1);
        shader_reset();
        gpu_set_ztestenable(false); gpu_set_zwriteenable(false);
        matrix_set(matrix_world, matrix_build_identity());
    };
    static flat = function()
    {
        matrix_set(matrix_view, matrix_build_lookat(640, 360, -100, 640, 360, 0, 0, 1, 0));
        matrix_set(matrix_projection, matrix_build_projection_ortho(1280, 720, 1, 400));
    };
    static draw = function()
    {
        var _w = film ? 1920 : EFK_W, _h = film ? 1080 : EFK_H, _t = get_timer(), _place = array_create(24, 0), _colour = array_create(18, 0);
        array_sort(lights, function(_a, _b) { return sign(_b.now - _a.now); });
        for (var _i = 0; _i < min(6, array_length(lights)); _i++)
        {
            var _l = lights[_i];
            _place[_i * 4] = _l.x; _place[_i * 4 + 1] = _l.y; _place[_i * 4 + 2] = _l.wide; _place[_i * 4 + 3] = _l.now;
            for (var _k = 0; _k < 3; _k++) _colour[_i * 3 + _k] = _l.colour[_k];
        }
        gpu_set_cullmode(cull_noculling);
        surface_set_target(canvas(0, _w, _h));
        draw_clear_alpha(c_black, 1);
        flat();
        // the sky, five layers from far to near, and the rays: one draw each. All in one draw took Direct3D minutes to compile
        sheet(0, 0, 0, 1280, 720, _place, _colour, go, 0);
        gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha);
        for (var _i = 4; _i < 9; _i++) sheet(_i, 0, 0, 1280, 720, _place, _colour, go, 0);
        gpu_set_blendmode_ext(bm_one, bm_one);
        sheet(3, 0, 0, 1280, 720, _place, _colour, go, 0);
        gpu_set_blendmode(bm_normal);
        for (var _i = 0; _i < array_length(spirits); _i++) { var _s = spirits[_i], _z = _s.size * (_s.hit > 0 ? 1 + _s.hit * 1.2 : 1); sheet(2, _s.x - _z / 2, _s.y - _z / 2, _z, _z, _place, _colour, _s.seed, clamp(_s.life, 0, 1)); }
        draw_mage(_place, _colour);
        flat();
        effekseer_draw();
        flat();
        sheet(1, 0, 0, 1280, 720, _place, _colour, go, 0);
        surface_reset_target();
        var _gw = _w div 4, _gh = _h div 4, _way = shader_get_uniform(shd_efk_glow, "u_way");
        gpu_set_blendenable(false);
        gpu_set_tex_filter(true);
        canvas(1, _gw, _gh); canvas(2, _gw, _gh);
        for (var _i = 0; _i < 3; _i++)
        {
            surface_set_target(surfaces[_i == 1 ? 2 : 1]);
            if (_i > 0) { shader_set(shd_efk_glow); shader_set_uniform_f(_way, _i == 1 ? 1.6 / _gw : 0, _i == 1 ? 0 : 1.6 / _gh, _i == 1 ? glow_from : 0); }
            draw_surface_stretched(_i == 0 ? surfaces[0] : (_i == 1 ? surfaces[1] : surfaces[2]), 0, 0, _gw, _gh);
            if (_i > 0) shader_reset();
            surface_reset_target();
        }
        surface_set_target(surfaces[0]);
        gpu_set_blendenable(true);
        gpu_set_blendmode_ext_sepalpha(bm_one, bm_inv_src_color, bm_zero, bm_one);
        draw_surface_stretched(surfaces[1], 0, 0, _w, _h);
        gpu_set_blendmode(bm_normal);
        surface_reset_target();
        gpu_set_blendenable(false);
        draw_surface_stretched(surfaces[0], 0, 0, EFK_W, EFK_H);
        gpu_set_blendenable(true);
        gpu_set_tex_filter(false);
        draw_ms = (get_timer() - _t) / 1000;
        if (film && waiting <= 0) efk_film_save(surfaces[0]);
    };
    static gui = function()
    {
        if (film) return;
        base_gui();
        efk_text(20, 700, $"{effekseer_get_total_instance_count()} particles, {fps} frames per second", #9fb0c0, 1.1);
    };
    static clean = function()
    {
        base_clean();
        var _n = struct_get_names(effects);
        for (var _i = 0; _i < array_length(_n); _i++) effekseer_effect_destroy(effects[$ _n[_i]]);
        if (mage != -1) vertex_delete_buffer(mage);
        vertex_format_delete(format);
        for (var _i = 0; _i < 4; _i++) if (surface_exists(surfaces[_i])) surface_free(surfaces[_i]);
    };
}
