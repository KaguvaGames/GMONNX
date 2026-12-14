draw_set_font(global.onnx_font);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
if (room != rm_onnx_menu)
{
    if (onnx_button(1130, 12, 120, 34, "Menu") && !global.onnx_autotest) room_goto(rm_onnx_menu);
    onnx_text(1040, 18, string(fps) + " fps", c_ltgray);
}
