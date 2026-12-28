if (os_browser == browser_not_a_browser && room == rm_onnx_menu && environment_get_variable("GMONNX_SHOW") != "")     // the film of the painted game
{
    for (var _i = 0; _i < array_length(global.onnx_pages); _i++) if (global.onnx_pages[_i].title == "Painted game") global.onnx_page = _i;
    room_goto(rm_onnx_page);
    exit;
}
if (global.onnx_autotest && room == rm_onnx_menu)
{
    if (global.onnx_pages_only) onnx_autotest_next();
    else room_goto(rm_onnx_tests);
}
if (!global.onnx_autotest && room != rm_onnx_menu && keyboard_check_pressed(vk_escape)) room_goto(rm_onnx_menu);
if (global.onnx_next) onnx_autotest_next();
