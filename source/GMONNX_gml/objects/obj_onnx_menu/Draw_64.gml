draw_set_font(global.onnx_font_big);
onnx_text(40, 26, "GMONNX");
draw_set_font(global.onnx_font);
onnx_text(40, 66, "Neural networks on this device. Version " + onnx_get_version() + ", ONNX Runtime " + onnx_get_runtime_version(), c_ltgray);
if (onnx_get_availability() != OnnxStatus.Ok) onnx_text(40, 92, onnx_last_error(), c_yellow);
for (var _i = 0; _i < array_length(global.onnx_pages); _i++)
{
    var _p = global.onnx_pages[_i];
    if (onnx_button(40, 140 + _i * 74, 280, 54, _p.title))
    {
        global.onnx_page = _i;
        room_goto(rm_onnx_page);
    }
    onnx_text(350, 155 + _i * 74, _p.info, c_ltgray);
}
if (onnx_button(40, 140 + array_length(global.onnx_pages) * 74, 280, 54, "Self-test")) room_goto(rm_onnx_tests);
onnx_text(350, 155 + array_length(global.onnx_pages) * 74, "Every function, against the results of Python's ONNX Runtime; then times", c_ltgray);
onnx_text(40, 670, "Nothing leaves this device. All but the two photo models were made for this demo: docs/MODELS.md", c_gray);
