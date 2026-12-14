if (global.onnx_autotest && room == rm_onnx_menu)
{
    if (global.onnx_pages_only) onnx_autotest_next();
    else room_goto(rm_onnx_tests);
}
if (!global.onnx_autotest && room != rm_onnx_menu && keyboard_check_pressed(vk_escape)) room_goto(rm_onnx_menu);
if (global.onnx_next) onnx_autotest_next();
