/// @desc
if (want != "") { var _w = want; want = ""; open(_w); }
// the film of the first page: always a sixtieth of a second
if (page != undefined && (page[$ "film"] ?? false)) effekseer_update(page[$ "pace"] ?? 1);
else if (effekseer_is_ready() && (run == undefined || run.demo)) effekseer_step();
if (page != undefined)
{
    page.step(min(delta_time / 1000000, 0.1));
    if (run == undefined && keyboard_check_pressed(vk_escape)) want = "menu";
}
