// The demo's first page: spells in a stone circle at night. Every spell is one effect; the light that it throws on the stones, the wet
// floor and the glow are this page's own shaders (shd_efk_seal, shd_efk_glow), not part of the extension.
// Films (see efk_film): GMEFFEKSEER_SHOW=seal is the page as it is; lances, swords, strike and light show some of its spells from nearer.

/// [name, file, height, size, colour of its light, [second, strength, second, strength...], seconds it lasts, how bright]
function efk_spells()
{
    static _list = [
        ["Benediction", "effects/spells/benediction.efk", 3.3, 0.52, [1, 0.72, 0.28], [0, 0, 0.12, 2.2, 0.5, 1.5, 1.0, 2.0, 1.6, 0.9, 2.4, 0], 5, 1],
        ["Blood lances", "effects/spells/bloodlance.efk", 0.25, 0.55, [1, 0.10, 0.07], [0, 0, 0.15, 1.7, 0.6, 0.8, 2.1, 1.0, 2.35, 2.4, 3.2, 0.8, 4.2, 0], 5, 1],
        ["Ember", "effects/spells/sword_ember.efk", 2.3, 0.42, [1, 0.42, 0.12], [0, 0, 0.5, 0.35, 1.2, 0.9, 1.9, 0.8, 2.3, 2.0, 2.8, 1.0, 3.4, 0], 4.4, 0.8],
        ["Moonlight", "effects/spells/sword_moonlight.efk", 2.3, 0.42, [0.20, 1, 0.80], [0, 0, 0.5, 0.35, 1.2, 0.9, 1.9, 0.8, 2.3, 2.0, 2.8, 1.0, 3.4, 0], 4.4, 0.42],
        ["Lightning", "effects/spells/sword_lightning.efk", 2.3, 0.42, [0.36, 0.42, 1], [0, 0, 0.5, 0.5, 1.2, 1.2, 1.9, 0.9, 2.3, 2.2, 2.8, 1.0, 3.4, 0], 4.0, 0.65],
        ["Water", "effects/toonwater.efkefc", 0.1, 0.62, [0.16, 0.62, 1], [0, 0, 0.4, 0.8, 0.9, 1.7, 1.6, 1.5, 2.3, 0.4, 3.0, 0], 4, 1],
        ["Cosmic mist", "effects/spells/cosmicmist.efk", 3.3, 0.5, [0.28, 1, 0.78], [0, 0, 0.12, 2.0, 0.6, 1.6, 1.4, 1.5, 2.0, 0.8, 3.4, 0.4, 4.6, 0], 6, 0.6],
        ["Strike", "effects/strike/lightningstrike.efk", 0.3, 0.36, [0.74, 0.46, 1], [0, 0, 0.2, 0.7, 0.42, 3.2, 0.7, 1.6, 1.2, 0.8, 2.4, 0], 4, 0.3]];
    return _list;
}

function EfkSeal() : EfkPage("The seal: every spell is one effect") constructor
{
    show = efk_film().name;
    film = show != "";
    time = 0;
    next = 0;
    angle = 0;
    phone = os_type == os_android || os_type == os_ios || os_browser != browser_not_a_browser;
    spells = [];
    casts = [];     // what is going on: { spell, handle, x, y, time }
    waiting = array_length(efk_spells());
    surfaces = array_create(5, -1);
    stones = array_create(48, 0);
    // [second, spell, x, y]
    plan = [[0.3, 0, 0, 0], [2.5, 1, 0, 0], [6.2, 2, -4.4, -2.5], [6.9, 3, 4.4, -2.5], [7.6, 4, 0, 4.6], [11.6, 5, 0, 0], [14.0, 6, 0, 0], [17.4, 7, 0, 0]];
    length = 20;
    near_ = 1;      // how far the camera is, 1 is the page as it is
    low_ = 0;
    switch (show)
    {
        case "lances": plan = [[0.0, 1, 0, 0], [4.6, 1, 0, 0]]; length = 99; near_ = 0.80; low_ = -1.2; break;
        case "swords": plan = [[0.0, 3, 0, 1.5], [0.3, 2, -5.2, -1.5], [0.6, 4, 5.2, -1.5], [4.5, 2, 0, 1.5], [4.8, 4, -5.2, -1.5], [5.1, 3, 5.2, -1.5]]; length = 99; near_ = 0.82; low_ = -1.6; break;
        case "strike": plan = [[0.0, 7, 0, 0], [2.0, 7, -6, 4], [3.4, 7, 6, 3], [4.8, 7, -1, 6], [6.2, 7, 0, 0]]; length = 99; near_ = 1.05; low_ = -2.0; break;
        case "light": plan = [[0.0, 0, 0, 0], [3.0, 6, 0, 0]]; length = 99; near_ = 0.9; low_ = -1.0; break;
    }
    upright = [1, 0, 0, 0,  0, 0, 1, 0,  0, -1, 0, 0,  0, 0, 0, 1]; // x, y, z of an effect are x, z, -y here
    for (var _i = 0, _l = efk_spells(); _i < array_length(_l); _i++)
        array_push(spells, effekseer_effect_load(_l[_i][1], _l[_i][3], method(self, function(_effect, _ok) { waiting--; if (!_ok) show_debug_message("EFK: " + effekseer_last_error()); })));
    effekseer_set_3d();
    array_push(buttons, new EfkButton(1040, 12, 224, 56, "Next spell", function() { obj_efk_demo.page.cast(); }));

    // ----- the stones
    vertex_format_begin();
    vertex_format_add_position_3d();
    vertex_format_add_normal();
    format = vertex_format_end();
    static triangle = function(_b, _a, _c, _d)
    {
        var _ux = _c[0] - _a[0], _uy = _c[1] - _a[1], _uz = _c[2] - _a[2], _vx = _d[0] - _a[0], _vy = _d[1] - _a[1], _vz = _d[2] - _a[2];
        var _nx = _uy * _vz - _uz * _vy, _ny = _uz * _vx - _ux * _vz, _nz = _ux * _vy - _uy * _vx, _l = max(0.0001, sqrt(_nx * _nx + _ny * _ny + _nz * _nz)), _p = [_a, _c, _d];
        for (var _i = 0; _i < 3; _i++) { vertex_position_3d(_b, _p[_i][0], _p[_i][1], _p[_i][2]); vertex_normal(_b, _nx / _l, _ny / _l, _nz / _l); }
    };
    /// a rough block: 5 levels of 12 corners, narrower at the top. turned by _angle, its middle at _x, _y
    static block = function(_b, _x, _y, _z, _wide, _deep, _high, _angle, _seed, _lean = 0)
    {
        var _rows = [], _levels = 6;
        random_set_seed(_seed);
        for (var _k = 0; _k <= _levels; _k++)
        {
            var _t = _k / _levels, _row = [], _thin = (1 - 0.16 * _t) * (_k == _levels ? 0.86 : 1);
            for (var _i = 0; _i < 12; _i++)
            {
                var _a = _i * 30 + 15, _c = dcos(_a), _s = dsin(_a), _m = 1 / power(power(abs(_c), 5) + power(abs(_s), 5), 0.2), _j = random_range(0.93, 1.05);
                var _px = _c * _m * _wide * _thin * _j + _lean * _t, _py = _s * _m * _deep * _thin * _j;
                array_push(_row, [_x + _px * dcos(_angle) - _py * dsin(_angle), _y + _px * dsin(_angle) + _py * dcos(_angle), _z + _high * _t + (_k == 0 ? 0 : random_range(-0.10, 0.10))]);
            }
            array_push(_rows, _row);
        }
        for (var _k = 0; _k < _levels; _k++) for (var _i = 0; _i < 12; _i++)
        {
            var _n = (_i + 1) mod 12;
            triangle(_b, _rows[_k][_i], _rows[_k][_n], _rows[_k + 1][_n]);
            triangle(_b, _rows[_k][_i], _rows[_k + 1][_n], _rows[_k + 1][_i]);
        }
        for (var _k = 0; _k <= _levels; _k += _levels)
        {
            var _r = _rows[_k], _mid = [0, 0, 0];
            for (var _i = 0; _i < 12; _i++) for (var _c = 0; _c < 3; _c++) _mid[_c] += _r[_i][_c] / 12;
            for (var _i = 0; _i < 12; _i++) if (_k == 0) triangle(_b, _mid, _r[(_i + 1) mod 12], _r[_i]); else triangle(_b, _mid, _r[_i], _r[(_i + 1) mod 12]);
        }
    };
    var _seed = random_get_seed();
    rocks = vertex_create_buffer();
    vertex_begin(rocks, format);
    for (var _i = 0; _i < 12; _i++)
    {
        var _a = _i * 30 + 12, _x = dcos(_a) * 17, _y = dsin(_a) * 17, _low = _i == 4 || _i == 9, _high = _low ? 3 : 7.1 + 0.6 * dsin(_i * 97);
        block(rocks, _x, _y, 0, 1.55, 0.85, _high, _a + 90, 11 + _i);
        stones[_i * 4] = _x; stones[_i * 4 + 1] = _y; stones[_i * 4 + 2] = 1.35; stones[_i * 4 + 3] = _high;
        if (_i mod 4 == 0) // a stone across two
        {
            var _m = _a + 15;
            block(rocks, dcos(_m) * 16.5, dsin(_m) * 16.5, 7.1, 5.6, 0.72, 1.0, _m + 90, 40 + _i);
        }
    }
    for (var _i = 0; _i < 26; _i++)
    {
        random_set_seed(100 + _i);
        var _a = random(360), _d = random_range(23, 44), _s = random_range(0.5, 1.5);
        block(rocks, dcos(_a) * _d, dsin(_a) * _d, -0.2, _s, _s * 0.8, _s * random_range(0.7, 2.2), random(360), 200 + _i, random_range(-0.4, 0.4));
    }
    vertex_end(rocks);
    vertex_freeze(rocks);
    random_set_seed(_seed);
    ground = vertex_create_buffer();
    vertex_begin(ground, format);
    for (var _i = 0; _i < 48; _i++) triangle(ground, [0, 0, 0], [dcos(_i * 7.5) * 90, dsin(_i * 7.5) * 90, 0], [dcos(_i * 7.5 + 7.5) * 90, dsin(_i * 7.5 + 7.5) * 90, 0]);
    vertex_end(ground);
    vertex_freeze(ground);
    dome = vertex_create_buffer();
    vertex_begin(dome, format);
    for (var _i = 0; _i < 24; _i++) for (var _k = -1; _k < 6; _k++)
    {
        var _p = [];
        for (var _c = 0; _c < 4; _c++) { var _u = (_i + (_c & 1)) * 15, _v = (_k + (_c >> 1)) * 15; array_push(_p, [dcos(_u) * dcos(_v) * 300, dsin(_u) * dcos(_v) * 300, dsin(_v) * 300]); }
        triangle(dome, _p[0], _p[1], _p[2]);
        triangle(dome, _p[1], _p[3], _p[2]);
    }
    vertex_end(dome);
    vertex_freeze(dome);

    // ----- the spells
    static play = function(_spell, _x, _y)
    {
        // the effects were made with y up, this world has z up: see upright
        var _h = effekseer_play(spells[_spell], _x, efk_spells()[_spell][2], -_y);
        if (_h <= 0) return -1;
        array_push(casts, { spell: _spell, handle: _h, x: _x, y: _y, time: 0 });
        return _h;
    };
    static cast = function()
    {
        // the next in the plan, now
        var _t = plan[next mod array_length(plan)][0];
        time = floor(time / length) * length + _t;
        if (next mod array_length(plan) == 0 && next > 0) time += length;
    };
    static strength = function(_cast)
    {
        var _k = efk_spells()[_cast.spell][5], _n = array_length(_k), _t = _cast.time;
        for (var _i = 2; _i < _n; _i += 2) if (_t < _k[_i]) return lerp(_k[_i - 1], _k[_i + 1], (_t - _k[_i - 2]) / (_k[_i] - _k[_i - 2])) * (0.92 + 0.08 * dsin(_t * 2900));
        return 0;
    };
    static step = function(_seconds)
    {
        base_step();
        if (waiting > 0) return;
        if (film) _seconds = 1 / 60;
        time += _seconds;
        angle += _seconds * 7;
        for (var _i = array_length(casts) - 1; _i >= 0; _i--) 
        {
            // each fades out in its last half second (the swords would strike again and again)
            var _c = casts[_i], _spell = efk_spells()[_c.spell], _left = clamp((_spell[6] - _c.time) * 2, 0, 1);
            _c.time += _seconds;
            effekseer_set_color(_c.handle, _spell[7] * 255, _spell[7] * 255, _spell[7] * 255, _left * 255);
            if (_left <= 0) { effekseer_stop(_c.handle); array_delete(casts, _i, 1); }
        }
        while (time - floor(next / array_length(plan)) * length >= plan[next mod array_length(plan)][0])
        {
            var _p = plan[next mod array_length(plan)];
            play(_p[1], _p[2], _p[3]);
            next++;
        }
    };

    // ----- drawing
    static canvas = function(_i, _w, _h)
    {
        if (surface_exists(surfaces[_i]) && (surface_get_width(surfaces[_i]) != _w || surface_get_height(surfaces[_i]) != _h)) surface_free(surfaces[_i]);
        if (!surface_exists(surfaces[_i])) surfaces[_i] = surface_create(_w, _h);
        return surfaces[_i];
    };
    static world = function(_eye, _up, _lights, _mirrored)
    {
        gpu_set_ztestenable(true); gpu_set_zwriteenable(true); gpu_set_blendenable(false);
        shader_set(shd_efk_seal);
        shader_set_uniform_f(shader_get_uniform(shd_efk_seal, "u_eye"), _eye[0], _eye[1], _eye[2]);
        shader_set_uniform_f_array(shader_get_uniform(shd_efk_seal, "u_light"), _lights[0]);
        shader_set_uniform_f_array(shader_get_uniform(shd_efk_seal, "u_colour"), _lights[1]);
        shader_set_uniform_f_array(shader_get_uniform(shd_efk_seal, "u_stone"), stones);
        var _kind = shader_get_uniform(shd_efk_seal, "u_kind");
        // never the surface that is drawn on now: browsers would draw nothing
        texture_set_stage(shader_get_sampler_index(shd_efk_seal, "u_mirror"), surface_get_texture(surfaces[_mirrored ? 1 : 0]));
        shader_set_uniform_f(_kind, 2, time, _up, 0);
        matrix_set(matrix_world, matrix_build(_eye[0], _eye[1], 0, 0, 0, 0, 1, 1, 1));
        gpu_set_zwriteenable(false);
        vertex_submit(dome, pr_trianglelist, -1);
        gpu_set_zwriteenable(true);
        matrix_set(matrix_world, matrix_build_identity());
        // the floor leaves no depth: smoke that reaches it would end in a straight line
        if (!_mirrored) { gpu_set_zwriteenable(false); shader_set_uniform_f(_kind, 0, time, _up, 1); vertex_submit(ground, pr_trianglelist, -1); gpu_set_zwriteenable(true); }
        shader_set_uniform_f(_kind, 1, time, _up, 0);
        vertex_submit(rocks, pr_trianglelist, -1);
        shader_reset();
        gpu_set_blendenable(true);
        // effects have y up. Turning the whole view for them is better than turning each effect: pictures that face the camera stay upright
        matrix_set(matrix_view, matrix_multiply(upright, matrix_get(matrix_view)));
        effekseer_draw();
        gpu_set_ztestenable(false); gpu_set_zwriteenable(false);
    };
    static draw = function()
    {
        var _w = film ? 3840 : EFK_W, _h = film ? 2160 : EFK_H, _t = get_timer(), _old = [matrix_get(matrix_view), matrix_get(matrix_projection), matrix_get(matrix_world)];
        // the strongest three spells give light
        var _give = [], _place = array_create(12, 0), _colour = array_create(9, 0), _flash = 0;
        for (var _i = 0; _i < array_length(casts); _i++) { var _s = strength(casts[_i]); if (_s > 0.003) { array_push(_give, [_s, casts[_i]]); _flash = max(_flash, _s); } }
        array_sort(_give, function(_a, _b) { return sign(_b[0] - _a[0]); });
        for (var _i = 0; _i < min(phone ? 1 : 3, array_length(_give)); _i++)
        {
            var _c = _give[_i][1], _spell = efk_spells()[_c.spell];
            _place[_i * 4] = _c.x; _place[_i * 4 + 1] = _c.y; _place[_i * 4 + 2] = 3.4; _place[_i * 4 + 3] = _give[_i][0];
            for (var _k = 0; _k < 3; _k++) _colour[_i * 3 + _k] = _spell[4][_k];
        }
        // Direct3D and OpenGL draw surfaces the other way round
        var _up = os_type == os_windows && os_browser == browser_not_a_browser ? 1 : -1, _far = (14.2 - 1.2 * dsin(angle * 1.7 + 20)) * near_, _turn = angle - 78, _shake = max(0, _flash - 1.9) * 0.10;
        var _eye = [dcos(_turn) * _far, dsin(_turn) * _far, 4.4 + low_ + 1.6 * dsin(angle * 1.3) + _shake * dsin(time * 3700)], _to = [0, 0, 3.0 + _shake * dsin(time * 4300)];
        var _lens = matrix_build_projection_perspective_fov(_up * 56, _up * _w / _h, 0.3, 700);
        // the world upside down, for the wet floor
        gpu_set_cullmode(cull_noculling);
        canvas(1, _w, _h);
        surface_set_target(canvas(0, _w div 2, _h div 2));
        draw_clear_alpha(c_black, 1);
        matrix_set(matrix_projection, _lens);
        matrix_set(matrix_view, matrix_multiply(matrix_build(0, 0, 0, 0, 0, 0, 1, 1, -1), matrix_build_lookat(_eye[0], _eye[1], _eye[2], _to[0], _to[1], _to[2], 0, 0, 1)));
        world([_eye[0], _eye[1], -_eye[2]], _up, [_place, _colour], true);
        surface_reset_target();
        // the world
        surface_set_target(canvas(1, _w, _h));
        draw_clear_alpha(c_black, 1);
        matrix_set(matrix_projection, _lens);
        matrix_set(matrix_view, matrix_build_lookat(_eye[0], _eye[1], _eye[2], _to[0], _to[1], _to[2], 0, 0, 1));
        world(_eye, _up, [_place, _colour], false);
        surface_reset_target();
        matrix_set(matrix_world, _old[2]);
        // the glow
        var _gw = EFK_W div 4 * (film ? 1.5 : 1), _gh = EFK_H div 4 * (film ? 1.5 : 1), _way = shader_get_uniform(shd_efk_glow, "u_way");
        gpu_set_blendenable(false);
        gpu_set_tex_filter(true);
        canvas(2, _gw, _gh); canvas(3, _gw, _gh);
        for (var _i = 0; _i < 3; _i++)
        {
            surface_set_target(surfaces[_i == 1 ? 3 : 2]);
            if (_i > 0) { shader_set(shd_efk_glow); shader_set_uniform_f(_way, _i == 1 ? 1.6 / _gw : 0, _i == 1 ? 0 : 1.6 / _gh, _i == 1 ? 0.55 : 0); }
            draw_surface_stretched(_i == 0 ? surfaces[1] : (_i == 1 ? surfaces[2] : surfaces[3]), 0, 0, _gw, _gh);
            if (_i > 0) shader_reset();
            surface_reset_target();
        }
        surface_set_target(surfaces[1]);
        gpu_set_blendenable(true);
        gpu_set_blendmode_ext_sepalpha(bm_one, bm_inv_src_color, bm_zero, bm_one);
        draw_surface_stretched(surfaces[2], 0, 0, _w, _h);
        gpu_set_blendmode(bm_normal);
        surface_reset_target();
        matrix_set(matrix_view, _old[0]);
        matrix_set(matrix_projection, _old[1]);
        gpu_set_blendenable(false);
        draw_surface_stretched(surfaces[1], 0, 0, EFK_W, EFK_H);
        gpu_set_blendenable(true);
        gpu_set_tex_filter(false);
        draw_ms = (get_timer() - _t) / 1000;
        if (!film || waiting > 0) return;
        surface_set_target(canvas(4, 1920, 1080));
        gpu_set_blendenable(false);
        gpu_set_tex_filter(true);
        draw_surface_stretched(surfaces[1], 0, 0, 1920, 1080);
        gpu_set_blendenable(true);
        gpu_set_tex_filter(false);
        surface_reset_target();
        efk_film_save(surfaces[4]);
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
        for (var _i = 0; _i < array_length(spells); _i++) effekseer_effect_destroy(spells[_i]);
        effekseer_set_2d();
        vertex_delete_buffer(rocks); vertex_delete_buffer(ground); vertex_delete_buffer(dome);
        vertex_format_delete(format);
        // browsers complain in every later frame when a freed surface is still set as a texture
        texture_set_stage(shader_get_sampler_index(shd_efk_seal, "u_mirror"), surface_get_texture(application_surface));
        for (var _i = 0; _i < 5; _i++) if (surface_exists(surfaces[_i])) surface_free(surfaces[_i]);
    };
}
