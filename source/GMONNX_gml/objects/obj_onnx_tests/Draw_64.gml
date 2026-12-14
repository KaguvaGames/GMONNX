draw_set_font(global.onnx_font);
draw_clear(make_colour_rgb(24, 26, 32));
onnx_text(40, 16, "Self-test: " + (finished ? "finished, " : "running, step " + string(checks.step) + ", ") + string(global.onnx_passed) + " passed, " + string(global.onnx_failed) + " failed",
           global.onnx_failed > 0 ? c_red : (finished ? c_lime : c_white));
var _n = array_length(global.onnx_log_lines), _first = max(0, _n - 78);
for (var _i = _first; _i < _n; _i++)
{
    var _k = _i - _first, _l = global.onnx_log_lines[_i];
    onnx_text(20 + (_k div 26) * 420, 60 + (_k mod 26) * 25, string_copy(_l, 1, 46), string_pos("FAIL", _l) == 1 ? c_red : c_ltgray);
}
