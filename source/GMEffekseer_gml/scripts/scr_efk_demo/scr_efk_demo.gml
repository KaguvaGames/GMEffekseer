// The demo's pages. The effects in datafiles/effects are samples of Effekseer (CC0 and MIT, see LICENSE-THIRD-PARTY.txt).
#macro EFK_W 1280
#macro EFK_H 720
#macro EFK_AUTOTEST false   // the test scripts turn it on where a game gets no environment variables

// the demo's effects: [name on the button, file, scale]
function efk_demo_effects()
{
    static _list = [
        ["Laser", "effects/laser01.efkefc", 1],
        ["Thunder laser", "effects/laser02.efkefc", 1],
        ["Fire ring", "effects/simple_ring_shape2.efkefc", 1],
        ["Fireworks", "effects/simple_turbulence_fireworks.efkefc", 1],
        ["Toon hit", "effects/toonhit.efkefc", 1],
        ["Sword", "effects/simple_ribbon_sword.efkefc", 1],
        ["Arrows", "effects/simple_model_uv.efkefc", 1],
        ["Glow", "effects/simple_turbulence_particles.efkefc", 1],
        ["Trail", "effects/simple_track1.efkefc", 1],
        ["Sound ring", "effects/sound_ring.efkefc", 1],
        ["Red square", "effects/square_r.efkefc", 0.1]];
    return _list;
}

function efk_text(_x, _y, _t, _colour = c_white, _size = 1.4, _align = fa_left)
{
    draw_set_halign(_align); draw_set_valign(fa_middle);
    draw_set_colour(_colour); draw_text_transformed(_x, _y, _t, _size, _size, 0);
    draw_set_halign(fa_left); draw_set_valign(fa_top); draw_set_colour(c_white);
}

/// A button: a rounded box that answers a click or a tap
function EfkButton(_x, _y, _w, _h, _label, _action) constructor
{
    x = _x; y = _y; w = _w; h = _h; label = _label; action = _action; lit = false; name = _label;
    // true when the pointer is on it and pressed: the page then doesn't play an effect there
    static step = function()
    {
        var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
        var _in = point_in_rectangle(_mx, _my, x, y, x + w, y + h);
        if (_in && device_mouse_check_button_pressed(0, mb_left)) { action(); return true; }
        return _in && device_mouse_check_button(0, mb_left);
    };
    static draw = function()
    {
        draw_set_colour(lit ? #6a4fd8 : #2b3550); draw_roundrect_ext(x, y, x + w, y + h, 18, 18, false);
        draw_set_colour(lit ? #c9b8ff : #56627e); draw_roundrect_ext(x, y, x + w, y + h, 18, 18, true);
        efk_text(x + w / 2, y + h / 2, label, c_white, 1.3, fa_center);
    };
}

/// A page: its buttons, and what it adds. "< Back to menu" is on every one
function EfkPage(_title) constructor
{
    title = _title;
    buttons = [new EfkButton(16, 12, 230, 56, "< Back to menu", function() { obj_efk_demo.want = "menu"; })];
    draw_ms = 0;
    static base_step = function()
    {
        var _took = false;
        for (var _i = 0; _i < array_length(buttons); _i++) if (buttons[_i].step()) _took = true;
        return _took;
    };
    static base_gui = function()
    {
        efk_text(EFK_W / 2, 40, title, c_white, 2, fa_center);
        for (var _i = 0; _i < array_length(buttons); _i++) buttons[_i].draw();
    };
    static base_clean = function() { effekseer_stop_all(); };
}

function EfkMenu() : EfkPage("GMEffekseer") constructor
{
    buttons = [
        new EfkButton(410, 128, 220, 90, "The seal", function() { obj_efk_demo.want = "seal"; }),
        new EfkButton(650, 128, 220, 90, "A duel", function() { obj_efk_demo.want = "duel"; }),
        new EfkButton(410, 236, 220, 90, "Fireworks", function() { obj_efk_demo.want = "castle"; }),
        new EfkButton(650, 236, 220, 90, "Fountains", function() { obj_efk_demo.want = "fountains"; }),
        new EfkButton(410, 344, 220, 90, "A wood (2D)", function() { obj_efk_demo.want = "wood"; }),
        new EfkButton(650, 344, 220, 90, "2D effects", function() { obj_efk_demo.want = "2d"; }),
        new EfkButton(410, 452, 220, 90, "3D effects", function() { obj_efk_demo.want = "3d"; }),
        new EfkButton(650, 452, 220, 90, "Sound", function() { obj_efk_demo.want = "sound"; }),
        new EfkButton(410, 560, 460, 90, "Many effects", function() { obj_efk_demo.want = "many"; })];
    timer = 0;
    static step = function(_seconds)
    {
        base_step();
        // fireworks beside the menu, now and then
        timer -= _seconds;
        if (timer <= 0) { timer = 1.2; effekseer_play(obj_efk_demo.effect("Fireworks"), choose(200, 1080), random_range(250, 550), 0); }
    };
    static draw = function() { effekseer_draw(); };
    static gui = function()
    {
        base_gui();
        efk_text(EFK_W / 2, 92, "Effects made with the Effekseer editor, played in GameMaker", #9fb0c0, 1.3, fa_center);
        efk_text(EFK_W / 2, 690, $"GMEffekseer {effekseer_get_version()}   Effekseer {effekseer_get_runtime_version()}   {effekseer_get_renderer()}", #6f8090, 1, fa_center);
    };
    static clean = function() { base_clean(); };
}

/// 2D: room pixels, the room's camera. A click plays the chosen effect there; a trail follows the pointer
function Efk2D() : EfkPage("2D: click or tap to play") constructor
{
    chosen = "Toon hit";
    var _names = ["Toon hit", "Fire ring", "Fireworks", "Laser", "Thunder laser", "Sword", "Glow"];
    for (var _i = 0; _i < array_length(_names); _i++)
    {
        var _b = new EfkButton(1040, 90 + _i * 76, 224, 62, _names[_i], undefined);
        _b.action = method(_b, function() { obj_efk_demo.page.chosen = name; });
        array_push(buttons, _b);
    }
    trail = effekseer_play(obj_efk_demo.effect("Trail"), EFK_W / 2, EFK_H / 2, 0);
    played = 0;
    static play = function(_x, _y)
    {
        var _h = effekseer_play(obj_efk_demo.effect(chosen), _x, _y, 0);
        // lasers start at the left and point right
        if (string_pos("aser", chosen) > 0) effekseer_set_position(_h, 80, _y, 0);
        if (chosen == "Sword") effekseer_set_scale(_h, 2, 2, 2);
        played++;
        return _h;
    };
    static step = function(_seconds)
    {
        for (var _i = 1; _i < array_length(buttons); _i++) buttons[_i].lit = buttons[_i].name == chosen;
        if (base_step()) return;
        var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
        if (!effekseer_exists(trail)) trail = effekseer_play(obj_efk_demo.effect("Trail"), _mx, _my, 0);
        effekseer_set_position(trail, _mx, _my, 0);
        if (device_mouse_check_button_pressed(0, mb_left) && _mx < 1020 && _my > 80) play(_mx, _my);
    };
    static draw = function()
    {
        // the game's own drawing first: the effects go over it
        draw_set_colour(#141b2b);
        for (var _x = 0; _x < EFK_W; _x += 64) draw_line(_x, 0, _x, EFK_H);
        for (var _y = 0; _y < EFK_H; _y += 64) draw_line(0, _y, EFK_W, _y);
        draw_set_colour(#3a4560); draw_rectangle(80, 600, 960, 640, false);
        draw_set_colour(c_white);
        var _t = get_timer();
        effekseer_draw();
        draw_ms = (get_timer() - _t) / 1000;
    };
    static gui = function()
    {
        base_gui();
        efk_text(20, 700, $"{effekseer_get_total_instance_count()} particles, {played} played, {string_format(draw_ms, 0, 2)} ms to draw", #9fb0c0, 1.1);
    };
    static clean = function() { base_clean(); };
}

/// 3D: a camera that goes around, a floor, effects in the world. GameMaker's 3D is z up here: effects (made y up) are turned
function Efk3D() : EfkPage("3D: effects in a 3D world") constructor
{
    angle = 30;
    turning = true;
    array_push(buttons, new EfkButton(1040, 90, 224, 62, "Hit", function() { obj_efk_demo.page.hit(); }));
    array_push(buttons, new EfkButton(1040, 166, 224, 62, "Turn: on", function() { obj_efk_demo.page.turn(); }));
    // a floor of squares
    vertex_format_begin();
    vertex_format_add_position_3d();
    vertex_format_add_colour();
    format = vertex_format_end();
    floor_vb = vertex_create_buffer();
    vertex_begin(floor_vb, format);
    for (var _x = -10; _x < 10; _x++) for (var _y = -10; _y < 10; _y++)
    {
        var _c = ((_x + _y) & 1) ? #222a3c : #2e3850;
        var _p = [_x, _y, _x + 1, _y, _x + 1, _y + 1, _x, _y, _x + 1, _y + 1, _x, _y + 1];
        for (var _k = 0; _k < 12; _k += 2) { vertex_position_3d(floor_vb, _p[_k], _p[_k + 1], 0); vertex_colour(floor_vb, _c, 1); }
    }
    vertex_end(floor_vb);
    vertex_freeze(floor_vb);
    effekseer_set_3d();
    ring = -1; arrows = -1; glow = -1;
    camera = camera_create();
    // made y up, z up here: 90 degrees around x
    static put = function(_name, _x, _y, _z)
    {
        var _h = effekseer_play(obj_efk_demo.effect(_name), _x, _y, _z);
        effekseer_set_rotation(_h, 90, 0, 0);
        return _h;
    };
    static hit = function() { put("Toon hit", random_range(-3, 3), random_range(-3, 3), 1); };
    static turn = function() { turning = !turning; buttons[2].label = turning ? "Turn: on" : "Turn: off"; };
    static step = function(_seconds)
    {
        base_step();
        if (turning) angle += _seconds * 20;
        // the looping effects again when they end
        if (!effekseer_exists(ring)) ring = put("Fire ring", 0, 0, 0);
        if (!effekseer_exists(arrows)) arrows = put("Arrows", -4, 3, 0);
        if (!effekseer_exists(glow)) glow = put("Glow", 4, -3, 1);
    };
    static draw = function()
    {
        var _old = camera_get_active();
        camera_set_view_mat(camera, matrix_build_lookat(lengthdir_x(14, angle), lengthdir_y(14, angle), 7, 0, 0, 1, 0, 0, 1));
        var _p = matrix_build_projection_perspective_fov(50, EFK_W / EFK_H, 0.1, 200);
        // GameMaker draws this upside down with OpenGL and WebGL, its own drawing too: turned there. Effects follow the matrices
        if (os_type != os_windows || os_browser != browser_not_a_browser) _p[5] = -_p[5];
        camera_set_proj_mat(camera, _p);
        camera_apply(camera);
        gpu_set_ztestenable(true); gpu_set_zwriteenable(true);
        draw_clear_alpha(#0b0f19, 1);
        vertex_submit(floor_vb, pr_trianglelist, -1);
        var _t = get_timer();
        effekseer_draw();
        draw_ms = (get_timer() - _t) / 1000;
        gpu_set_ztestenable(false); gpu_set_zwriteenable(false);
        camera_apply(_old);
    };
    static gui = function()
    {
        base_gui();
        efk_text(20, 700, $"{effekseer_get_total_instance_count()} particles: a fire ring, arrows (a model), a glow (a material)", #9fb0c0, 1.1);
    };
    static clean = function()
    {
        base_clean();
        effekseer_set_2d();
        vertex_delete_buffer(floor_vb);
        vertex_format_delete(format);
        camera_destroy(camera);
    };
}

/// Sound: Effekseer says when an effect plays a sound, GameMaker's audio plays it
function EfkSound() : EfkPage("Sound: effects that play sounds") constructor
{
    heard = [];
    sound_on = true;
    array_push(buttons, new EfkButton(1040, 90, 224, 62, "Sound: on", function() { obj_efk_demo.page.toggle(); }));
    array_push(buttons, new EfkButton(1040, 166, 224, 62, "Play", function() { obj_efk_demo.page.play(EFK_W / 2, EFK_H / 2); }));
    // the game can play effect sounds itself: here it writes them down too
    effekseer_set_sound_callback(method(self, function(_handle, _file, _info)
    {
        array_push(heard, $"handle {_handle}: \"{_file}\", volume {string_format(_info.volume, 0, 2)}, pitch {string_format(_info.pitch, 0, 2)}");
        if (array_length(heard) > 12) array_delete(heard, 0, 1);
        if (!sound_on) return -1;
        var _s = __effekseer_sound_get(_file);
        return _s == -1 ? -1 : audio_play_sound(_s, 0, false, _info.volume, 0, power(2, _info.pitch));
    }));
    static toggle = function() { sound_on = !sound_on; buttons[1].label = sound_on ? "Sound: on" : "Sound: off"; };
    static play = function(_x, _y) { return effekseer_play(obj_efk_demo.effect("Sound ring"), _x, _y, 0); };
    static step = function(_seconds)
    {
        if (base_step()) return;
        var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
        if (device_mouse_check_button_pressed(0, mb_left) && _mx < 1020 && _my > 80) play(_mx, _my);
    };
    static draw = function() { effekseer_draw(); };
    static gui = function()
    {
        base_gui();
        efk_text(20, 110, "Click or tap: a ring with a sound. What Effekseer asked to play:", #9fb0c0, 1.2);
        for (var _i = 0; _i < array_length(heard); _i++) efk_text(20, 150 + _i * 28, heard[_i], #c9d6e2, 1.1);
    };
    static clean = function() { base_clean(); effekseer_set_sound_callback(undefined); };
}

/// Many: hundreds of effects at once
function EfkMany(_count = 150) : EfkPage("Many effects at once") constructor
{
    count = _count;
    static step = function(_seconds)
    {
        base_step();
        // keep about `count` effects going
        repeat (3) if (effekseer_get_total_instance_count() < count * 25)
            effekseer_play(obj_efk_demo.effect(choose("Fireworks", "Fire ring", "Toon hit")), random_range(60, EFK_W - 60), random_range(120, EFK_H - 60), 0);
    };
    static draw = function()
    {
        var _t = get_timer();
        effekseer_draw();
        draw_ms = (get_timer() - _t) / 1000;
    };
    static gui = function()
    {
        base_gui();
        efk_text(EFK_W - 20, 700, $"{effekseer_get_total_instance_count()} particles, {fps} frames per second, {string_format(draw_ms, 0, 2)} ms to draw", #9fb0c0, 1.2, fa_right);
    };
    static clean = function() { base_clean(); };
}
