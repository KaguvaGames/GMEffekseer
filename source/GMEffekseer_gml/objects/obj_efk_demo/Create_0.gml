/// The demo's controller: a menu, one page at a time, and the autotest
display_set_gui_size(EFK_W, EFK_H);
if (os_browser == browser_not_a_browser && os_type != os_android && os_type != os_ios) window_set_size(EFK_W, EFK_H);
surface_resize(application_surface, EFK_W, EFK_H);

page = undefined;
want = "";          // the page to open next
message = "Loading...";
effects = {};       // name -> effect
waiting = 0;

// the mage of the duel
mage_file = -1;
mage_load = -1;
mage_id = -1;
if (os_browser == browser_not_a_browser) mage_file = buffer_load("mage.bin");
else
{
    mage_load = buffer_create(1, buffer_grow, 1);
    mage_id = buffer_load_async(mage_load, "mage.bin", 0, -1);
}

effect = function(_name) { return effects[$ _name] ?? 0; };
start = function()
{
    if (effekseer_init(20000, 20000) != EffekseerError.Ok) { message = effekseer_last_error(); return; }
    var _list = efk_demo_effects();
    waiting = array_length(_list);
    var _done = function(_effect, _ok) { waiting--; if (!_ok) message = effekseer_last_error(); else if (waiting == 0) want = os_browser == browser_not_a_browser && efk_film().name != "" ? efk_film_page() : "menu"; };
    for (var _i = 0; _i < array_length(_list); _i++)
    {
        var _e = effekseer_effect_load(_list[_i][1], _list[_i][2], _done);
        if (_e == 0) { message = $"{_list[_i][1]}: {effekseer_last_error()}"; waiting--; }
        effects[$ _list[_i][0]] = _e;
    }
};
open = function(_name)
{
    if (page != undefined) page.clean();
    page = undefined;
    switch (_name)
    {
        case "menu": page = new EfkMenu(); break;
        case "seal": page = new EfkSeal(); break;
        case "duel": page = new EfkDuel(); break;
        case "castle": page = new EfkCastle(); break;
        case "fountains": page = new EfkFountains(); break;
        case "wood": page = new EfkWood(); break;
        case "2d": page = new Efk2D(); break;
        case "3d": page = new Efk3D(); break;
        case "sound": page = new EfkSound(); break;
        case "many": page = new EfkMany(); break;
    }
};

// Unattended run: GMEFFEKSEER_AUTOTEST=1, the argument -autotest, or ?autotest=1 in a browser
var _auto = EFK_AUTOTEST || (os_browser == browser_not_a_browser && environment_get_variable("GMEFFEKSEER_AUTOTEST") != "");
for (var _i = 0; _i <= parameter_count(); _i++) if (string_pos("autotest", parameter_string(_i)) > 0) _auto = true;
run = undefined;
shot = "";
if (_auto)
{
    // a test makes no noise, on phones too
    audio_master_gain(0);
    run = new EfkAutotest();
    exception_unhandled_handler(function(_e)
    {
        show_debug_message($"EFK: exception {_e.message} {_e.longMessage} {_e.stacktrace}");
        if (variable_global_exists("efk_run")) global.efk_run.write($"{_e.message}\nRESULT=FAIL\n");
        return 1;
    });
}
else start();
